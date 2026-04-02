// ─────────────────────────────────────────────────────────────
//  homepage.dart  –  Prolife Ana Sayfa  (v2)
// ─────────────────────────────────────────────────────────────
//
//  KURULUM:
//  1. pubspec.yaml → flutter: assets: - assets/vita_avatar.png
//  2. pubspec.yaml → dependencies: google_fonts: ^6.2.1
//  3. flutter pub get
//
//  AKTİVİTE BUTONU GÖRSELI:
//  assets/activity_bg.png  (kendi görselinizi koyun)
//  Koymazsanız sadece gradient görünür, hata vermez.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────
//  RENKLER
// ─────────────────────────────────────────────────────────────
class HC {
  static const bg = Color(0xFFE7F1EC);
  static const dark = Color(0xFF0F2F24);
  static const med = Color(0xFF9FC3B2);
  static const accent = Color(0xFF1F4D3A);
  static const white = Color(0xFFFFFFFF);
  static const topBar = Color(0xFF1F4D3A); // üst bar tonu
  static const topBarTxt = Color(0xFFE7F1EC);
  static const waterBlue = Color(0xFF38B2D4);
  static const waterLight = Color(0xFFAEDFF2);
  static const calArc = Color(0xFFE07C7C);
  static const cardBg = Color(0xFFFFFFFF);
}

