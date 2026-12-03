import 'package:flutter/material.dart';


// ───────────────────────── Colors ─────────────────────────
class C {
  static const bg = Color(0xFFFFF6EA);
  static const ink = Color(0xFF2D4A3A);
  static const muted = Color(0xFF5B5B5B);
  static const green = Color(0xFF1E8E4E);
  static const greenDark = Color(0xFF58744F);
  static const greenBg = Color(0xFFDDF5E3);
  static const selectedBg = Color(0xFFE6EFE3);
  static const red = Color(0xFFC62828);
  static const yellowBg = Color(0xFFFCEBB8);
  static const brown = Color(0xFF8A4B14);
  static const tealBg = Color(0xFFCFF5EE);
  static const teal = Color(0xFF0F6B5E);
  static const greyBg = Color(0xFFEDEDED);
  static const greyFg = Color(0xFF4A4A4A);
  static const border = Color(0xFFEADFCB);
  static const avatar = Color(0xFFA23A6B);
}

// ───────────────────────── Localization ─────────────────────────
enum Lang { fr, ar }

const _t = <Lang, Map<String, String>>{
  Lang.fr: {
    'timetable': 'Emploi du temps',
    'meals': 'Repas',
    'class': 'Classe Soleil',
    'now': 'Maintenant',
    'today': "Aujourd'hui",
    'restrictions': 'Restrictions alimentaires',
    'lunch': 'Déjeuner',
    'ate': 'A mangé',
    'notEat': "N'a pas mangé",
    'notRecorded': 'Non enregistré',
    'absent': 'Absent',
    'schoolMeal': "Repas de l'école",
    'fromHome': 'De la maison',
    'weekRange': '1 nov. - 5 nov. 2026',
    'monthName': 'novembre',
    'child': 'Amine',
    'initials': 'AB',
    'home': 'Accueil',
    'alerts': 'Alertes',
    'settings': 'Paramètres',
    // timetable slots
    'circle': 'Cercle du matin',
    'circleSub': 'Chansons et salutations',
    'drawing': 'Dessin',
    'drawingSub': 'Apporter le tablier',
    'snack': 'Goûter',
    'lunchSlot': 'Déjeuner',
    'nap': 'Sieste',
    'napSub': 'Salle calme',
    // dishes
    'couscous': 'Couscous aux légumes',
    'chicken': 'Poulet au riz',
  },
  Lang.ar: {
    'timetable': 'الجدول الزمني',
    'meals': 'الوجبات',
    'class': 'قسم الشمس',
    'now': 'الآن',
    'today': 'اليوم',
    'restrictions': 'القيود الغذائية',
    'lunch': 'الغداء',
    'ate': 'أكل',
    'notEat': 'لم يأكل',
    'notRecorded': 'لم يُسجَّل',
    'absent': 'غائب',
    'schoolMeal': 'وجبة الروضة',
    'fromHome': 'من المنزل',
    'weekRange': '1 نوفمبر - 5 نوفمبر 2026',
    'monthName': 'نوفمبر',
    'child': 'أمين',
    'initials': 'أب',
    'home': 'الرئيسية',
    'alerts': 'التنبيهات',
    'settings': 'الإعدادات',
    'circle': 'حلقة الصباح',
    'circleSub': 'أناشيد وتحية',
    'drawing': 'الرسم',
    'drawingSub': 'أحضر المئزر',
    'snack': 'وجبة خفيفة',
    'lunchSlot': 'الغداء',
    'nap': 'القيلولة',
    'napSub': 'قاعة هادئة',
    'couscous': 'كسكس بالخضار',
    'chicken': 'دجاج بالأرز',
  },
};

// Index 0 = Sunday ... 4 = Thursday
const _weekdaysShort = <Lang, List<String>>{
  Lang.fr: ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu'],
  Lang.ar: ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
};
const _weekdaysLong = <Lang, List<String>>{
  Lang.fr: ['Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi'],
  Lang.ar: ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
};

typedef Tr = String Function(String key);

class MealsFeatureScreen extends StatelessWidget {
  const MealsFeatureScreen({super.key, required this.showMeals});

  final bool showMeals;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? Lang.ar
        : Lang.fr;
    String translate(String key) => _t[lang]![key]!;
    final title = translate(showMeals ? 'meals' : 'timetable');

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: showMeals
          ? MealsView(lang: lang, s: translate)
          : TimetableView(lang: lang, s: translate),
    );
  }
}

