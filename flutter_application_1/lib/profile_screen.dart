// ─────────────────────────────────────────────────────────────────────────────
// profile_screen.dart  —  lib/profile_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// KURULUM:
//   1. profile_bg.png dosyasını → assets/images/profile_bg.png konumuna koy
//   2. pubspec.yaml'a ekle:
//      flutter:
//        assets:
//          - assets/images/profile_bg.png
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart' show AppColors;

// ── Lokal renk paleti (deneme — beğenince main.dart'a taşı) ──────────────────
class _C {
  static const accent = Color(0xFFF9D892); // marzipan
  static const accent2 = Color(0xFFE3738C); // lilium
  static const willow = Color(0xFFBFCC6B); // willow
  static const muted = Color(0xFF90908E); // star dust
  static const textLight = Color(0xFFF5EDD8);
  static const cardBg = Color(0x33FFFFFF); // buzlu cam beyazı
  static const cardBorder = Color(0x55FFFFFF);
}

String trainingIcon(String category) {
  switch (category) {
    case 'strength':
      return 'assets/icons/ic_sub_upper.png';
    case 'cardio':
      return 'assets/icons/ic_routine_workout.png';
    case 'yoga':
      return 'assets/icons/ic_cat_yoga.png';
    case 'stretch':
      return 'assets/icons/ic_sub_flex.png';
    case 'hiit':
      return 'assets/icons/ic_calories_fire.png';
    case 'walk':
      return 'assets/icons/ic_routine_walking.png';
    default:
      return 'assets/icons/ic_routine_workout.png';
  }
}

// ─────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────
class _DayStat {
  final String day;
  final double progress;
  final int calories;
  final int steps;
  final double water;
  const _DayStat({
    required this.day,
    required this.progress,
    required this.calories,
    required this.steps,
    required this.water,
  });
}

class _Training {
  final String title;
  final String category;
  final String timeAgo;
  final int duration;
  final int caloriesBurned;
  const _Training({
    required this.title,
    required this.category,
    required this.timeAgo,
    required this.duration,
    required this.caloriesBurned,
  });
}

