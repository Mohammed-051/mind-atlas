import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmentor/core/theme/app_theme.dart';

// Both themes paint on dark surfaces. A text style left at the base theme's
// near-black made the emergency row titles invisible on the device. The base
// here is Flutter's default (black) text theme, which is what GoogleFonts
// starts from in the light theme.
void main() {
  final blackBase = ThemeData.light().textTheme;

  for (final brightness in Brightness.values) {
    test('$brightness: every text style is light ink', () {
      final t = AppTheme.buildTextThemeForTest(blackBase, blackBase, brightness);
      final styles = <String, TextStyle?>{
        'displayLarge': t.displayLarge,
        'displayMedium': t.displayMedium,
        'displaySmall': t.displaySmall,
        'headlineLarge': t.headlineLarge,
        'headlineMedium': t.headlineMedium,
        'headlineSmall': t.headlineSmall,
        'titleLarge': t.titleLarge,
        'titleMedium': t.titleMedium,
        'titleSmall': t.titleSmall,
        'bodyLarge': t.bodyLarge,
        'bodyMedium': t.bodyMedium,
        'bodySmall': t.bodySmall,
        'labelLarge': t.labelLarge,
        'labelMedium': t.labelMedium,
        'labelSmall': t.labelSmall,
      };
      styles.forEach((name, style) {
        final color = style?.color;
        expect(color, isNotNull, reason: '$name has no colour');
        expect(
          color!.computeLuminance(),
          greaterThan(0.3),
          reason: '$name is too dark for the dark surfaces',
        );
      });
    });
  }
}
