import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest =
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  test('declares INTERNET permission', () {
    expect(manifest, contains('android.permission.INTERNET'));
  });

  test('queries tel, sms and https VIEW intents', () {
    for (final s in ['tel', 'sms', 'https']) {
      expect(manifest, contains('<data android:scheme="$s"/>'));
    }
  });

  test('cloud backup is disabled', () {
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('label is Mind Atlas', () {
    expect(manifest, contains('android:label="Mind Atlas"'));
  });
}
