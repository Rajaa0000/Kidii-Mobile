import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';
import 'package:kidiimobile/features/food_restrictions/logic/food_restrictions_cubit.dart';

class FoodRestrictionsScreen extends StatefulWidget {
  const FoodRestrictionsScreen({super.key});

  @override
  State<FoodRestrictionsScreen> createState() => _FoodRestrictionsScreenState();
}

class _FoodRestrictionsScreenState extends State<FoodRestrictionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final childId = context.read<ChildrenCubit>().state.selectedChild?.id;
      context.read<FoodRestrictionsCubit>().loadForChild(childId);
    });
  }

  Future<void> _addRestriction(bool isArabic) async {
    final childrenCubit = context.read<ChildrenCubit>();
    final restrictionsCubit = context.read<FoodRestrictionsCubit>();
    final restriction = await showDialog<FoodRestriction>(
      context: context,
      builder: (_) => _AddRestrictionDialog(isArabic: isArabic),
    );

    final childId = childrenCubit.state.selectedChild?.id;
    if (restriction != null &&
        restriction.name.isNotEmpty &&
        childId != null &&
        mounted) {
      await restrictionsCubit.addRestriction(childId, restriction);
    }
  }

  Future<void> _confirmDelete(int index, String item, bool isArabic) async {
    final childId = context.read<ChildrenCubit>().state.selectedChild?.id;
    if (childId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isArabic ? 'حذف القيد الغذائي؟' : 'Supprimer cette restriction ?',
        ),
        content: Text(
          isArabic
              ? 'هل تريد حذف "$item"؟'
              : 'Voulez-vous supprimer « $item » ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isArabic ? 'إلغاء' : 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(isArabic ? 'حذف' : 'Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<FoodRestrictionsCubit>().removeRestriction(
        childId,
        index,
      );
    }
  }

  String _restrictionName(FoodRestriction restriction, _RestrictionText text) =>
      switch (restriction.template) {
        FoodRestrictionTemplate.peanuts => text.peanuts,
        FoodRestrictionTemplate.milk => text.milk,
        null => restriction.name,
      };

  String? _restrictionDetail(
    FoodRestriction restriction,
    _RestrictionText text,
  ) => switch (restriction.template) {
    FoodRestrictionTemplate.peanuts => text.epinephrine,
    _ => null,
  };

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ChildrenCubit, ChildrenState>(
        listenWhen: (previous, current) =>
            previous.selectedChild?.id != current.selectedChild?.id,
        listener: (context, state) {
          context.read<FoodRestrictionsCubit>().loadForChild(
            state.selectedChild?.id,
          );
        },
      ),
      BlocListener<FoodRestrictionsCubit, FoodRestrictionsState>(
        listenWhen: (_, current) => current.error != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
          );
        },
      ),
    ],
    child: Builder(builder: _buildScreen),
  );

  Widget _buildScreen(BuildContext context) {
    final l = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final isArabic = languageCode == 'ar';
    final child = context.watch<ChildrenCubit>().state.selectedChild;
    final restrictionsState = context.watch<FoodRestrictionsCubit>().state;
    final restrictions = restrictionsState.restrictions;
    final text = isArabic
        ? const _RestrictionText.ar()
        : const _RestrictionText.fr();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -100,
              top: 240,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: AppColors.peach.withValues(alpha: 0.28),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back),
                        visualDensity: VisualDensity.compact,
                      ),
                      Expanded(
                        child: Text(
                          l.foodRestrictions,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (child != null)
                        InkWell(
                          onTap: () => context.push('/children'),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              5,
                              4,
                              9,
                              4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InitialsAvatar(
                                  name: child.fullNameFor(languageCode),
                                  size: 24,
                                  colorSeed: child.fullName,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  child.firstNameFor(languageCode),
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.expand_more, size: 16),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
                    children: [
                      _InfoBanner(text: text.banner),
                      if (restrictionsState.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      for (final entry in restrictions.asMap().entries) ...[
                        const SizedBox(height: 7),
                        _RestrictionCard(
                          key: ValueKey('restriction-${entry.key}'),
                          label: entry.value.isAllergy ? text.allergy : null,
                          item: _restrictionName(entry.value, text),
                          detail: _restrictionDetail(entry.value, text),
                          isAllergy: entry.value.isAllergy,
                          deleteButtonKey: ValueKey(
                            'delete-restriction-${entry.key}',
                          ),
                          deleteTooltip: isArabic ? 'حذف' : 'Supprimer',
                          onDelete: restrictionsState.isSaving
                              ? null
                              : () => _confirmDelete(
                                  entry.key,
                                  _restrictionName(entry.value, text),
                                  isArabic,
                                ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          text.updated,
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.gray,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: FilledButton.icon(
                      onPressed: child == null || restrictionsState.isSaving
                          ? null
                          : () => _addRestriction(isArabic),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(text.add),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sage,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRestrictionDialog extends StatefulWidget {
  const _AddRestrictionDialog({required this.isArabic});

  final bool isArabic;

  @override
  State<_AddRestrictionDialog> createState() => _AddRestrictionDialogState();
}

class _AddRestrictionDialogState extends State<_AddRestrictionDialog> {
  final _controller = TextEditingController();
  bool _isAllergy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isNotEmpty) {
      Navigator.pop(
        context,
        FoodRestriction(name: value, isAllergy: _isAllergy),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title: Text(
      widget.isArabic ? 'إضافة قيد غذائي' : 'Ajouter une restriction',
    ),
    content: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: widget.isArabic ? 'مثال: المكسرات' : 'Ex. : les noix',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
            ),
            onSubmitted: (_) => _submit(),
          ),
          CheckboxListTile(
            key: const ValueKey('restriction-allergy-toggle'),
            contentPadding: EdgeInsets.zero,
            title: Text(widget.isArabic ? 'هل هي حساسية؟' : 'Allergie ?'),
            value: _isAllergy,
            onChanged: (value) => setState(() => _isAllergy = value ?? false),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.isArabic ? 'إلغاء' : 'Annuler'),
      ),
      FilledButton(
        onPressed: _submit,
        child: Text(widget.isArabic ? 'إضافة' : 'Ajouter'),
      ),
    ],
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.blueBg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, size: 13, color: AppColors.blue),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.ink, fontSize: 9),
          ),
        ),
      ],
    ),
  );
}

