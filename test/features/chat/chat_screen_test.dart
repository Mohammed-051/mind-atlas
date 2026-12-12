import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mindmentor/features/chat/chat_screen.dart';
import 'package:mindmentor/features/chat/chat_provider.dart';

class MockChatNotifier extends StateNotifier<ChatState> with Mock implements ChatNotifier {
  MockChatNotifier(super.state);
}

void main() {
  group('ChatScreen Widget Tests', () {
    late MockChatNotifier mockNotifier;
    late GoRouter testRouter;

    Widget buildApp() => ProviderScope(
      overrides: [chatProvider.overrideWith((ref) => mockNotifier)],
      child: MaterialApp.router(routerConfig: testRouter),
    );

    setUp(() {
      mockNotifier = MockChatNotifier(const ChatState());

      // Stub default behaviors
      when(() => mockNotifier.initializeChat()).thenAnswer((_) async {});
      when(() => mockNotifier.refreshLock()).thenAnswer((_) async {});
      when(() => mockNotifier.sendMessage(any())).thenAnswer((inv) async {
        // The notifier owns the crisis check; the stub mimics its result.
        final text = inv.positionalArguments.first as String;
        return text == 'suicide' || text == 'Not right now'
            ? SendResult.crisis
            : SendResult.sent;
      });

      testRouter = GoRouter(
        initialLocation: '/chat',
        routes: [
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatScreen(),
          ),
          GoRoute(
            path: '/emergency',
            builder: (context, state) => const Scaffold(
              body: Text('Emergency Screen'),
            ),
          ),
        ],
      );
    });

    testWidgets('typing a crisis keyword routes to /emergency', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(ChatScreen), findsOneWidget);

      final textField = find.byType(TextField);
      final sendButton = find.byIcon(Icons.send_rounded);

      expect(textField, findsOneWidget);
      expect(sendButton, findsOneWidget);

      // A safe message does not redirect
      await tester.enterText(textField, 'hello');
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.text('Emergency Screen'), findsNothing);
      verify(() => mockNotifier.sendMessage('hello')).called(1);

      // A crisis phrase routes to /emergency
      await tester.enterText(textField, 'suicide');
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      verify(() => mockNotifier.sendMessage('suicide')).called(1);
      expect(find.byType(ChatScreen), findsNothing);
      expect(find.text('Emergency Screen'), findsOneWidget);
    });

    testWidgets('a chip routes to /emergency when sendMessage returns crisis', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Not right now'));
      await tester.pumpAndSettle();

      verify(() => mockNotifier.sendMessage('Not right now')).called(1);
      expect(find.text('Emergency Screen'), findsOneWidget);
    });

    testWidgets('a normal chip stays on chat', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Help me relax'));
      await tester.pumpAndSettle();

      verify(() => mockNotifier.sendMessage('Help me relax')).called(1);
      expect(find.text('Emergency Screen'), findsNothing);
    });

    testWidgets('has no New conversation button', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byTooltip('New conversation'), findsNothing);
      expect(find.byIcon(Icons.refresh_rounded), findsNothing);
    });

    testWidgets('locked state hides the composer', (tester) async {
      mockNotifier.state = const ChatState(isLocked: true);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Get Help'), findsOneWidget);
    });

    testWidgets('resume re-reads the lock', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      clearInteractions(mockNotifier);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      verify(() => mockNotifier.refreshLock()).called(1);
    });
  });
}
