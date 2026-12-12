import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mindmentor/core/providers/supabase_provider.dart';
import 'package:mindmentor/core/storage/local_settings.dart';
import 'package:mindmentor/features/chat/chat_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/test_helpers.dart';

class MockFunctionsClient extends Mock implements FunctionsClient {}

class MockSession extends Mock implements Session {}

class MockUser extends Mock implements User {}

class MemorySettings implements LocalSettings {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemorySettings settings;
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

  void stubReply(Object data) {
    when(
      () => functions.invoke(any(), body: any(named: 'body')),
    ).thenAnswer((_) async => FunctionResponse(data: data, status: 200));
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    settings = MemorySettings();
    client = MockSupabaseClient();
    auth = MockGoTrueClient();
    functions = MockFunctionsClient();
    final user = MockUser();
    when(() => user.id).thenReturn('u1');
    when(() => client.auth).thenReturn(auth);
    when(() => client.functions).thenReturn(functions);
    when(() => auth.currentSession).thenReturn(MockSession());
    when(() => auth.currentUser).thenReturn(user);
  });

  test('server crisis response locks, returns crisis, appends nothing', () async {
    stubReply({'crisis': true, 'message': 'Call 988 now.'});
    final c = makeContainer();
    final n = c.read(chatProvider.notifier);
    n.state = n.state.copyWith(sessionId: 's1');

    final r = await n.sendMessage('a perfectly ordinary sentence');

    expect(r, SendResult.crisis);
    final s = c.read(chatProvider);
    expect(s.isLocked, isTrue);
    expect(s.isLoading, isFalse);
    expect(s.messages, isEmpty);
    expect(s.messages.any((m) => m.role == 'assistant'), isFalse);
    expect(settings.data[crisisLockKey], isNotEmpty);
  });

  test('a normal response is unchanged', () async {
    stubReply({'message': 'Hello there', 'sessionId': 's1'});
    final c = makeContainer();
    final n = c.read(chatProvider.notifier);
    n.state = n.state.copyWith(sessionId: 's1');

    final r = await n.sendMessage('hi');

    expect(r, SendResult.sent);
    final s = c.read(chatProvider);
    expect(s.isLocked, isFalse);
    expect(s.messages.map((m) => m.role), ['user', 'assistant']);
    expect(s.messages.last.content, 'Hello there');
  });
}
