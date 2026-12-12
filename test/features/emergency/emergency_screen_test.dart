import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mindmentor/core/providers/url_launcher_provider.dart';
import 'package:mindmentor/features/chat/chat_provider.dart';
import 'package:mindmentor/features/emergency/emergency_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockChatNotifier extends StateNotifier<ChatState>
    with Mock
    implements ChatNotifier {
  MockChatNotifier(super.state);
}

void main() {
  late MockChatNotifier notifier;
  late List<Uri> launched;
  late Future<bool> Function(Uri) launcher;

  Future<void> pump(WidgetTester tester, {GoRouter? router}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final overrides = [
      chatProvider.overrideWith((ref) => notifier),
      urlLauncherProvider.overrideWithValue((uri) => launcher(uri)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: router == null
            ? const MaterialApp(home: EmergencyScreen())
            : MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  setUp(() {
    notifier = MockChatNotifier(const ChatState());
    launched = [];
    launcher = (uri) async {
      launched.add(uri);
      return true;
    };
    when(() => notifier.unlockChat()).thenAnswer((_) async => true);
  });

  Future<void> tapRow(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('emergency-row-$id')));
    await tester.pump();
  }

  group('launch URIs', () {
    testWidgets('each row launches its exact URI', (tester) async {
      await pump(tester);
      for (final id in ['call988', 'text988', 'text741741', 'call911']) {
        await tapRow(tester, id);
      }
      await tester.tap(find.byKey(const ValueKey('emergency-helpline-link')));
      await tester.pump();

      expect(launched.map((u) => u.toString()).toList(), [
        'tel:988',
        'sms:988',
        'sms:741741?body=HOME',
        'tel:911',
        'https://findahelpline.com',
      ]);
    });

    testWidgets('shows four rows with their titles', (tester) async {
      await pump(tester);
      expect(find.text('Call 988'), findsOneWidget);
      expect(find.text('Text 988'), findsOneWidget);
      expect(find.text('Text HOME to 741741'), findsOneWidget);
      expect(find.text('Call 911'), findsOneWidget);
    });

    testWidgets('a successful launch shows no failure message', (tester) async {
      await pump(tester);
      await tapRow(tester, 'call988');
      expect(find.byKey(const ValueKey('emergency-fallback-message')),
          findsNothing);
    });
  });

  group('launch failure', () {
    testWidgets('launcher returning false shows message and number',
        (tester) async {
      launcher = (uri) async => false;
      await pump(tester);
      await tapRow(tester, 'call988');

      expect(find.text('This phone could not open the call. Dial 988.'),
          findsOneWidget);
      final number = tester.widget<SelectableText>(
          find.byKey(const ValueKey('emergency-fallback-number')));
      expect(number.data, '988');
    });

    testWidgets('launcher throwing shows message and number', (tester) async {
      launcher = (uri) async => throw Exception('no handler');
      await pump(tester);
      await tapRow(tester, 'text741741');

      expect(
        find.text('This phone could not open messages. Text HOME to 741741.'),
        findsOneWidget,
      );
      final number = tester.widget<SelectableText>(
          find.byKey(const ValueKey('emergency-fallback-number')));
      expect(number.data, '741741');
    });

    testWidgets('911 failure shows 911 as selectable text', (tester) async {
      launcher = (uri) async => false;
      await pump(tester);
      await tapRow(tester, 'call911');

      expect(find.text('This phone could not open the call. Dial 911.'),
          findsOneWidget);
      final number = tester.widget<SelectableText>(
          find.byKey(const ValueKey('emergency-fallback-number')));
      expect(number.data, '911');
    });

    testWidgets('helpline link failure shows message and host',
        (tester) async {
      launcher = (uri) async => false;
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('emergency-helpline-link')));
      await tester.pump();

      expect(
        find.text('This phone could not open the link. Go to findahelpline.com.'),
        findsOneWidget,
      );
      final number = tester.widget<SelectableText>(
          find.byKey(const ValueKey('emergency-fallback-number')));
      expect(number.data, 'findahelpline.com');
    });

    testWidgets('a later successful launch clears the message',
        (tester) async {
      var ok = false;
      launcher = (uri) async => ok;
      await pump(tester);
      await tapRow(tester, 'call988');
      expect(find.byKey(const ValueKey('emergency-fallback-message')),
          findsOneWidget);

      ok = true;
      await tapRow(tester, 'call988');
      expect(find.byKey(const ValueKey('emergency-fallback-message')),
          findsNothing);
    });
  });

  group('labels', () {
    testWidgets('US label and findahelpline link are present', (tester) async {
      await pump(tester);
      expect(find.text('These numbers are for the United States.'),
          findsOneWidget);
      expect(find.text('Outside the US: findahelpline.com'), findsOneWidget);
    });
  });

  group('I\'m safe for now', () {
    testWidgets('hidden when chat is unlocked', (tester) async {
      await pump(tester);
      expect(find.text("I'm safe for now"), findsNothing);
    });

    testWidgets('visible when chat is locked', (tester) async {
      notifier = MockChatNotifier(const ChatState(isLocked: true));
      await pump(tester);
      expect(find.text("I'm safe for now"), findsOneWidget);
    });

    testWidgets('confirm calls unlockChat and the button goes away',
        (tester) async {
      notifier = MockChatNotifier(const ChatState(isLocked: true));
      when(() => notifier.unlockChat()).thenAnswer((_) async {
        notifier.state = notifier.state.copyWith(isLocked: false);
        return true;
      });
      await pump(tester);

      await tester.tap(find.text("I'm safe for now"));
      await tester.pumpAndSettle();
      expect(find.text('Unlock chat?'), findsOneWidget);
      expect(
        find.text('Chat will open again. You can open this screen at any '
            'time with Get help.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Unlock chat'));
      await tester.pumpAndSettle();

      verify(() => notifier.unlockChat()).called(1);
      expect(find.text("I'm safe for now"), findsNothing);
    });

    testWidgets('Keep locked does not call unlockChat', (tester) async {
      notifier = MockChatNotifier(const ChatState(isLocked: true));
      await pump(tester);

      await tester.tap(find.text("I'm safe for now"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep locked'));
      await tester.pumpAndSettle();

      verifyNever(() => notifier.unlockChat());
      expect(find.text('Unlock chat?'), findsNothing);
      expect(find.text("I'm safe for now"), findsOneWidget);
    });

    testWidgets('failure shows the error and keeps the button',
        (tester) async {
      notifier = MockChatNotifier(const ChatState(isLocked: true));
      when(() => notifier.unlockChat()).thenAnswer((_) async => false);
      await pump(tester);

      await tester.tap(find.text("I'm safe for now"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock chat'));
      await tester.pumpAndSettle();

      expect(find.text('Could not unlock chat. Try again.'), findsOneWidget);
      expect(find.text("I'm safe for now"), findsOneWidget);
    });
  });

  group('exit', () {
    testWidgets('close pops when a route is below', (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('Home page')),
          ),
          GoRoute(
            path: '/emergency',
            builder: (_, __) => const EmergencyScreen(),
          ),
        ],
      );
      await pump(tester, router: router);
      router.push('/emergency');
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);
      expect(find.byType(EmergencyScreen), findsNothing);
    });

    testWidgets('close goes to / when nothing can pop', (tester) async {
      final router = GoRouter(
        initialLocation: '/emergency',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('Home page')),
          ),
          GoRoute(
            path: '/emergency',
            builder: (_, __) => const EmergencyScreen(),
          ),
        ],
      );
      await pump(tester, router: router);
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);
    });
  });

  group('no auth', () {
    testWidgets('renders with only chat and launcher overrides',
        (tester) async {
      // pump() overrides nothing auth-related; this fails if the screen reads it.
      await pump(tester);
      expect(find.byType(EmergencyScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