// ─────────────────────────────────────────────
// PROFILE SCREEN
// ─────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  final String _name = 'Ahmet Yılmaz';
  final String _email = 'ahmet@prolife.app';
  final double _height = 178;
  final double _weight = 74.5;

  int _selectedDayIndex = 4;

  final List<_DayStat> _weekStats = const [
    _DayStat(
      day: 'Pzt',
      progress: 0.90,
      calories: 420,
      steps: 9200,
      water: 2.1,
    ),
    _DayStat(
      day: 'Sal',
      progress: 0.65,
      calories: 310,
      steps: 6800,
      water: 1.8,
    ),
    _DayStat(
      day: 'Çar',
      progress: 1.00,
      calories: 580,
      steps: 11200,
      water: 2.5,
    ),
    _DayStat(
      day: 'Per',
      progress: 0.45,
      calories: 210,
      steps: 4900,
      water: 1.4,
    ),
    _DayStat(
      day: 'Cum',
      progress: 0.75,
      calories: 370,
      steps: 8342,
      water: 2.0,
    ),
    _DayStat(
      day: 'Cmt',
      progress: 0.30,
      calories: 140,
      steps: 3100,
      water: 1.1,
    ),
    _DayStat(day: 'Paz', progress: 0.00, calories: 0, steps: 0, water: 0.0),
  ];

  final List<_Training> _trainings = const [
    _Training(
      title: 'Bulgar Squat',
      category: 'strength',
      timeAgo: '2 gün önce',
      duration: 45,
      caloriesBurned: 320,
    ),

    _Training(
      title: 'Kondisyon Egzersizi',
      category: 'cardio',
      timeAgo: '4 gün önce',
      duration: 30,
      caloriesBurned: 210,
    ),

    _Training(
      title: 'Sabah Koşusu',
      category: 'cardio',
      timeAgo: '5 gün önce',
      duration: 35,
      caloriesBurned: 280,
    ),
  ];

  _DayStat get _selected => _weekStats[_selectedDayIndex];
  double get _bmi => _weight / ((_height / 100) * (_height / 100));

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Arka plan görseli ──────────────────────────────────────────
          Image.asset(
            'assets/images/profile_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),

          // ── 2. Hafif karartma katmanı (okunabilirlik için) ────────────────
          Container(color: Colors.black.withValues(alpha: 0.38)),

          // ── 3. İçerik ────────────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverToBoxAdapter(child: const SizedBox(height: 20)),
                  SliverToBoxAdapter(child: _buildStatisticsCard()),
                  SliverToBoxAdapter(child: const SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildTrainingsCard()),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // HEADER
  // ─────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Üst bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profil',
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _C.textLight,
                ),
              ),
              _GlassChip(
                icon: Icons.edit_outlined,
                label: 'Düzenle',
                onTap: _showEditSheet,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Avatar sol, bilgiler sağ
          Row(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [_C.accent, _C.accent2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _C.accent.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('👤', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                        border: Border.all(color: _C.accent, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        size: 12,
                        color: _C.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name,
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _email,
                      style: GoogleFonts.nunito(fontSize: 12, color: _C.muted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _GlassMiniTag(
                          label:
                              '${_height.toInt()} cm · ${_weight.toStringAsFixed(1)} kg',
                        ),
                        const SizedBox(width: 8),
                        _GlassMiniTag(
                          label: 'BMI ${_bmi.toStringAsFixed(1)}',
                          color: _C.willow,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // STATİSTİKLER — buzlu cam kart
  // ─────────────────────────────────────────────
  Widget _buildStatisticsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'İstatistikler',
                  style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _C.textLight,
                  ),
                ),
                Text(
                  'Bu hafta',
                  style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.15)),
            const SizedBox(height: 16),

            // Sol: gün detayı | Sağ: bar chart
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildDayDetail(),
                const SizedBox(width: 20),
                Expanded(child: _buildBarChart()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetail() {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_C.accent, _C.accent2]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _selected.day,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1C1209),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _DetailRow(
            icon: 'assets/icons/ic_calories_fire.png',
            label: 'Kalori',
            value: '${_selected.calories} kcal',
          ),

          _DetailRow(
            icon: 'assets/icons/ic_step.png',
            label: 'Adım',
            value: _selected.steps > 0 ? _selected.steps.toString() : '—',
          ),

          _DetailRow(
            icon: 'assets/icons/ic_bottle.png',
            label: 'Su',
            value: _selected.water > 0
                ? '${_selected.water.toStringAsFixed(1)} L'
                : '—',
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    const double maxBarH = 90.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_weekStats.length, (i) {
        final stat = _weekStats[i];
        final isSelected = i == _selectedDayIndex;
        final barH = (stat.progress * maxBarH).clamp(8.0, maxBarH);

        return GestureDetector(
          onTap: () => setState(() => _selectedDayIndex = i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: 22,
                height: barH,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_C.accent, _C.accent2],
                        )
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.30),
                            Colors.white.withValues(alpha: 0.12),
                          ],
                        ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: _C.accent.withValues(alpha: 0.40),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                stat.day,
                style: GoogleFonts.nunito(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected ? _C.accent : _C.muted,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => _EditProfileSheet(
        name: _name,
        height: _height,
        weight: _weight,
        email: _email,
      ),
    );
  }

  Widget _buildTrainingsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        child: Column(
          children: [
            // Başlık
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrenmanlar',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                    Text(
                      'Bu hafta',
                      style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, anim, __) =>
                            const TrainingsDetailScreen(),
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(
                              opacity: CurvedAnimation(
                                parent: anim,
                                curve: Curves.easeOut,
                              ),
                              child: SlideTransition(
                                position:
                                    Tween<Offset>(
                                      begin: const Offset(0.04, 0),
                                      end: Offset.zero,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: anim,
                                        curve: Curves.easeOutCubic,
                                      ),
                                    ),
                                child: child,
                              ),
                            ),
                        transitionDuration: const Duration(milliseconds: 350),
                      ),
                    );
                  },
                  child: Text(
                    'Tümünü Gör',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _C.accent,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.15)),

            // İlk 2 training
            ...List.generate(
              _trainings.length > 2 ? 2 : _trainings.length,
              (i) => _TrainingTile(training: _trainings[i]),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TRAININGS DETAY SAYFASI
// ─────────────────────────────────────────────
class TrainingsDetailScreen extends StatelessWidget {
  const TrainingsDetailScreen({super.key});

  static const List<_Training> _all = [
    _Training(
      title: 'Bulgar Squat',
      category: 'strength',
      timeAgo: '2 gün önce',
      duration: 45,
      caloriesBurned: 320,
    ),

    _Training(
      title: 'Kondisyon Egzersizi',
      category: 'cardio',
      timeAgo: '4 gün önce',
      duration: 30,
      caloriesBurned: 210,
    ),

    _Training(
      title: 'Sabah Koşusu',
      category: 'cardio',
      timeAgo: '5 gün önce',
      duration: 35,
      caloriesBurned: 280,
    ),

    _Training(
      title: 'Üst Vücut',
      category: 'strength',
      timeAgo: '6 gün önce',
      duration: 50,
      caloriesBurned: 390,
    ),

    _Training(
      title: 'Yoga & Esneme',
      category: 'yoga',
      timeAgo: '7 gün önce',
      duration: 25,
      caloriesBurned: 120,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/profile_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          Container(color: Colors.black.withValues(alpha: 0.42)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Geri butonu + başlık
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Antrenmanlar',
                            style: GoogleFonts.nunito(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: _C.textLight,
                            ),
                          ),
                          Text(
                            'Bu haftaki tüm antrenmanlar',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: _C.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Özet kartları
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FrostCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/icons/ic_calories_fire.png',
                                width: 34,
                                height: 34,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Toplam Kalori',
                                    style: GoogleFonts.nunito(
                                      fontSize: 10,
                                      color: _C.muted,
                                    ),
                                  ),
                                  Text(
                                    '${_all.fold(0, (s, t) => s + t.caloriesBurned)} kcal',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: _C.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FrostCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/icons/ic_timer.png',
                                width: 34,
                                height: 34,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Toplam Süre',
                                    style: GoogleFonts.nunito(
                                      fontSize: 10,
                                      color: _C.muted,
                                    ),
                                  ),
                                  Text(
                                    '${_all.fold(0, (s, t) => s + t.duration)} dk',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: _C.willow,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: _FrostCard(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: EdgeInsets.zero,
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _all.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.12),
                        indent: 18,
                        endIndent: 18,
                      ),
                      itemBuilder: (_, i) =>
                          _TrainingTile(training: _all[i], showDetail: true),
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

// ─────────────────────────────────────────────
// BUZLU CAM KART (BackdropFilter)
// ─────────────────────────────────────────────
class _FrostCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  const _FrostCard({required this.child, this.padding, this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding ?? const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.2,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// KÜÇÜK BİLEŞENLER
// ─────────────────────────────────────────────

class _GlassChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _GlassChip({
    required this.icon,
    required this.label,
    required this.onTap,
    fl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: _C.accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _C.accent,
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

class _GlassMiniTag extends StatelessWidget {
  final String label;
  final Color? color;
  const _GlassMiniTag({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? _C.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: c,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String icon, label, value;
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon.startsWith('assets/')
            ? Image.asset(icon, width: 26, height: 26)
            : Text(icon, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.nunito(fontSize: 10, color: _C.muted),
              ),
              Text(
                value,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _C.textLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrainingTile extends StatelessWidget {
  final _Training training;
  final bool showDetail;
  const _TrainingTile({required this.training, this.showDetail = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
            ),
            child: Center(
              child: Image.asset(
                trainingIcon(training.category),
                width: 36,
                height: 36,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  training.title,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _C.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  training.timeAgo,
                  style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          if (showDetail)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${training.caloriesBurned} kcal',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _C.accent,
                  ),
                ),
                Text(
                  '${training.duration} dk',
                  style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                ),
              ],
            )
          else
            Text(
              '${training.caloriesBurned} kcal',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _C.accent,
              ),
            ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final String name;
  final double height;
  final double weight;
  final String email; // ← ekle

  const _EditProfileSheet({
    required this.name,
    required this.height,
    required this.weight,
    required this.email,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _birthCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  String _gender = 'male';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _heightCtrl = TextEditingController(text: widget.height.toInt().toString());
    _weightCtrl = TextEditingController(text: widget.weight.toString());
    _birthCtrl = TextEditingController(text: '1995');
    _emailCtrl = TextEditingController(text: widget.email); // ← ekle
    _phoneCtrl = TextEditingController(text: ''); // ← ekle
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _birthCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottom),
      duration: const Duration(milliseconds: 200),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  Text(
                    'Profili Düzenle',
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _C.textLight,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Ad Soyad
                  _SheetInput(label: 'Ad Soyad', controller: _nameCtrl),
                  const SizedBox(height: 14),
                  _SheetInput(
                    label: 'E-Posta',
                    controller: _emailCtrl,
                    type: TextInputType.emailAddress,
                  ), // ← ekle
                  const SizedBox(height: 14),
                  _SheetInput(
                    label: 'Telefon',
                    controller: _phoneCtrl,
                    type: TextInputType.phone,
                  ), // ← ekle
                  const SizedBox(height: 14),

                  // Boy & Kilo yan yana
                  Row(
                    children: [
                      Expanded(
                        child: _SheetInput(
                          label: 'Boy (cm)',
                          controller: _heightCtrl,
                          type: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SheetInput(
                          label: 'Kilo (kg)',
                          controller: _weightCtrl,
                          type: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Doğum Yılı
                  _SheetInput(
                    label: 'Doğum Yılı',
                    controller: _birthCtrl,
                    type: TextInputType.number,
                  ),
                  const SizedBox(height: 14),

                  // Cinsiyet
                  Text(
                    'CİNSİYET',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _C.muted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _GenderBtn(
                        label: 'Erkek',
                        value: 'male',
                        selected: _gender,
                        onTap: (v) => setState(() => _gender = v),
                      ),
                      const SizedBox(width: 10),
                      _GenderBtn(
                        label: 'Kadın',
                        value: 'female',
                        selected: _gender,
                        onTap: (v) => setState(() => _gender = v),
                      ),
                      const SizedBox(width: 10),
                      _GenderBtn(
                        label: 'Diğer',
                        value: 'other',
                        selected: _gender,
                        onTap: (v) => setState(() => _gender = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Kaydet butonu
                  GestureDetector(
                    onTap: () {
                      // TODO: API ile kaydet
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_C.accent, _C.accent2],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: _C.accent.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Kaydet',
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1C1209),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType type;
  const _SheetInput({
    required this.label,
    required this.controller,
    this.type = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.nunito(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _C.muted,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: type,
          style: GoogleFonts.nunito(fontSize: 14, color: _C.textLight),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _C.accent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _GenderBtn extends StatelessWidget {
  final String label, value, selected;
  final ValueChanged<String> onTap;
  const _GenderBtn({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = value == selected;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? _C.accent.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? _C.accent : Colors.white.withValues(alpha: 0.2),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isActive ? _C.accent : _C.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
