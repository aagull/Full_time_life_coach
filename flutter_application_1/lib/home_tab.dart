// ─────────────────────────────────────────────────────────────────────────────
//  home_tab.dart   –  lib/home_tab.dart   (v4)
//
//  KURULUM:
//  pubspec.yaml → flutter: assets:
//    - assets/home_bg.png
//    - assets/workout_btn_bg.png
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TC {
  static const accent = Color(0xFFF9D892);
  static const accent2 = Color(0xFFE3738C);
  static const willow = Color(0xFFBFCC6B);
  static const muted = Color(0xFF90908E);
  static const textLight = Color(0xFFF5EDD8);
  static const cardBg = Color(0x33FFFFFF);
  static const cardBorder = Color(0x55FFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
//  HOME TAB
// ─────────────────────────────────────────────────────────────────────────────
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _page = 0;

  // Su
  int _waterMl = 0;
  String _waterDate = '';
  static const _waterGoal = 4000;

  // Adım
  static const _steps = 4280;
  static const _stepGoal = 10000;

  // Kalori
  static const _kcalIn = 1240;
  static const _kcalGoal = 2100;

  // Streak
  static const _streakCount = 12;
  final Set<int> _doneDays = {0, 1, 2, 3};

  // Chat
  final _msgs = <Map<String, dynamic>>[
    {'text': 'Merhaba! Sana nasıl yardımcı olabilirim? 😊', 'ai': true},
  ];
  final _chatCtrl = TextEditingController();
  final _chatScroll = ScrollController();

  // Animasyonlar
  late AnimationController _waveCtrl; // su dalgası
  late AnimationController _ecgCtrl; // ECG border
  late AnimationController _morphCtrl; // küre şekil geçişi

  @override
  void initState() {
    super.initState();
    _checkWaterReset();

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _ecgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 8000),
    )..repeat();

    _morphCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  void _checkWaterReset() {
    final today = _todayStr();
    if (_waterDate != today) {
      _waterMl = 0;
      _waterDate = today;
    }
  }

  String _todayStr() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}'
        '-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _ecgCtrl.dispose();
    _morphCtrl.dispose();
    _pageCtrl.dispose();
    _chatCtrl.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  void _onPageChanged(int p) {
    setState(() => _page = p);
    if (p == 1) {
      _morphCtrl.forward();
    } else {
      _morphCtrl.reverse();
    }
  }

  void _addWater() {
    _checkWaterReset();
    setState(() => _waterMl = math.min(_waterMl + 200, _waterGoal));
  }

  void _sendMsg(String t) {
    if (t.trim().isEmpty) return;
    setState(() => _msgs.add({'text': t.trim(), 'ai': false}));
    _chatCtrl.clear();
    Future.delayed(const Duration(milliseconds: 60), () {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ─── Küre boyut / şekil hesabı ─────────────────────────────────────────
  double _sphereH(double sw) => _page == 1 ? sw * 1.72 : sw * 1.22;

  BorderRadius _sphereRadius(double sw) => _page == 1
      ? BorderRadius.circular(48) // köşeli dikdörtgen
      : BorderRadius.circular(sw / 2); // yuvarlak

  // ───────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Arka plan
          Image.asset('assets/images/home_bg.png', fit: BoxFit.cover),

          Container(color: Colors.black.withValues(alpha: 0.55)),

          SafeArea(
            child: Column(
              children: [
                _topBar(),
                const SizedBox(height: 10),
                Expanded(child: _scrollBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Üst bar
  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 16, 0),
    child: Row(
      children: [
        Text(
          'Prolife',
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TC.accent,
          ),
        ),
        const Spacer(),
        _GlassBtn(
          child: const Icon(
            Icons.notifications_outlined,
            color: TC.textLight,
            size: 19,
          ),
        ),
        const SizedBox(width: 8),
        _GlassBtn(
          child: const Icon(
            Icons.person_outline_rounded,
            color: TC.textLight,
            size: 19,
          ),
        ),
      ],
    ),
  );

  // ── Kaydırılabilir gövde
  Widget _scrollBody() {
    return LayoutBuilder(
      builder: (ctx, box) {
        final sw = box.maxWidth * 0.86;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).padding.bottom + 14,
          ),
          child: Column(
            children: [
              const SizedBox(height: 4),
              _streakRow(),
              const SizedBox(height: 14),

              // ── Küre (ECG kenarlı + AnimatedContainer)
              Center(
                child: AnimatedBuilder(
                  animation: _morphCtrl,
                  builder: (_, _) {
                    final t = CurvedAnimation(
                      parent: _morphCtrl,
                      curve: Curves.easeInOutCubic,
                    ).value;
                    final curH = sw * 1.22 + (sw * 1.72 - sw * 1.22) * t;
                    final rRound = sw / 2;
                    final rRect = 48.0;
                    final curR = rRound + (rRect - rRound) * t;
                    final showECG = _page != 1;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // ECG border (sayfa 0 ve 2) — kürenin kenarlığı painter'dan geliyor
                        if (showECG)
                          AnimatedBuilder(
                            animation: _ecgCtrl,
                            builder: (_, _) => CustomPaint(
                              size: Size(sw + 32, curH + 32),
                              painter: _EcgBorderPainter(
                                sw: sw,
                                sh: curH,
                                phase: _ecgCtrl.value,
                              ),
                            ),
                          ),

                        // Küre kendisi
                        Container(
                          width: sw,
                          height: curH,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(curR),
                            gradient: RadialGradient(
                              center: const Alignment(-0.35, -0.35),
                              radius: 0.95,
                              colors: [
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0.10),
                                Colors.white.withValues(alpha: 0.04),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                            border: showECG
                                ? null
                                : Border.all(color: TC.cardBorder, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: TC.accent.withValues(alpha: 0.18),
                                blurRadius: 50,
                                offset: const Offset(0, 20),
                                spreadRadius: -6,
                              ),
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(-3, -3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(curR),
                            child: PageView(
                              controller: _pageCtrl,
                              onPageChanged: _onPageChanged,
                              children: [
                                _SplitPage(
                                  waterMl: _waterMl,
                                  goalMl: _waterGoal,
                                  steps: _steps,
                                  stepGoal: _stepGoal,
                                  onAdd: _addWater,
                                  waveCtrl: _waveCtrl,
                                ),
                                _ChatPage(
                                  msgs: _msgs,
                                  ctrl: _chatCtrl,
                                  scroll: _chatScroll,
                                  onSend: _sendMsg,
                                ),
                                _CaloriePage(eaten: _kcalIn, goal: _kcalGoal),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOut,
                    width: _page == i ? 24 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _page == i
                          ? TC.accent
                          : TC.muted.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Workout butonu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: _WorkoutButton(onTap: () {}),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Streak satırı
  Widget _streakRow() {
    final todayIdx = DateTime.now().weekday - 1;
    const labels = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: TC.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TC.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  7,
                  (i) => _DayDot(
                    label: labels[i],
                    isToday: i == todayIdx,
                    isDone: _doneDays.contains(i),
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              width: 1.5,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TC.cardBorder.withValues(alpha: 0),
                    TC.cardBorder,
                    TC.cardBorder.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/icons/ic_calories_fire.png',
                  width: 40,
                  height: 40,
                ),
                Text(
                  '$_streakCount',
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: TC.accent,
                  ),
                ),
                Text(
                  'streak',
                  style: GoogleFonts.nunito(
                    fontSize: 9,
                    color: TC.muted,
                    fontWeight: FontWeight.w600,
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

// ─────────────────────────────────────────────────────────────────────────────
//  ECG BORDER PAINTER  v2
//  Kürenin SINIRI kendisi kalp ritmi animasyonuyla titreşir.
//  5 noktada, farklı zamanlarda kısa QRS spike'ları çıkar.
//  Spike'lar kürenin dışına doğru uzanır, bitişte normale döner.
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  YENİ ECG BORDER PAINTER
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  YENİ ECG BORDER PAINTER (Görünüp Kaybolan Sakin Ritimler)
// ─────────────────────────────────────────────────────────────────────────────
class _EcgBorderPainter extends CustomPainter {
  final double sw, sh, phase;

  const _EcgBorderPainter({
    required this.sw,
    required this.sh,
    required this.phase,
  });

  ({Offset pt, Offset n}) _borderPoint(double t) {
    final r = sw / 2;
    final side = sh - sw;
    final arc = math.pi * r;
    final total = 2 * arc + 2 * side;
    final dist = (t % 1.0) * total;

    if (dist < arc) {
      final angle = math.pi - (dist / arc) * math.pi;
      return (
        pt: Offset(sw / 2 + r * math.cos(angle), r - r * math.sin(angle)),
        n: Offset(math.cos(angle), -math.sin(angle)),
      );
    } else if (dist < arc + side) {
      final frac = (dist - arc) / side;
      return (pt: Offset(sw, r + side * frac), n: const Offset(1, 0));
    } else if (dist < 2 * arc + side) {
      final angle = ((dist - arc - side) / arc) * math.pi;
      return (
        pt: Offset(
          sw / 2 + r * math.cos(angle),
          r + side + r * math.sin(angle),
        ),
        n: Offset(math.cos(angle), math.sin(angle)),
      );
    } else {
      final frac = (dist - 2 * arc - side) / side;
      return (pt: Offset(0, r + side - side * frac), n: const Offset(-1, 0));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(16, 16); // Kayma sorununu çözen merkezleme

    final path = Path();
    const int segments = 250;

    for (int i = 0; i <= segments; i++) {
      final double t = i / segments;
      final bp = _borderPoint(t);
      double displacement = 0.0;

      for (int p = 0; p < 3; p++) {
        final double pulsePos = (phase + p * 0.333) % 1.0;
        double dist = t - pulsePos;
        if (dist > 0.5) dist -= 1.0;
        if (dist < -0.5) dist += 1.0;

        if (dist.abs() < 0.05) {
          final localX = dist;

          // YENİ EFEKT: Ritimlerin yanıp sönmesini (kaybolmasını) sağlayan matematik
          // Sinüs dalgası sayesinde ritimler belirli aralıklarla 0'a (düz çizgi) düşer
          final double fade = math.sin(phase * math.pi * 4 + p * 2.0);
          final double visibility = math.max(0.0, fade * 1.2 - 0.2);

          // Visibility 0 olduğunda ampModifier da 0 olur ve çizgi tamamen düzleşir
          final ampModifier =
              visibility *
              (0.5 + 0.8 * math.sin(p * 13.5 + phase * math.pi * 2).abs());

          if (ampModifier > 0.01) {
            // Gerçekçi Kalp Ritmi Formülü
            if (localX >= -0.04 && localX < -0.02) {
              displacement +=
                  math.sin((localX + 0.04) * math.pi / 0.02) *
                  2.5 *
                  ampModifier;
            } else if (localX >= -0.02 && localX < -0.01) {
              displacement -=
                  math.cos((localX + 0.015) * math.pi * 100) *
                  4.0 *
                  ampModifier;
            } else if (localX >= -0.01 && localX <= 0.01) {
              displacement +=
                  math.cos(localX * math.pi * 50) * 16.0 * ampModifier;
            } else if (localX > 0.01 && localX <= 0.02) {
              displacement -=
                  math.cos((localX - 0.015) * math.pi * 100) *
                  5.0 *
                  ampModifier;
            } else if (localX > 0.02 && localX <= 0.05) {
              displacement +=
                  math.sin((localX - 0.02) * math.pi / 0.03) *
                  3.5 *
                  ampModifier;
            }
          }
        }
      }

      final point = bp.pt + bp.n * displacement;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    // İnce Ana Çizgi
    canvas.drawPath(
      path,
      Paint()
        ..color = TC.accent
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Glow Efekti
    canvas.drawPath(
      path,
      Paint()
        ..color = TC.accent.withValues(alpha: 0.35)
        ..strokeWidth = 6.0
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _EcgBorderPainter o) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 1 — ÇAPRAZ BÖLÜNMÜŞ: SU (sol) + ADIM (sağ)
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 1 — ÇAPRAZ BÖLÜNMÜŞ: SU (sol) + ADIM (sağ)
// ─────────────────────────────────────────────────────────────────────────────
class _SplitPage extends StatelessWidget {
  final int waterMl, goalMl, steps, stepGoal;
  final VoidCallback onAdd;
  final AnimationController waveCtrl;

  const _SplitPage({
    required this.waterMl,
    required this.goalMl,
    required this.steps,
    required this.stepGoal,
    required this.onAdd,
    required this.waveCtrl,
  });
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;

        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 18.0,
              sigmaY: 18.0,
            ), // 18.0 Buzlu cam efekti
            child: Stack(
              children: [
                // ── Sol yarım: Su (açık mavi tonu)
                Positioned(
                  left: 0,
                  top: 0,
                  width: w,
                  height: h,
                  child: CustomPaint(painter: _LeftBgPainter()),
                ),
                // ── Sağ yarım: Adım (koyu ton)
                Positioned(
                  left: 0,
                  top: 0,
                  width: w,
                  height: h,
                  child: CustomPaint(painter: _RightBgPainter()),
                ),
                // ── Çapraz ayırıcı çizgi
                Positioned.fill(
                  child: CustomPaint(painter: _DiagonalDividerPainter()),
                ),
                // ── Sol içerik: SU
                Positioned(
                  left: 0,
                  top: 0,
                  width: w * 0.54,
                  height: h,
                  child: ClipPath(
                    clipper: _LeftClipper(),
                    child: _WaterHalf(
                      waterMl: waterMl,
                      goalMl: goalMl,
                      onAdd: onAdd,
                      waveCtrl: waveCtrl,
                    ),
                  ),
                ),
                // ── Sağ içerik: ADIM
                Positioned(
                  right: 0,
                  top: 0,
                  width: w * 0.50,
                  height: h,
                  child: ClipPath(
                    clipper: _RightClipper(fullW: w),
                    child: _StepsHalf(steps: steps, stepGoal: stepGoal),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Sol arka plan (mavi tonlu - ŞEFFAFLAŞTIRILDI)
class _LeftBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width * 0.72, 0)
      ..lineTo(s.width * 0.38, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(
              0xFF1F92C0,
            ).withValues(alpha: 0.15), // Kalın renk inceltildi
            const Color(0xFF1A3A5C).withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// Sağ arka plan (yeşil tonlu - ŞEFFAFLAŞTIRILDI)
class _RightBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * 0.72, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width, s.height)
      ..lineTo(s.width * 0.38, s.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            TC.willow.withValues(alpha: 0.15), // Kalın renk inceltildi
            const Color(0xFF1B2810).withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// Çapraz ayırıcı çizgi
class _DiagonalDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawLine(
      Offset(s.width * 0.72, 0),
      Offset(s.width * 0.38, s.height),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    // Glow
    canvas.drawLine(
      Offset(s.width * 0.72, 0),
      Offset(s.width * 0.38, s.height),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.07)
        ..strokeWidth = 5.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _LeftClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(_) => false;
}

class _RightClipper extends CustomClipper<Path> {
  final double fullW;
  const _RightClipper({required this.fullW});
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(_) => false;
}

// ─── Sol yarım: SU ───────────────────────────────────────────────────────────
class _WaterHalf extends StatelessWidget {
  final int waterMl, goalMl;
  final VoidCallback onAdd;
  final AnimationController waveCtrl;
  const _WaterHalf({
    required this.waterMl,
    required this.goalMl,
    required this.onAdd,
    required this.waveCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (waterMl / goalMl).clamp(0.0, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center, // her şeyi ortaya topla
      children: [
        // Başlık
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icons/ic_bottle.png', width: 36, height: 36),
            const SizedBox(width: 5),
            Text(
              'Su',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: TC.textLight,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Bidon — sabit boyut, ortada
        AnimatedBuilder(
          animation: waveCtrl,
          builder: (_, _) => CustomPaint(
            size: const Size(64, 94),
            painter: _JugPainter(
              level: pct,
              wavePhase: waveCtrl.value * 2 * math.pi,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // ml metni
        Text(
          '$waterMl / $goalMl ml',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: TC.accent,
          ),
        ),

        const SizedBox(height: 10),

        // +200 ml butonu
        GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF56BFDF), Color(0xFF1F92C0)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF56BFDF).withValues(alpha: 0.40),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '+200 ml',
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '1 bardak = 200 ml',
          style: GoogleFonts.nunito(
            fontSize: 7.5,
            color: TC.muted.withValues(alpha: 0.70),
          ),
        ),
      ],
    );
  }
}

// ─── Sağ yarım: ADIM ─────────────────────────────────────────────────────────
class _StepsHalf extends StatelessWidget {
  final int steps, stepGoal;
  const _StepsHalf({required this.steps, required this.stepGoal});

  @override
  Widget build(BuildContext context) {
    final pct = (steps / stepGoal).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/icons/ic_step.png', width: 40, height: 40),
          const SizedBox(height: 8),
          Text(
            'Adım',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: TC.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$steps',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: TC.willow,
            ),
          ),
          Text(
            '/ $stepGoal',
            style: GoogleFonts.nunito(fontSize: 9.5, color: TC.muted),
          ),
          const SizedBox(height: 12),

          // Dairesel ilerleme
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(72, 72),
                  painter: _StepArcPainter(progress: pct),
                ),
                Text(
                  '${(pct * 100).round()}%',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: TC.willow,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Text(
            'Google Fit\nbağlanacak',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 8,
              color: TC.muted.withValues(alpha: 0.65),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepArcPainter extends CustomPainter {
  final double progress;
  const _StepArcPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width / 2 - 6;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    if (progress > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = TC.willow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StepArcPainter o) => o.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
//  DALGA ANİMASYONLU BİDON
// ─────────────────────────────────────────────────────────────────────────────
class _JugPainter extends CustomPainter {
  final double level, wavePhase;
  const _JugPainter({required this.level, required this.wavePhase});

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = Path()
      ..moveTo(w * .27, h * .11)
      ..lineTo(w * .09, h * .21)
      ..lineTo(w * .09, h * .88)
      ..quadraticBezierTo(w * .09, h * .98, w * .22, h * .98)
      ..lineTo(w * .78, h * .98)
      ..quadraticBezierTo(w * .91, h * .98, w * .91, h * .88)
      ..lineTo(w * .91, h * .21)
      ..lineTo(w * .73, h * .11)
      ..lineTo(w * .63, h * .11)
      ..lineTo(w * .60, h * .02)
      ..lineTo(w * .40, h * .02)
      ..lineTo(w * .37, h * .11)
      ..close();

    canvas.drawPath(
      body,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );

    if (level > 0.005) {
      canvas.save();
      canvas.clipPath(body);
      final topY = h * .19 + h * .65 * (1 - level);
      final water = Path()..moveTo(w * .09, topY);
      for (int i = 0; i <= 80; i++) {
        final xr = i / 80;
        final x = w * .09 + w * .82 * xr;

        // YENİ: Kusursuz sonsuz döngü (Seamless Loop) için tam sayı çarpanlar kullanıldı.
        final y =
            topY +
            4.2 * math.sin(wavePhase + xr * 2 * math.pi) +
            2.0 * math.sin(wavePhase * 2 + xr * 4 * math.pi) +
            1.0 * math.sin(wavePhase * 3 + xr * 6 * math.pi);

        water.lineTo(x, y);
      }
      water
        ..lineTo(w * .91, h * .88)
        ..quadraticBezierTo(w * .91, h * .98, w * .78, h * .98)
        ..lineTo(w * .22, h * .98)
        ..quadraticBezierTo(w * .09, h * .98, w * .09, h * .88)
        ..close();
      canvas.drawPath(
        water,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFAEDFF2).withValues(alpha: 0.90),
              const Color(0xFF38B2D4),
            ],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * .09, topY + 2)
          ..lineTo(w * .91, topY + 2),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = 1.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    canvas.drawPath(
      body,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    for (int i = 1; i <= 3; i++) {
      final ty = h * .24 + h * .56 * i / 4;
      canvas.drawLine(
        Offset(w * .81, ty),
        Offset(w * .91, ty),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..strokeWidth = 1.0,
      );
    }

    canvas.drawPath(
      Path()
        ..moveTo(w * .15, h * .23)
        ..quadraticBezierTo(w * .12, h * .44, w * .17, h * .62)
        ..lineTo(w * .22, h * .62)
        ..quadraticBezierTo(w * .18, h * .44, w * .22, h * .23)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );

    // Dambıl
    _dumbbell(canvas, Offset(w * .50, h * .055), w * .38);
  }

  void _dumbbell(Canvas canvas, Offset c, double size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.80);
    final bH = size * .12, bW = size, hW = size * .20, hH = size * .36;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: bW, height: bH),
        Radius.circular(bH / 2),
      ),
      p,
    );
    for (final dx in [-1, 1]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx + dx * (bW / 2 - hW / 2), c.dy),
            width: hW,
            height: hH,
          ),
          const Radius.circular(3),
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JugPainter o) =>
      o.level != level || o.wavePhase != wavePhase;
}

// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 2 — AI CHAT
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 2 — AI CHAT
// ─────────────────────────────────────────────────────────────────────────────
class _ChatPage extends StatelessWidget {
  final List<Map<String, dynamic>> msgs;
  final TextEditingController ctrl;
  final ScrollController scroll;
  final Function(String) onSend;
  const _ChatPage({
    required this.msgs,
    required this.ctrl,
    required this.scroll,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    // YENİ: Sayfanın şeffaf görünmemesi için koyu arka plan eklendi
    return Container(
      color: const Color(0xFF111424).withValues(alpha: 0.85),
      child: Column(
        children: [
          // Başlık
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [TC.accent, TC.accent2]),
                  ),
                  // TODO: Image.asset('assets/vita_logo.png')
                  child: const Center(
                    child: Text(
                      '✦',
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vita AI',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: TC.textLight,
                        ),
                      ),
                      Text(
                        'Kişisel sağlık asistanın',
                        style: GoogleFonts.nunito(
                          fontSize: 9.5,
                          color: TC.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: TC.willow.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: TC.willow.withValues(alpha: 0.40),
                    ),
                  ),
                  child: Text(
                    'Çevrimiçi',
                    style: GoogleFonts.nunito(
                      fontSize: 9,
                      color: TC.willow,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Mesajlar
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              itemCount: msgs.length,
              itemBuilder: (_, i) {
                final m = msgs[i];
                final isAI = m['ai'] as bool;
                return Align(
                  alignment: isAI
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.55,
                    ),
                    decoration: BoxDecoration(
                      color: isAI
                          ? Colors.white.withValues(alpha: 0.10)
                          : TC.accent.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: Radius.circular(isAI ? 2 : 14),
                        bottomRight: Radius.circular(isAI ? 14 : 2),
                      ),
                      border: Border.all(
                        color: isAI
                            ? Colors.white.withValues(alpha: 0.10)
                            : TC.accent.withValues(alpha: 0.40),
                      ),
                    ),
                    child: Text(
                      m['text'] as String,
                      style: GoogleFonts.nunito(
                        fontSize: 11.5,
                        color: isAI ? TC.textLight : const Color(0xFF1A1A2E),
                        height: 1.45,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Giriş
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: TC.textLight,
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: onSend,
                    decoration: InputDecoration(
                      hintText: 'Bir şey sor ya da anlat...',
                      hintStyle: GoogleFonts.nunito(
                        fontSize: 11.5,
                        color: TC.muted,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.07),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: TC.accent,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => onSend(ctrl.text),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [TC.accent, TC.accent2]),
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Color(0xFF1A1A2E),
                      size: 17,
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

// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 3 — KALORİ
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  SAYFA 3 — KALORİ
// ─────────────────────────────────────────────────────────────────────────────
class _CaloriePage extends StatelessWidget {
  final int eaten, goal;
  const _CaloriePage({required this.eaten, required this.goal});

  @override
  Widget build(BuildContext context) {
    final pct = (eaten / goal).clamp(0.0, 1.0);
    final left = goal - eaten;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 18.0,
          sigmaY: 18.0,
        ), // 18.0 Buzlu cam efekti
        child: Container(
          color: Colors.white.withValues(
            alpha: 0.12,
          ), // Profil ekranındaki beyaz buzlu cam rengi
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icons/ic_calories_fire.png',
                    width: 30,
                    height: 30,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Kalori Takibi',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: TC.textLight,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(130, 130),
                      painter: _ArcPainter(progress: pct),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$eaten',
                          style: GoogleFonts.nunito(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: TC.textLight,
                          ),
                        ),
                        Text(
                          'kcal',
                          style: GoogleFonts.nunito(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: TC.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: TC.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: TC.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _KCalStat('Hedef', '$goal kcal'),
                    Container(width: 1, height: 28, color: TC.cardBorder),
                    _KCalStat('Kalan', left > 0 ? '$left kcal' : 'Tamam 🎉'),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [TC.accent2, Color(0xFFC45070)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: TC.accent2.withValues(alpha: 0.38),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    '+ Öğün Ekle',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KCalStat extends StatelessWidget {
  final String label, value;
  const _KCalStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: GoogleFonts.nunito(
          fontSize: 9.5,
          color: TC.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: TC.textLight,
        ),
      ),
    ],
  );
}

class _ArcPainter extends CustomPainter {
  final double progress;
  const _ArcPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width / 2 - 10;
    const st = -math.pi * .75;
    const sw = math.pi * 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      st,
      sw,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
    if (progress > .01) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        st,
        sw * progress,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: st,
            endAngle: st + sw,
            colors: const [TC.accent2, TC.accent],
          ).createShader(Rect.fromCircle(center: c, radius: r))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter o) => o.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
//  WORKOUT BUTONU
// ─────────────────────────────────────────────────────────────────────────────
class _WorkoutButton extends StatefulWidget {
  final VoidCallback onTap;
  const _WorkoutButton({required this.onTap});
  @override
  State<_WorkoutButton> createState() => _WorkoutButtonState();
}

class _WorkoutButtonState extends State<_WorkoutButton> {
  bool _p = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _p = true),
      onTapUp: (_) {
        setState(() => _p = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _p = false),
      child: AnimatedScale(
        scale: _p ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: TC.cardBorder),
            boxShadow: [
              BoxShadow(
                color: TC.accent.withValues(alpha: 0.22),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: Colors.white.withValues(alpha: 0.08)),

                // ── GÖRSEL ALANI (140px sağdan) ─────────────────────────────
                // assets/workout_btn_bg.png ekleyince açın:
                // Positioned(right:0,top:0,bottom:0,
                //   child:Image.asset('assets/workout_btn_bg.png',
                //       width:140,fit:BoxFit.cover,
                //       alignment:Alignment.centerRight)),
                // ────────────────────────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 148, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Today's Workout",
                              style: GoogleFonts.nunito(
                                fontSize: 10.5,
                                color: TC.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Başlat',
                              style: GoogleFonts.nunito(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: TC.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: TC.accent.withValues(alpha: 0.18),
                          border: Border.all(
                            color: TC.accent.withValues(alpha: 0.50),
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: TC.accent,
                          size: 20,
                        ),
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

// ─── Gün noktası
class _DayDot extends StatelessWidget {
  final String label;
  final bool isToday, isDone;
  const _DayDot({
    required this.label,
    required this.isToday,
    required this.isDone,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isDone
          ? TC.willow.withValues(alpha: 0.85)
          : Colors.white.withValues(alpha: 0.08),
      border: Border.all(
        color: isToday
            ? TC.accent
            : isDone
            ? TC.willow
            : TC.cardBorder,
        width: isToday ? 2.0 : 1.0,
      ),
      boxShadow: isToday
          ? [
              BoxShadow(
                color: TC.accent.withValues(alpha: 0.50),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ]
          : null,
    ),
    child: Center(
      child: Text(
        label,
        style: GoogleFonts.nunito(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isDone
              ? Colors.white
              : isToday
              ? TC.accent
              : TC.muted,
        ),
      ),
    ),
  );
}

// ─── Üst bar butonu
class _GlassBtn extends StatelessWidget {
  final Widget child;
  const _GlassBtn({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: TC.cardBg,
      border: Border.all(color: TC.cardBorder),
    ),
    child: Center(child: child),
  );
}

