import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';

class FoodRestrictionsScreen extends ConsumerStatefulWidget {
  const FoodRestrictionsScreen({super.key});

  @override
  ConsumerState<FoodRestrictionsScreen> createState() =>
      _FoodRestrictionsScreenState();
}

class _FoodRestrictionsScreenState
    extends ConsumerState<FoodRestrictionsScreen> {
  final _customRestrictions = <String>[];

  Future<void> _addRestriction(bool isArabic) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isArabic ? 'إضافة قيد غذائي' : 'Ajouter une restriction'),
        content: SizedBox(
          width: 280,
          child: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: isArabic ? 'مثال: المكسرات' : 'Ex. : les noix',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
            ),
            onSubmitted: (_) {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(dialogContext, text);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(isArabic ? 'إلغاء' : 'Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(dialogContext, text);
            },
            child: Text(isArabic ? 'إضافة' : 'Ajouter'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (value != null && value.isNotEmpty && mounted) {
      setState(() => _customRestrictions.add(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final isArabic = languageCode == 'ar';
    final child = ref.watch(selectedChildProvider);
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
                      const SizedBox(height: 8),
                      _RestrictionCard(
                        label: text.allergy,
                        item: text.peanuts,
                        detail: text.epinephrine,
                        isAllergy: true,
                      ),
                      const SizedBox(height: 7),
                      _RestrictionCard(
                        label: text.allergy,
                        item: text.milk,
                        isAllergy: true,
                      ),
                      for (final restriction in _customRestrictions) ...[
                        const SizedBox(height: 7),
                        _RestrictionCard(
                          label: text.noEat,
                          item: restriction,
                          isAllergy: false,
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
                      onPressed: () => _addRestriction(isArabic),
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
    required this.label,
    required this.item,
    required this.isAllergy,
    this.detail,
  });

  final String label;
  final String item;
  final String? detail;
  final bool isAllergy;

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
                  isAllergy ? Icons.warning_amber_rounded : Icons.block,
                  size: 13,
                  color: foreground,
                ),
                const SizedBox(width: 3),
                Text(
                  label,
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
          const Icon(Icons.chevron_right, size: 18, color: AppColors.gray),
        ],
      ),
    );
  }
}

class _RestrictionText {
  const _RestrictionText.ar()
    : banner = 'يمكن لفريق الروضة رؤية هذه القائمة.',
      allergy = 'حساسية',
      noEat = 'لا يأكل',
      peanuts = 'الفول السوداني',
      epinephrine = 'حقنة طوارئ إبينفرين',
      milk = 'الحليب',
      familyChoice = 'اختيار العائلة',
      updated = 'آخر تحديث في 4 نوفمبر، من قبلك',
      add = 'إضافة قيد';

  const _RestrictionText.fr()
    : banner = 'L’équipe de la crèche peut voir cette liste.',
      allergy = 'Allergie',
      noEat = 'Ne peut pas manger',
      peanuts = 'Cacahuètes',
      epinephrine = 'Un stylo d’épinéphrine',
      milk = 'Lait',
      familyChoice = 'Choix de la famille',
      updated = 'Dernière mise à jour le 4 nov. par vous',
      add = 'Ajouter une restriction';

  final String banner;
  final String allergy;
  final String noEat;
  final String peanuts;
  final String epinephrine;
  final String milk;
  final String familyChoice;
  final String updated;
  final String add;
}
