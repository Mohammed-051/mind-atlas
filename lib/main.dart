import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/telemetry/sentry_scrub.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';

/// Sentry DSN — injected at build time via `--dart-define=SENTRY_DSN=...`.
/// If empty, Sentry is disabled (safe for local development).
const _sentryDsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait for mobile
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw Exception(
      'Missing Supabase Environment Variables!\n'
      'Please run the app using: flutter run --dart-define=SUPABASE_URL=... '
      '--dart-define=SUPABASE_ANON_KEY=...\n'
      'Or use the provided run.ps1/run.sh scripts.',
    );
  }

  // Initialize Supabase — must complete before app runs
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  // Launch with or without Sentry based on DSN availability
  if (_sentryDsn.isNotEmpty) {
    await SentryFlutter.init((options) {
      options.dsn = _sentryDsn;
      // shortcut: performance tracing is off for v1; transactions carry URLs
      // with ids. Revisit with a beforeSendTransaction scrubber.
      options.tracesSampleRate = 0;
      options.environment = const String.fromEnvironment(
        'ENV',
        defaultValue: 'production',
      );
      options.sendDefaultPii = false; // Privacy-first
      options.attachScreenshot = false;
      options.beforeSend = (event, hint) => scrub(event);
      options.beforeBreadcrumb = (breadcrumb, hint) => null; // no breadcrumbs
      options.enableAutoPerformanceTracing = false;
    }, appRunner: () => _runApp());
  } else {
    _runApp();
  }
}

void _runApp() {
  runApp(const ProviderScope(child: MindMentorApp()));
}

/// Root application widget.
///
/// Uses [ConsumerWidget] so the router can be read from Riverpod,
/// ensuring auth-aware redirects are properly wired.
/// Supports system-adaptive light/dark theming.
class MindMentorApp extends ConsumerWidget {
  const MindMentorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // Adapt system UI overlay to match current brightness
    final brightness = MediaQuery.platformBrightnessOf(context);
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: brightness == Brightness.dark
            ? AppColors.darkSurface
            : AppColors.surface,
        systemNavigationBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return MaterialApp.router(
      title: 'MindMentor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