// ─────────────────────────────────────────────────────────────
//  ANA SAYFA
// ─────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // ── Navigasyon
  int _navIndex = 0;

  // ── Küre sayfa kontrolü
  final _pageCtrl = PageController();
  int _page = 0;

  // ── Su takibi
  int _waterMl = 600;
  static const _waterGoal = 4000;

  // ── Kalori
  static const _caloriesIn = 1240;
  static const _calGoal = 2100;

  // ── Streak
  static const _streak = 12;

  // ── Chat
  final List<Map<String, dynamic>> _messages = [
    {'text': 'Merhaba! Sana nasıl yardımcı olabilirim? 😊', 'isAI': true},
  ];
  final _chatCtrl = TextEditingController();

  // ── Animasyonlar
  late AnimationController _floatCtrl;
  late AnimationController _morphCtrl;
  late AnimationController _waveCtrl;
  late Animation<double> _floatAnim;
  late Animation<double> _morphAnim;

  @override
  void initState() {
    super.initState();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _morphCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _morphAnim = CurvedAnimation(
      parent: _morphCtrl,
      curve: Curves.easeInOutCubic,
    );

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _morphCtrl.dispose();
    _waveCtrl.dispose();
    _pageCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  void _onPage(int p) {
    setState(() => _page = p);
    p == 1 ? _morphCtrl.forward() : _morphCtrl.reverse();
  }

  void _addWater() =>
      setState(() => _waterMl = math.min(_waterMl + 200, _waterGoal));

  void _sendChat(String text) {
    if (text.trim().isEmpty) return;
    setState(() => _messages.add({'text': text.trim(), 'isAI': false}));
    _chatCtrl.clear();
    // TODO: Flask AI endpoint
  }

  // ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HC.bg,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(child: _buildBody()),
          _buildNavBar(),
        ],
      ),
    );
  }

  // ─── ÜST BAR ──────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      color: HC.topBar,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 6,
        bottom: 12,
        left: 20,
        right: 16,
      ),
      child: Row(
        children: [
          Text(
            'Prolife',
            style: GoogleFonts.nunito(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: HC.topBarTxt,
            ),
          ),
          const Spacer(),
          // Tarih etiketi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: HC.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _todayLabel(),
              style: GoogleFonts.nunito(
                fontSize: 11,
                color: HC.med,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _TopBtn(
            child: const Icon(
              Icons.notifications_outlined,
              color: HC.topBarTxt,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          _TopBtn(
            child: const Icon(
              Icons.person_outline_rounded,
              color: HC.topBarTxt,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return '${now.day} ${months[now.month - 1]}';
  }

  // ─── ANA GÖVDE ────────────────────────────────────────────
  Widget _buildBody() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final h = constraints.maxHeight;
        final w = constraints.maxWidth;

        // Küre boyutu: yüksekliğin %52'si, genişliğin %52'si (hangisi küçükse)
        final sphereW = math.min(w * 0.52, h * 0.52);

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: h),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  // ── Avatar + Küre satırı
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                      child: _buildAvatarAndSphere(sphereW, h),
                    ),
                  ),

                  // ── Alt widgets
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                    child: _buildBottomWidgets(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── AVATAR + KÜRE ────────────────────────────────────────
  Widget _buildAvatarAndSphere(double sphereW, double screenH) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // ── Sol: Avatar
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Konuşma balonu – avatara yakın, altına hizalı değil
              Positioned(
                top: 0,
                left: 4,
                right: 12,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, -0.12),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _SpeechBubble(
                    key: ValueKey(_page),
                    text: _page == 1
                        ? 'Senin için ne\nyapabilirim? '
                        : 'Hoş geldin\ntekrar! ',
                  ),
                ),
              ),

              // Avatar (alt hizalı, yüzen)
              Align(
                alignment: Alignment.bottomLeft,
                child: AnimatedBuilder(
                  animation: _floatAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _floatAnim.value),
                    child: child,
                  ),
                  child: Image.asset(
                    'assets/vita_avatar.png',
                    height: screenH * 0.50,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Sağ: Küre
        AnimatedBuilder(
          animation: _morphAnim,
          builder: (_, _) {
            final extraH = sphereW * 1.10 * (_morphAnim).value;
            final sphereH = sphereW + extraH;
            final radius = sphereW / 2;

            return Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SphereShell(
                  width: sphereW,
                  height: sphereH,
                  radius: radius,
                  child: PageView(
                    controller: _pageCtrl,
                    onPageChanged: _onPage,
                    children: [
                      _WaterPage(
                        waterMl: _waterMl,
                        goalMl: _waterGoal,
                        onAdd: _addWater,
                        waveCtrl: _waveCtrl,
                      ),
                      _ChatPage(
                        messages: _messages,
                        ctrl: _chatCtrl,
                        onSend: _sendChat,
                      ),
                      _CaloriePage(eaten: _caloriesIn, goal: _calGoal),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Sayfa dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      width: _page == i ? 20 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: _page == i ? HC.accent : HC.med,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            );
          },
        ),
      ],
    );
  }

  // ─── ALT WİDGET'LAR ───────────────────────────────────────
  Widget _buildBottomWidgets() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // ── Streak (arka plan yok, direkt)
        _StreakWidget(streak: _streak),
        const SizedBox(width: 12),
        // ── Aktivite butonu
        Expanded(
          child: _ActivityButton(
            onTap: () {
              // TODO: Aktivite sayfasına yönlendir
            },
          ),
        ),
      ],
    );
  }

  // ─── ALT NAVİGASYON BARI ──────────────────────────────────
  Widget _buildNavBar() {
    const items = [
      _NavItem(icon: Icons.home_rounded, label: 'Anasayfa'),
      _NavItem(icon: Icons.calendar_today_rounded, label: 'Rutin'),
      _NavItem(icon: Icons.fitness_center_rounded, label: 'Antrenman'),
      _NavItem(icon: Icons.local_fire_department_rounded, label: 'Kalori'),
      _NavItem(icon: Icons.person_rounded, label: 'Profil'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: HC.white,
        boxShadow: [
          BoxShadow(
            color: HC.dark.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == _navIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _navIndex = i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? HC.accent.withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            items[i].icon,
                            color: active ? HC.accent : HC.med,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          items[i].label,
                          style: GoogleFonts.nunito(
                            fontSize: 9.5,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: active ? HC.accent : HC.med,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  KÜRE KABUK
// ─────────────────────────────────────────────────────────────
class _SphereShell extends StatelessWidget {
  final double width, height, radius;
  final Widget child;

  const _SphereShell({
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const RadialGradient(
          center: Alignment(-0.28, -0.28),
          radius: 0.88,
          colors: [Color(0xFFFFFFFF), Color(0xFFD4EAE0), Color(0xFF9FC3B2)],
          stops: [0.0, 0.50, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: HC.accent.withValues(alpha: 0.30),
            blurRadius: 34,
            offset: const Offset(10, 18),
            spreadRadius: -6,
          ),
          BoxShadow(
            color: HC.white.withValues(alpha: 0.90),
            blurRadius: 6,
            offset: const Offset(-4, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  KONUŞMA BALONU
// ─────────────────────────────────────────────────────────────
class _SpeechBubble extends StatelessWidget {
  final String text;
  const _SpeechBubble({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Ana balon
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: HC.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: HC.dark.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              text,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: HC.dark,
                height: 1.45,
              ),
            ),
          ),
        ),
        // Küçük kuyruk – avatara işaret eder
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 2),
          child: CustomPaint(
            size: const Size(10, 10),
            painter: _BubbleTailPainter(),
          ),
        ),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, s.height / 2)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(p, Paint()..color = HC.white);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────────────────────
//  SAYFA 1 — SU TAKİBİ  (dalga animasyonlu)
// ─────────────────────────────────────────────────────────────
class _WaterPage extends StatelessWidget {
  final int waterMl, goalMl;
  final VoidCallback onAdd;
  final AnimationController waveCtrl;

  const _WaterPage({
    required this.waterMl,
    required this.goalMl,
    required this.onAdd,
    required this.waveCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (waterMl / goalMl).clamp(0.0, 1.0);

    return Container(
      color: const Color(0xFFF0FAFE),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/icons/ic_bottle.png', width: 28, height: 28),
              const SizedBox(width: 6),
              Text(
                'Su Takibi',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: HC.dark,
                ),
              ),
            ],
          ),

          // Animasyonlu bidon
          Expanded(
            child: Center(
              child: AnimatedBuilder(
                animation: waveCtrl,
                builder: (_, _) => CustomPaint(
                  size: const Size(72, 108),
                  painter: _WaterJugPainter(
                    level: pct,
                    wavePhase: waveCtrl.value * 2 * math.pi,
                  ),
                ),
              ),
            ),
          ),

          Text(
            '$waterMl / $goalMl ml',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: HC.accent,
            ),
          ),

          const SizedBox(height: 4),

          // +200ml butonu
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4DBBDA), Color(0xFF2296B4)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4DBBDA).withValues(alpha: 0.40),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/icons/ic_cup.png', width: 18, height: 18),
                  const SizedBox(width: 5),
                  Text(
                    '+200 ml',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 4),
          Text(
            '1 bardak = 200 ml',
            style: GoogleFonts.nunito(fontSize: 9, color: HC.med),
          ),
        ],
      ),
    );
  }
}

// ─── DALGA ANİMASYONLU SU BİDONU ─────────────────────────────
class _WaterJugPainter extends CustomPainter {
  final double level; // 0.0 – 1.0
  final double wavePhase; // 0 – 2π (animasyon)

  const _WaterJugPainter({required this.level, required this.wavePhase});

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;

    // ─ Bidon gövde path ─
    final body = Path()
      ..moveTo(w * 0.26, h * 0.12)
      ..lineTo(w * 0.10, h * 0.22)
      ..lineTo(w * 0.10, h * 0.88)
      ..quadraticBezierTo(w * 0.10, h * 0.98, w * 0.22, h * 0.98)
      ..lineTo(w * 0.78, h * 0.98)
      ..quadraticBezierTo(w * 0.90, h * 0.98, w * 0.90, h * 0.88)
      ..lineTo(w * 0.90, h * 0.22)
      ..lineTo(w * 0.74, h * 0.12)
      ..lineTo(w * 0.63, h * 0.12)
      ..lineTo(w * 0.60, h * 0.03)
      ..lineTo(w * 0.40, h * 0.03)
      ..lineTo(w * 0.37, h * 0.12)
      ..close();

    // ─ Arka plan ─
    canvas.drawPath(
      body,
      Paint()..color = Colors.white.withValues(alpha: 0.82),
    );

    // ─ Su (clip içinde) ─
    if (level > 0.005) {
      canvas.save();
      canvas.clipPath(body);

      // Su üst sınırı
      final topY = h * 0.20 + h * 0.65 * (1.0 - level);

      // Dalga path'i (birden fazla sinüs dalgası)
      final waterPath = Path();
      waterPath.moveTo(w * 0.10, topY);

      // Dalga yüzeyi – ince sinüs eğrisi
      const steps = 60;
      for (int i = 0; i <= steps; i++) {
        final xRatio = i / steps;
        final x = w * 0.10 + (w * 0.80) * xRatio;
        // İki frekans katmanı → daha organik görünüm
        final y =
            topY +
            3.5 * math.sin(wavePhase + xRatio * 2 * math.pi) +
            1.8 * math.sin(wavePhase * 1.6 + xRatio * 4 * math.pi);
        waterPath.lineTo(x, y);
      }

      waterPath
        ..lineTo(w * 0.90, h * 0.88)
        ..quadraticBezierTo(w * 0.90, h * 0.98, w * 0.78, h * 0.98)
        ..lineTo(w * 0.22, h * 0.98)
        ..quadraticBezierTo(w * 0.10, h * 0.98, w * 0.10, h * 0.88)
        ..close();

      // Gradient dolgu
      canvas.drawPath(
        waterPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [HC.waterLight.withValues(alpha: 0.90), HC.waterBlue],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );

      // Su yüzeyi parlama çizgisi
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.10, topY)
          ..quadraticBezierTo(
            w * 0.50,
            topY - 4 * math.sin(wavePhase),
            w * 0.90,
            topY,
          ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.50)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // İç parlaklık yansıması
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.18, topY + 6)
          ..quadraticBezierTo(
            w * 0.20,
            topY + h * 0.08,
            w * 0.24,
            topY + h * 0.12,
          ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );

      canvas.restore();
    }

    // ─ Outline ─
    canvas.drawPath(
      body,
      Paint()
        ..color = HC.med
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    // ─ Derece çizgileri ─
    for (int i = 1; i <= 3; i++) {
      final tickY = h * 0.26 + h * 0.56 * i / 4;
      canvas.drawLine(
        Offset(w * 0.80, tickY),
        Offset(w * 0.90, tickY),
        Paint()
          ..color = HC.med.withValues(alpha: 0.45)
          ..strokeWidth = 1.0,
      );
    }

    // ─ Cam yansıma şeridi ─
    final shine = Path()
      ..moveTo(w * 0.15, h * 0.24)
      ..quadraticBezierTo(w * 0.12, h * 0.42, w * 0.16, h * 0.60)
      ..lineTo(w * 0.22, h * 0.60)
      ..quadraticBezierTo(w * 0.18, h * 0.42, w * 0.22, h * 0.24)
      ..close();
    canvas.drawPath(
      shine,
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );
  }

  @override
  bool shouldRepaint(covariant _WaterJugPainter o) =>
      o.level != level || o.wavePhase != wavePhase;
}

