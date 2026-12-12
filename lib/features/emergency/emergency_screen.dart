import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/emergency_contacts.dart';
import '../../core/providers/url_launcher_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/glass_card.dart';
import '../chat/chat_provider.dart';

/// Emergency 988 Crisis Intervention Screen.
///
/// Shown immediately when crisis phrases are detected in chat.
/// Works signed out: it reads no auth state.
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  /// Message and number shown when the last launch failed.
  String? _failureMessage;
  String? _failureNumber;
  bool _unlockFailed = false;

  Future<void> _launch(Uri uri, String message, String number) async {
    var opened = false;
    try {
      opened = await ref.read(urlLauncherProvider)(uri);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      _failureMessage = opened ? null : message;
      _failureNumber = opened ? null : number;
    });
  }

  Future<void> _confirmUnlock() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unlock chat?'),
        content: const Text(
          'Chat will open again. You can open this screen at any time '
          'with Get help.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep locked'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Unlock chat'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await ref.read(chatProvider.notifier).unlockChat();
    if (!mounted) return;
    setState(() => _unlockFailed = !ok);
  }

  void _exit() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLocked = ref.watch(chatProvider.select((s) => s.isLocked));
    final contacts = EmergencyContacts.all;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: _exit,
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.mdBorder,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Take a breath.',
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'We are here for you. You don\'t have to face this alone. '
                  'Help is available right now.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                for (var i = 0; i < contacts.length; i++) ...[
                  _SupportActionCard(
                    key: ValueKey('emergency-row-${contacts[i].id}'),
                    title: contacts[i].title,
                    subtitle: contacts[i].subtitle,
                    icon: _iconFor(contacts[i]),
                    iconColor: i == 0
                        ? AppColors.secondary
                        : AppColors.textSecondary,
                    iconBackground: i == 0
                        ? theme.colorScheme.secondaryContainer
                            .withValues(alpha: 0.6)
                        : theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.7),
                    onTap: () => _launch(
                      contacts[i].uri,
                      contacts[i].fallbackMessage,
                      contacts[i].number,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_failureMessage != null)
                  _FailureNotice(
                    message: _failureMessage!,
                    number: _failureNumber!,
                  ),
                Text(
                  EmergencyContacts.usLabel,
                  key: const ValueKey('emergency-us-label'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                Center(
                  child: TextButton(
                    key: const ValueKey('emergency-helpline-link'),
                    onPressed: () => _launch(
                      EmergencyContacts.helplineUri,
                      EmergencyContacts.helplineFallbackMessage,
                      EmergencyContacts.helplineHost,
                    ),
                    child: const Text(EmergencyContacts.helplineLinkLabel),
                  ),
                ),
                if (isLocked) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      key: const ValueKey('emergency-safe-button'),
                      onPressed: _confirmUnlock,
                      child: const Text("I'm safe for now"),
                    ),
                  ),
                  if (_unlockFailed)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Could not unlock chat. Try again.',
                        key: const ValueKey('emergency-unlock-error'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.emergency,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(EmergencyContact c) {
    return c.uri.scheme == 'tel' ? Icons.phone_rounded : Icons.sms_rounded;
  }
}

/// Inline message (icon and words) with the number as selectable text.
class _FailureNotice extends StatelessWidget {
  final String message;
  final String number;

  const _FailureNotice({required this.message, required this.number});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.emergency,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    key: const ValueKey('emergency-fallback-message'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    number,
                    key: const ValueKey('emergency-fallback-number'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final VoidCallback onTap;

  const _SupportActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
        ],
      ),
    );
  }
}
