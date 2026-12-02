import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/alerts/application/providers/alerts_providers.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final child = ref.watch(selectedChildProvider);
    final unreadCount =
        child == null ? 0 : ref.watch(unreadAlertsCountProvider(child.id));
    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.line)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: NavigationBar(
            backgroundColor: Colors.white,
            elevation: 0,
            indicatorColor: Colors.transparent,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              NavigationDestination(
                icon: const Icon(LucideIcons.home),
                selectedIcon:
                    const Icon(LucideIcons.home, color: AppColors.sage),
                label: l.tabHome,
              ),
              NavigationDestination(
                icon: _AlertBadge(
                  count: unreadCount,
                  child: const Icon(LucideIcons.bell),
                ),
                selectedIcon: _AlertBadge(
                  count: unreadCount,
                  child: const Icon(LucideIcons.bell, color: AppColors.sage),
                ),
                label: l.tabAlerts,
              ),
              NavigationDestination(
                icon: const Icon(LucideIcons.settings),
                selectedIcon:
                    const Icon(LucideIcons.settings, color: AppColors.sage),
                label: l.tabSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertBadge extends StatelessWidget {
  const _AlertBadge({required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (count > 0)
            Positioned(
              top: -6,
              right: -7,
              child: Container(
                constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      );
}