class _RestrictionCard extends StatelessWidget {
  const _RestrictionCard({
    super.key,
    this.label,
    required this.item,
    required this.isAllergy,
    this.detail,
    required this.deleteButtonKey,
    required this.deleteTooltip,
    required this.onDelete,
  });

  final String? label;
  final String item;
  final String? detail;
  final bool isAllergy;
  final Key deleteButtonKey;
  final String deleteTooltip;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final badgeColor = isAllergy ? AppColors.redBg : AppColors.mutedBg;
    final foreground = isAllergy ? AppColors.red : AppColors.gray;
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFF0E9DC)),
      ),
      child: Row(
        children: [
          if (label != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 13,
                    color: foreground,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    label!,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: const TextStyle(color: AppColors.gray, fontSize: 9),
                  ),
              ],
            ),
          ),
          IconButton(
            key: deleteButtonKey,
            tooltip: deleteTooltip,
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline,
              size: 19,
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestrictionText {
  const _RestrictionText.ar()
    : banner = 'تُحفظ على هذا الهاتف حاليًا.',
      allergy = 'حساسية',
      peanuts = 'الفول السوداني',
      epinephrine = 'حقنة طوارئ إبينفرين',
      milk = 'الحليب',
      familyChoice = 'اختيار العائلة',
      updated = 'آخر تحديث في 4 نوفمبر، من قبلك',
      add = 'إضافة قيد';

  const _RestrictionText.fr()
    : banner = 'Enregistrées sur ce téléphone pour le moment.',
      allergy = 'Allergie',
      peanuts = 'Cacahuètes',
      epinephrine = 'Un stylo d’épinéphrine',
      milk = 'Lait',
      familyChoice = 'Choix de la famille',
      updated = 'Dernière mise à jour le 4 nov. par vous',
      add = 'Ajouter une restriction';

  final String banner;
  final String allergy;
  final String peanuts;
  final String epinephrine;
  final String milk;
  final String familyChoice;
  final String updated;
  final String add;
}
