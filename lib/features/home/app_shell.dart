import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../features/chat/chat_provider.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/emergency/emergency_screen.dart';
import '../../features/library/library_screen.dart';
import '../../features/mood/home_screen.dart';
import '../../shared/widgets/glass_bottom_nav.dart';

/// Main app shell with floating glass bottom navigation.
class AppShell extends ConsumerWidget {
  final int initialIndex;

  const AppShell({super.key, required this.initialIndex});

  static const _routes = ['/', '/chat', '/library', '/support'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screens = [
      const HomeScreen(),
      const ChatScreen(),
      const LibraryScreen(),
      const EmergencyScreen(),
    ];

    final items = const [
      GlassBottomNavItem(icon: Icons.home_filled, label: 'Home'),
      GlassBottomNavItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
      GlassBottomNavItem(icon: Icons.menu_book, label: 'Library'),
      GlassBottomNavItem(
        icon: Icons.medical_services_outlined,
        label: 'Support',
      ),
    ];

    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 92 + bottomInset),
            child: IndexedStack(index: initialIndex, children: screens),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: GlassBottomNav(
              currentIndex: initialIndex,
              items: items,
              onTap: (index) {
                if (_routes[index] == '/chat') {
                  ref.read(chatProvider.notifier).refreshLock();
                }
                context.go(_routes[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
