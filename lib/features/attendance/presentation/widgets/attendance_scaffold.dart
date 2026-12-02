import 'package:flutter/material.dart';


// ───────────────────────── Colors ─────────────────────────
class C {
  static const bg = Color(0xFFFFF6EA);
  static const ink = Color(0xFF2D4A3A);
  static const muted = Color(0xFF5B5B5B);
  static const green = Color(0xFF1E8E4E);
  static const greenDark = Color(0xFF2F5D3F);
  static const greenBg = Color(0xFFDDF5E3);
  static const red = Color(0xFFC62828);
  static const redBg = Color(0xFFFBDDDD);
  static const blue = Color(0xFF2F5FD0);
  static const blueBg = Color(0xFFDCE8FB);
  static const yellowBg = Color(0xFFFCEBB8);
  static const brown = Color(0xFF8A4B14);
  static const border = Color(0xFFEADFCB);
  static const avatar = Color(0xFFA23A6B);
}

// ───────────────────────── Localization ─────────────────────────
enum Lang { fr, ar }

const _t = <Lang, Map<String, String>>{
  Lang.fr: {
    'title': 'Présence',
    'child': 'Amine',
    'initials': 'AB',
    'present': 'Présent',
    'absent': 'Absent',
    'pickedUp': 'Récupéré',
    'offList': 'Hors liste',
    'arrived': 'Arrivé à',
    'pickedAt': 'Récupéré à',
    'authorized': 'Récupéré par une personne autorisée',
    'home': 'Accueil',
    'alerts': 'Alertes',
    'settings': 'Paramètres',
    'karim': 'Karim',
  },
  Lang.ar: {
    'title': 'الحضور',
    'child': 'أمين',
    'initials': 'أب',
    'present': 'حاضر',
    'absent': 'غائب',
    'pickedUp': 'تم الاستلام',
    'offList': 'خارج القائمة',
    'arrived': 'وصل',
    'pickedAt': 'استلام',
    'authorized': 'استلمه شخص مصرّح له',
    'home': 'الرئيسية',
    'alerts': 'التنبيهات',
    'settings': 'الإعدادات',
    'karim': 'كريم',
  },
};

// Index 0 = Sunday ... 4 = Thursday
const _dayLetters = <Lang, List<String>>{
  Lang.fr: ['D', 'L', 'M', 'M', 'J'],
  Lang.ar: ['ح', 'ن', 'ث', 'ر', 'خ'],
};
const _dayShort = <Lang, List<String>>{
  Lang.fr: ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu'],
  Lang.ar: ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
};

// ───────────────────────── Data ─────────────────────────
enum Status { present, absent, pickedUp }

class Record {
  final int day; // day of month
  final int weekday; // 0 = Sunday
  final Status status;
  final String? arrive, pickup;
  final bool authorized;
  final bool offList;
  const Record(
    this.day,
    this.weekday,
    this.status, {
    this.arrive,
    this.pickup,
    this.authorized = false,
    this.offList = false,
  });
}

const records = <Record>[
  Record(4, 3, Status.present, arrive: '08:15'),
  Record(
    3,
    2,
    Status.pickedUp,
    arrive: '08:10',
    pickup: '16:30',
    authorized: true,
  ),
  Record(2, 1, Status.absent),
  Record(
    1,
    0,
    Status.pickedUp,
    arrive: '08:20',
    pickup: '15:45',
    offList: true,
  ),
];

// ───────────────────────── App ─────────────────────────
class PresenceApp extends StatelessWidget {
  const PresenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.bg,
        colorSchemeSeed: C.green,
      ),
      home: const PresenceScreen(),
    );
  }
}

class PresenceScreen extends StatefulWidget {
  const PresenceScreen({super.key});

  @override
  State<PresenceScreen> createState() => _PresenceScreenState();
}

class _PresenceScreenState extends State<PresenceScreen> {
  Lang lang = Lang.fr;

  String s(String k) => _t[lang]![k]!;

