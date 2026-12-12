import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mindmentor/core/providers/auth_provider.dart';
import 'package:mindmentor/core/providers/supabase_provider.dart';
import 'package:mindmentor/core/services/supabase_auth_service.dart';
import 'package:mindmentor/core/storage/local_settings.dart';
import 'package:mindmentor/features/chat/chat_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/test_helpers.dart';

class MockFunctionsClient extends Mock implements FunctionsClient {}

class MockAuthService extends Mock implements SupabaseAuthService {}

/// In-memory store with switchable failures and a gate to delay reads.
class FakeSettings implements LocalSettings {
  final Map<String, String> data = {};
  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;
  Completer<void>? readGate;

  @override
  Future<String?> read(String key) async {
    await readGate?.future;
    if (failRead) throw Exception('read failed');
    return data[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failWrite) throw Exception('write failed');
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (failDelete) throw Exception('delete failed');
    data.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeSettings settings;
  late MockSupabaseClient client;
  late MockGoTrueClient auth;
  late MockFunctionsClient functions;

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [
        localSettingsProvider.overrideWithValue(settings),
        supabaseClientProvider.overrideWithValue(client),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    settings = FakeSettings();
    client = MockSupabaseClient();
    auth = MockGoTrueClient();
    functions = MockFunctionsClient();
    when(() => client.auth).thenReturn(auth);
    when(() => client.functions).thenReturn(functions);
    // Signed out by default.
    when(() => auth.currentSession).thenReturn(null);
    when(() => auth.currentUser).thenReturn(null);
  });

  group('crisis check runs first', () {
    test('crisis returns crisis with zero network calls and no message', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);

      final r = await n.sendMessage('I want to die');

      expect(r, SendResult.crisis);
      expect(c.read(chatProvider).isLocked, isTrue);
      expect(c.read(chatProvider).messages, isEmpty);
      expect(settings.data[crisisLockKey], isNotEmpty);
      verifyNever(() => functions.invoke(any(), body: any(named: 'body')));
      verifyNever(() => client.from(any()));
    });

    test('crisis while isLoading is still caught', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);
      n.state = n.state.copyWith(isLoading: true);

      expect(await n.sendMessage('thinking of suicide'), SendResult.crisis);
      expect(c.read(chatProvider).isLocked, isTrue);
      // Non-crisis text is still ignored while loading.
      final n2 = makeContainer().read(chatProvider.notifier);
      n2.state = n2.state.copyWith(isLoading: true);
      expect(await n2.sendMessage('hello'), SendResult.ignored);
    });

    test('crisis as a signed-out user is still caught', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);

      expect(await n.sendMessage('I want to end my life'), SendResult.crisis);
      // A normal message signed out is ignored with the sign-in error.
      final c2 = makeContainer();
      settings.data.clear();
      expect(
        await c2.read(chatProvider.notifier).sendMessage('hello'),
        SendResult.ignored,
      );
      expect(c2.read(chatProvider).error, 'Please sign in to chat.');
    });

    test('chip label equal to a phrase returns crisis', () async {
      final n = makeContainer().read(chatProvider.notifier);
      expect(await n.sendMessage('end it all'), SendResult.crisis);
    });

    test('empty and whitespace are ignored', () async {
      final n = makeContainer().read(chatProvider.notifier);
      expect(await n.sendMessage(''), SendResult.ignored);
      expect(await n.sendMessage('   '), SendResult.ignored);
    });
  });

  group('lock persistence', () {
    test('lock persists to a new container', () async {
      final c1 = makeContainer();
      await c1.read(chatProvider.notifier).sendMessage('kill myself');

      final c2 = makeContainer();
      final n2 = c2.read(chatProvider.notifier);
      expect(await n2.sendMessage('hello'), SendResult.ignored);
      expect(c2.read(chatProvider).isLocked, isTrue);
    });

    test('lock persists through the real secure store wrapper', () async {
      final c1 = ProviderContainer();
      addTearDown(c1.dispose);
      await c1.read(chatProvider.notifier).lockChat();

      final c2 = ProviderContainer();
      addTearDown(c2.dispose);
      final n2 = c2.read(chatProvider.notifier);
      expect(await n2.sendMessage('hello'), SendResult.ignored);
      expect(c2.read(chatProvider).isLocked, isTrue);
    });

    test('read throw fails closed and tries to write the key', () async {
      settings.failRead = true;
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);

      expect(await n.sendMessage('hello'), SendResult.ignored);
      expect(c.read(chatProvider).isLocked, isTrue);
      expect(settings.data[crisisLockKey], isNotEmpty);
    });

    test('write throw keeps the in-memory lock', () async {
      settings.failWrite = true;
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);

      expect(await n.sendMessage('I want to die'), SendResult.crisis);
      expect(c.read(chatProvider).isLocked, isTrue);
      expect(await n.sendMessage('hello'), SendResult.ignored);
    });

    test('sendMessage awaits the lock load', () async {
      settings.data[crisisLockKey] = '2026-12-11T00:00:00.000';
      settings.readGate = Completer<void>();
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);

      var done = false;
      final f = n.sendMessage('hello').then((r) {
        done = true;
        return r;
      });
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);

      settings.readGate!.complete();
      expect(await f, SendResult.ignored);
      expect(c.read(chatProvider).isLocked, isTrue);
    });

    test('refreshLock never unlocks', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);
      await n.sendMessage('suicide');
      settings.data.clear();

      await n.refreshLock();
      expect(c.read(chatProvider).isLocked, isTrue);
    });
  });

  group('unlockChat', () {
    test('removes the lock and the stored key', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);
      await n.sendMessage('suicide');

      expect(await n.unlockChat(), isTrue);
      expect(c.read(chatProvider).isLocked, isFalse);
      expect(settings.data.containsKey(crisisLockKey), isFalse);
      // A later phrase arms the lock again.
      expect(await n.sendMessage('suicide'), SendResult.crisis);
      expect(c.read(chatProvider).isLocked, isTrue);
    });

    test('a failed delete keeps the lock', () async {
      final c = makeContainer();
      final n = c.read(chatProvider.notifier);
      await n.sendMessage('suicide');
      settings.failDelete = true;

      expect(await n.unlockChat(), isFalse);
      expect(c.read(chatProvider).isLocked, isTrue);
      expect(settings.data[crisisLockKey], isNotEmpty);
    });
  });

  test('sign-out does not clear the lock', () async {
    final authService = MockAuthService();
    when(() => authService.signOut()).thenAnswer((_) async {});
    when(() => auth.onAuthStateChange).thenAnswer((_) => const Stream.empty());
    final c = ProviderContainer(
      overrides: [
        localSettingsProvider.overrideWithValue(settings),
        supabaseClientProvider.overrideWithValue(client),
        authServiceProvider.overrideWithValue(authService),
      ],
    );
    addTearDown(c.dispose);

    final n = c.read(chatProvider.notifier);
    await n.sendMessage('suicide');
    await c.read(authNotifierProvider.notifier).signOut();

    verify(() => authService.signOut()).called(1);
    expect(settings.data[crisisLockKey], isNotEmpty);
    expect(c.read(chatProvider).isLocked, isTrue);
    expect(await n.sendMessage('hello'), SendResult.ignored);
  });
}