// ─────────────────────────────────────────────────────────────
//  SAYFA 2 — AI CHAT
// ─────────────────────────────────────────────────────────────
class _ChatPage extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  final TextEditingController ctrl;
  final Function(String) onSend;

  const _ChatPage({
    required this.messages,
    required this.ctrl,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FFFC),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icons/ic_header_star.png',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Vita AI',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: HC.dark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(height: 1, color: HC.med.withValues(alpha: 0.25)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                final isAI = m['isAI'] as bool;
                return Align(
                  alignment: isAI
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    constraints: const BoxConstraints(maxWidth: 150),
                    decoration: BoxDecoration(
                      color: isAI ? HC.white : HC.accent,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: Radius.circular(isAI ? 2 : 12),
                        bottomRight: Radius.circular(isAI ? 12 : 2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: HC.dark.withValues(alpha: 0.06),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Text(
                      m['text'] as String,
                      style: GoogleFonts.nunito(
                        fontSize: 10.5,
                        color: isAI ? HC.dark : HC.white,
                        height: 1.45,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    style: GoogleFonts.nunito(fontSize: 11, color: HC.dark),
                    textInputAction: TextInputAction.send,
                    onSubmitted: onSend,
                    decoration: InputDecoration(
                      hintText: 'Bir şey sor...',
                      hintStyle: GoogleFonts.nunito(
                        fontSize: 11,
                        color: HC.med,
                      ),
                      filled: true,
                      fillColor: HC.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: HC.med.withValues(alpha: 0.30),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: HC.accent,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => onSend(ctrl.text),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: HC.accent,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: HC.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  SAYFA 3 — KALORİ TAKİBİ
// ─────────────────────────────────────────────────────────────
class _CaloriePage extends StatelessWidget {
  final int eaten, goal;
  const _CaloriePage({required this.eaten, required this.goal});

  @override
  Widget build(BuildContext context) {
    final pct = (eaten / goal).clamp(0.0, 1.0);
    final remaining = goal - eaten;

    return Container(
      color: const Color(0xFFFFFAF5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/icons/ic_calories_fire.png',
                width: 18,
                height: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Kalori',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: HC.dark,
                ),
              ),
            ],
          ),

          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(100, 100),
                  painter: _ArcPainter(progress: pct),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$eaten',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: HC.dark,
                      ),
                    ),
                    Text(
                      'kcal',
                      style: GoogleFonts.nunito(
                        fontSize: 9.5,
                        color: HC.med,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Text(
            'Hedef: $goal kcal',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: HC.accent,
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: HC.accent.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: remaining > 0
                ? Text(
                    '$remaining kcal kaldı',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HC.accent,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hedef tamam! ',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2AB36B),
                        ),
                      ),
                      Image.asset(
                        'assets/icons/ic_congrats.png',
                        width: 16,
                        height: 16,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  const _ArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    final radius = s.width / 2 - 9.0;
    const start = -math.pi * 0.75;
    const sweep = math.pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..color = HC.med.withValues(alpha: 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    if (progress > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep * progress,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: start,
            endAngle: start + sweep,
            colors: const [HC.calArc, HC.accent],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter o) => o.progress != progress;
}

// ─────────────────────────────────────────────────────────────
//  SERİ WİDGET  (arka plan yok, minimal)
// ─────────────────────────────────────────────────────────────
class _StreakWidget extends StatelessWidget {
  final int streak;
  const _StreakWidget({required this.streak});

  String get _streakIcon {
    if (streak >= 30) return 'assets/icons/ic_streak.png';
    if (streak >= 7) return 'assets/icons/ic_calories_fire.png';
    return 'assets/icons/ic_streak_2.png';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(_streakIcon, width: 40, height: 40),
        const SizedBox(height: 2),
        Text(
          '$streak',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: HC.dark,
          ),
        ),
        Text(
          'günlük seri',
          style: GoogleFonts.nunito(
            fontSize: 10,
            color: HC.med,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  AKTİVİTE BUTONU
//  Kendi görselinizi assets/activity_bg.png olarak ekleyin.
// ─────────────────────────────────────────────────────────────
class _ActivityButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ActivityButton({required this.onTap});
  @override
  State<_ActivityButton> createState() => _ActivityButtonState();
}

class _ActivityButtonState extends State<_ActivityButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HC.accent, HC.dark],
            ),
            boxShadow: [
              BoxShadow(
                color: HC.dark.withValues(alpha: 0.38),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // ──────────────────────────────────────────────
                //  KENDİ GÖRSELİNİZ BURAYA  (sağ taraf)
                //  assets/activity_bg.png  dosyasını ekleyin.
                //  Görseli ekleyince aşağıdaki satırı açın:
                // ──────────────────────────────────────────────
                //
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Image.asset(
                    'assets/activity_bg.png',
                    width: 110,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),

                // ──────────────────────────────────────────────
                //  GEÇİCİ placeholder (görsel yokken):
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 110,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          HC.dark.withValues(alpha: 0.25),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/icons/ic_camera.png',
                        width: 40,
                        height: 40,
                      ),
                    ),
                  ),
                ),

                // Yazı (sol)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 118, 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Günlük',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          color: HC.med,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Aktiviteyi\nBaşlat',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: HC.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.play_circle_fill_rounded,
                            color: HC.med,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Başla',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: HC.med,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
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

// ─────────────────────────────────────────────────────────────
//  NAV ITEM MODEL
// ─────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

// ─────────────────────────────────────────────────────────────
//  ÜST BAR BUTON
// ─────────────────────────────────────────────────────────────
class _TopBtn extends StatelessWidget {
  final Widget child;
  const _TopBtn({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HC.white.withValues(alpha: 0.12),
      ),
      child: Center(child: child),
    );
  }
}