// ───────────────────────── App / demo root ─────────────────────────
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.bg,
      colorSchemeSeed: C.green,
    ),
    home: const DemoRoot(),
  );
}

/// Demo only: the swap button switches between the two screens. In your real app, push each screen
/// from your navigation and read the language from your locale instead.
class DemoRoot extends StatefulWidget {
  const DemoRoot({super.key});

  @override
  State<DemoRoot> createState() => _DemoRootState();
}

class _DemoRootState extends State<DemoRoot> {
  Lang lang = Lang.fr;
  bool showMeals = false;

  @override
  Widget build(BuildContext context) {
    String s(String k) => _t[lang]![k]!;
    return Shell(
      lang: lang,
      s: s,
      title: s(showMeals ? 'meals' : 'timetable'),
      onSwapScreen: () => setState(() => showMeals = !showMeals),
      body: showMeals
          ? MealsView(lang: lang, s: s)
          : TimetableView(lang: lang, s: s),
    );
  }
}

// ───────────────────────── Shell (header + nav) ─────────────────────────
class Shell extends StatefulWidget {
  final Lang lang;
  final Tr s;
  final String title;
  final Widget body;
  final VoidCallback onSwapScreen;

  const Shell({
    super.key,
    required this.lang,
    required this.s,
    required this.title,
    required this.body,
    required this.onSwapScreen,
  });

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.lang == Lang.ar
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: -70,
              right: -50,
              child: _blob(200, const Color(0xFFFCE7C4)),
            ),
            Positioned(
              top: 460,
              left: -80,
              child: _blob(170, const Color(0xFFFBE3D6)),
            ),
            SafeArea(
              child: Column(
                children: [
                  _header(),
                  Expanded(child: widget.body),
                  _bottomNav(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _roundBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsetsDirectional.only(end: 6),
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: C.ink),
    ),
  );

  Widget _header() {
    final s = widget.s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back, color: C.ink),
          ),
          Flexible(
            child: Text(
              widget.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: C.ink,
              ),
            ),
          ),
          const Spacer(),
          _roundBtn(Icons.swap_horiz, widget.onSwapScreen), // demo only
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x14000000), blurRadius: 6),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: C.avatar,
                  child: Text(
                    s('initials'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  s('child'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: C.ink,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: C.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomNav() {
    final s = widget.s;
    Widget item(int i, IconData icon, String label, {int badge = 0}) {
      final active = _tab == i;
      final color = active ? C.greenDark : C.muted;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _tab = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, color: color, size: 24),
                    if (badge > 0)
                      PositionedDirectional(
                        top: -4,
                        end: -6,
                        child: Container(
                          width: 16,
                          height: 16,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: C.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$badge',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          item(0, Icons.home_outlined, s('home')),
          item(1, Icons.notifications_none, s('alerts'), badge: 2),
          item(2, Icons.wb_sunny_outlined, s('settings')),
        ],
      ),
    );
  }
}

// ───────────────────────── Shared widgets ─────────────────────────
Widget weekNav(String label) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      IconButton(
        onPressed: () {},
        icon: const Icon(Icons.chevron_left, color: C.ink),
      ),
      Expanded(
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800, color: C.ink),
          ),
        ),
      ),
      IconButton(
        onPressed: () {},
        icon: const Icon(Icons.chevron_right, color: C.ink),
      ),
    ],
  ),
);

Widget pill(IconData? icon, String label, Color bg, Color fg) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 5),
      ],
      Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    ],
  ),
);

// ───────────────────────── Timetable ─────────────────────────
class Slot {
  final String start, end, titleKey;
  final String? subKey;
  final bool isNow;
  const Slot(
    this.start,
    this.end,
    this.titleKey, {
    this.subKey,
    this.isNow = false,
  });
}

const slots = <Slot>[
  Slot('09:00', '10:00', 'circle', subKey: 'circleSub'),
  Slot('10:00', '11:00', 'drawing', subKey: 'drawingSub', isNow: true),
  Slot('11:00', '11:30', 'snack'),
  Slot('12:00', '13:00', 'lunchSlot'),
  Slot('13:00', '14:30', 'nap', subKey: 'napSub'),
];

