import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChildPickerScreen extends StatefulWidget {
  const ChildPickerScreen({super.key, this.returnLocation});

  final String? returnLocation;

  @override
  State<ChildPickerScreen> createState() => _ChildPickerScreenState();
}

class _ChildPickerScreenState extends State<ChildPickerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<ChildrenCubit>().load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final children = context.watch<ChildrenCubit>().state;
    final selectedId = children.selectedChildId;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -60,
            right: -40,
            child: _PickerDecoration(size: 200, color: Color(0x55FBC55C)),
          ),
          const Positioned(
            top: 420,
            left: -180,
            child: _PickerDecoration(size: 380, color: Color(0x44F6B9A2)),
          ),
          SafeArea(
            child: switch (children.status) {
              ChildrenStatus.initial || ChildrenStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              ChildrenStatus.error => Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorCard(
                  error: children.error!,
                  onRetry: () =>
                      context.read<ChildrenCubit>().load(force: true),
                ),
              ),
              ChildrenStatus.loaded => ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      l.chooseChildTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final child in children.children) ...[
                    _ChildCard(
                      child: child,
                      languageCode: languageCode,
                      selected:
                          child.id == selectedId ||
                          (selectedId == null &&
                              children.children.isNotEmpty &&
                              child.id == children.children.first.id),
                      onTap: () async {
                        try {
                          await context.read<ChildrenCubit>().selectChild(
                            child.id,
                          );
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l.errorGeneric)),
                            );
                          }
                          return;
                        }
                        if (context.mounted) {
                          context.go(widget.returnLocation ?? '/home');
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                  ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.languageCode,
    required this.selected,
    required this.onTap,
  });

  final Child child;
  final String languageCode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = _statusPresentation(l, child.attendanceStatus);
    final textTheme = Theme.of(context).textTheme;

    final displayName = child.fullNameFor(languageCode);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: selected ? AppColors.sage : AppColors.line,
          width: selected ? 2.5 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _ChildAvatar(
                  name: displayName,
                  colorSeed: child.fullName,
                  size: 56,
                  showUnarrivedBadge:
                      child.attendanceStatus == ChildAttendanceStatus.notMarked,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        child.classNameFor(languageCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.gray,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Container(
                    key: ValueKey('attendance-status-pill-${child.id}'),
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: status.background,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(status.icon, color: status.foreground, size: 16),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            status.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              color: status.foreground,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

({String label, Color background, Color foreground, IconData icon})
_statusPresentation(AppLocalizations l, ChildAttendanceStatus? status) {
  return switch (status) {
    ChildAttendanceStatus.present => (
      label: l.childStatusPresent,
      background: AppColors.greenBg,
      foreground: AppColors.green,
      icon: LucideIcons.checkCircle,
    ),
    ChildAttendanceStatus.notMarked => (
      label: l.childStatusNotMarked,
      background: AppColors.mutedBg,
      foreground: AppColors.gray,
      icon: LucideIcons.clock3,
    ),
    ChildAttendanceStatus.absent => (
      label: l.childStatusAbsent,
      background: AppColors.redBg,
      foreground: AppColors.red,
      icon: LucideIcons.xCircle,
    ),
    null => (
      label: l.childStatusNotMarked,
      background: AppColors.mutedBg,
      foreground: AppColors.gray,
      icon: LucideIcons.clock3,
    ),
  };
}

class _PickerDecoration extends StatelessWidget {
  const _PickerDecoration({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _ChildAvatar extends StatelessWidget {
  const _ChildAvatar({
    required this.name,
    required this.colorSeed,
    required this.size,
    required this.showUnarrivedBadge,
  });

  final String name;
  final String colorSeed;
  final double size;
  final bool showUnarrivedBadge;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        InitialsAvatar(name: name, colorSeed: colorSeed, size: size),
        if (showUnarrivedBadge)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    ),
  );
}
