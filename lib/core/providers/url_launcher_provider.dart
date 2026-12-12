import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Seam for opening the dialler, messaging app and browser.
///
/// Returns false when nothing could open the [Uri]. Tests override it.
final urlLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri),
);
