import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
                selectedIcon: const Icon(
                  LucideIcons.home,
                  color: AppColors.sage,
                ),
                label: l.tabHome,
              ),
              NavigationDestination(
                icon: const Icon(LucideIcons.settings),
                selectedIcon: const Icon(
                  LucideIcons.settings,
                  color: AppColors.sage,
                ),
                label: l.tabSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