  @override
  Widget build(BuildContext context) {
    final selected = records.first;
    return Directionality(
      textDirection: lang == Lang.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            // decorative circles
            Positioned(
              top: -70,
              right: -50,
              child: _blob(200, const Color(0xFFFCE7C4)),
            ),
            Positioned(
              top: 380,
              left: -80,
              child: _blob(170, const Color(0xFFFBE3D6)),
            ),
            SafeArea(
              child: Column(
                children: [
                  _header(),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                      children: [
                        _weekStrip(selected),
                        const SizedBox(height: 12),
                        _summary(),
                        const SizedBox(height: 12),
                        for (final r in records) ...[
                          _recordCard(r, r == selected),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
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

  // ── Header ──
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back, color: C.ink),
          ),
          Text(
            s('title'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: C.ink,
            ),
          ),
          const Spacer(),
          // language toggle
          GestureDetector(
            onTap: () =>
                setState(() => lang = lang == Lang.fr ? Lang.ar : Lang.fr),
            child: Container(
              margin: const EdgeInsetsDirectional.only(end: 8),
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.translate, size: 18, color: C.ink),
            ),
          ),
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

  // ── Week strip ──
  Widget _weekStrip(Record selected) {
    return _card(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(5, (i) {
          Record? rec;
          for (final r in records) {
            if (r.weekday == i) rec = r;
          }
          return Column(
            children: [
              Text(
                _dayLetters[lang]![i],
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: C.muted,
                ),
              ),
              const SizedBox(height: 8),
              _dayCircle(rec, rec == selected),
            ],
          );
        }),
      ),
    );
  }

  Widget _dayCircle(Record? r, bool isSelected) {
    Color bg = const Color(0xFFEAE8E2);
    Color fg = Colors.transparent;
    IconData? icon;
    if (r != null) {
      switch (r.status) {
        case Status.present:
          bg = C.greenBg;
          fg = C.green;
          icon = Icons.check_circle_outline;
          break;
        case Status.absent:
          bg = C.redBg;
          fg = C.red;
          icon = Icons.cancel_outlined;
          break;
        case Status.pickedUp:
          bg = C.blueBg;
          fg = C.blue;
          icon = Icons.logout_rounded;
          break;
      }
    }
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isSelected ? Border.all(color: C.greenDark, width: 2) : null,
      ),
      child: icon == null ? null : Icon(icon, size: 20, color: fg),
    );
  }

  // ── Summary ──
  Widget _summary() {
    Widget box(String n, String label, Color bg, Color fg) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(
              n,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        box('14', s('present'), C.greenBg, C.green),
        const SizedBox(width: 12),
        box('2', s('absent'), C.redBg, C.red),
      ],
    );
  }

  // ── Record card ──
  Widget _recordCard(Record r, bool selected) {
    return _card(
      border: selected ? Border.all(color: C.greenDark, width: 2) : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  _dayShort[lang]![r.weekday],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: C.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  '${r.day}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: C.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusPill(r.status),
                if (r.arrive != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    r.pickup == null
                        ? '${s('arrived')} ${r.arrive}'
                        : '${s('arrived')} ${r.arrive} · ${s('pickedAt')} ${r.pickup}',
                    style: const TextStyle(fontSize: 13, color: C.muted),
                  ),
                ],
                if (r.authorized) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 16,
                        color: C.muted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s('authorized'),
                          style: const TextStyle(fontSize: 13, color: C.muted),
                        ),
                      ),
                    ],
                  ),
                ],
                if (r.offList) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _pill(
                        Icons.person_outline,
                        s('offList'),
                        C.yellowBg,
                        C.brown,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s('karim'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: C.brown,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(Status st) {
    switch (st) {
      case Status.present:
        return _pill(
          Icons.check_circle_outline,
          s('present'),
          C.greenBg,
          C.green,
        );
      case Status.absent:
        return _pill(Icons.cancel_outlined, s('absent'), C.redBg, C.red);
      case Status.pickedUp:
        return _pill(Icons.logout_rounded, s('pickedUp'), C.blueBg, C.blue);
    }
  }

  Widget _pill(IconData icon, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // ── Shared card ──
  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(12),
    BoxBorder? border,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: border ?? Border.all(color: C.border),
      ),
      child: child,
    );
  }

  // ── Bottom nav ──
  int _tab = 0;

  Widget _bottomNav() {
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
