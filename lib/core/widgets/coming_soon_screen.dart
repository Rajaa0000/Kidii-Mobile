import 'package:flutter/material.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Stand-in for screens still to build (M7 to M10).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.titleKey});
  final String titleKey;

  String _title(AppLocalizations l) => switch (titleKey) {
        'attendance' => l.attendance,
        'meals' => l.meals,
        'timetable' => l.timetable,
        _ => l.foodRestrictions,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
        appBar: AppBar(title: Text(_title(l))),
        body: EmptyState(icon: LucideIcons.wrench, message: l.soon));
  }
}