class TimetableView extends StatefulWidget {
  final Lang lang;
  final Tr s;
  const TimetableView({super.key, required this.lang, required this.s});

  @override
  State<TimetableView> createState() => _TimetableViewState();
}

class _TimetableViewState extends State<TimetableView> {
  static const todayIndex = 3; // Wednesday
  int selected = todayIndex;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Text(
            s('class'),
            style: const TextStyle(fontSize: 13, color: C.muted),
          ),
        ),
        weekNav(s('weekRange')),
        const SizedBox(height: 8),
        Row(
          children: List.generate(5, (i) {
            final sel = i == selected;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selected = i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: sel ? C.greenDark : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel ? C.greenDark : C.border),
                  ),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _weekdaysShort[widget.lang]![i],
                          style: TextStyle(
                            fontSize: 12,
                            color: sel ? Colors.white : C.muted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: sel ? Colors.white : C.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        for (final slot in slots) ...[
          _slotCard(slot, slot.isNow && selected == todayIndex),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _slotCard(Slot slot, bool now) {
    final s = widget.s;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: now ? C.selectedBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: now ? C.greenDark : C.border,
          width: now ? 2 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            // \u200E keeps "09:00 -" in the right order inside RTL text
            child: Text(
              '\u200E${slot.start} -\n\u200E${slot.end}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: C.ink,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      s(slot.titleKey),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: C.ink,
                      ),
                    ),
                    if (now)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: C.greenDark,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s('now'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                if (slot.subKey != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    s(slot.subKey!),
                    style: const TextStyle(fontSize: 13, color: C.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Meals ─────────────────────────
enum MealStatus { ate, didNotEat, notRecorded, absent }

enum MealSource { school, home }

class Meal {
  final int weekday; // 0 = Sunday
  final MealStatus status;
  final MealSource? source;
  final String? dishKey;
  final bool today;
  const Meal(
    this.weekday,
    this.status, {
    this.source,
    this.dishKey,
    this.today = false,
  });
}

const meals = <Meal>[
  Meal(0, MealStatus.ate, source: MealSource.school, dishKey: 'couscous'),
  Meal(1, MealStatus.didNotEat, source: MealSource.home),
  Meal(2, MealStatus.absent),
  Meal(
    3,
    MealStatus.notRecorded,
    source: MealSource.school,
    dishKey: 'chicken',
    today: true,
  ),
];

class MealsView extends StatelessWidget {
  final Lang lang;
  final Tr s;
  const MealsView({super.key, required this.lang, required this.s});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        weekNav(s('weekRange')),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Text(
                s('restrictions'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: C.red,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.warning_amber_rounded, size: 18, color: C.red),
            ],
          ),
        ),
        for (final m in meals) ...[_mealCard(m), const SizedBox(height: 10)],
      ],
    );
  }

  Widget _mealCard(Meal m) {
    final day = m.weekday + 1;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: m.today ? C.greenDark : C.border,
          width: m.today ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _weekdaysLong[lang]![m.weekday],
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: ' $day ${s('monthName')}'),
                  ],
                ),
                style: const TextStyle(fontSize: 15, color: C.ink),
              ),
              const Spacer(),
              if (m.today)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: C.greenDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s('today'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          if (m.status == MealStatus.absent)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s('absent'),
                style: const TextStyle(fontSize: 14, color: C.muted),
              ),
            )
          else ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  s('lunch'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: C.muted,
                  ),
                ),
                const Spacer(),
                _statusPill(m.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _sourcePill(m.source!),
                if (m.dishKey != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      s(m.dishKey!),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: C.ink,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusPill(MealStatus st) {
    switch (st) {
      case MealStatus.ate:
        return pill(Icons.check, s('ate'), C.greenBg, C.green);
      case MealStatus.didNotEat:
        return pill(
          Icons.remove_circle_outline,
          s('notEat'),
          C.yellowBg,
          C.brown,
        );
      case MealStatus.notRecorded:
        return pill(Icons.remove, s('notRecorded'), C.greyBg, C.greyFg);
      case MealStatus.absent:
        return const SizedBox.shrink();
    }
  }

  Widget _sourcePill(MealSource src) => src == MealSource.school
      ? pill(Icons.rice_bowl_outlined, s('schoolMeal'), C.tealBg, C.teal)
      : pill(Icons.work_outline, s('fromHome'), C.greyBg, C.greyFg);
}
