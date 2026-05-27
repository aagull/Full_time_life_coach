// ─────────────────────────────────────────────────────────────────────────────
// routine_screen.dart  —  lib/routine_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// KURULUM:
//   assets/images/profile_bg.png zaten pubspec.yaml'da tanımlıysa
//   ekstra bir şey yapmana gerek yok.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Renk paleti (profile_screen ile aynı) ─────────────────────────────────
class _C {
  static const accent = Color(0xFFF9D892);
  static const accent2 = Color(0xFFE3738C);
  static const willow = Color(0xFFBFCC6B);
  static const muted = Color(0xFF90908E);
  static const textLight = Color(0xFFF5EDD8);
  static const cardBg = Color(0x33FFFFFF);
  static const cardBorder = Color(0x55FFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
// MODEL: Günlük rutin verisi
// ─────────────────────────────────────────────────────────────────────────────
enum _DayStatus { done, missed, rest, pending }

class _DayRoutine {
  final String dayName; // 'Mon', 'Tue' ...
  final String dayFull; // 'Monday', 'Tuesday' ...
  final _DayStatus status;
  final bool workoutDone;
  final int meals;
  final double water; // litre
  final List<_HourSlot> schedule;
  final List<_Exercise> exercises;
  final List<_Meal> mealList;
  final String notes;

  const _DayRoutine({
    required this.dayName,
    required this.dayFull,
    required this.status,
    required this.workoutDone,
    required this.meals,
    required this.water,
    required this.schedule,
    required this.exercises,
    required this.mealList,
    required this.notes,
  });
}

class _HourSlot {
  final String hour; // '08:00'
  final String? title; // null → 'Plan yok'
  final String? subtitle;
  final String? emoji;
  final _SlotType type;
  const _HourSlot({
    required this.hour,
    this.title,
    this.subtitle,
    this.emoji,
    this.type = _SlotType.empty,
  });
}

enum _SlotType { empty, meal, workout }

class _Exercise {
  final String name;
  final String sets;
  final bool done;
  const _Exercise({required this.name, required this.sets, this.done = false});
}

class _Meal {
  final String time;
  final String name;
  final String desc;
  final String emoji;
  final int kcal;
  const _Meal({
    required this.time,
    required this.name,
    required this.desc,
    required this.emoji,
    required this.kcal,
  });
}

// ── Mock veri (API'den gelecek) ───────────────────────────────────────────
final List<_DayRoutine> _weekData = [
  _DayRoutine(
    dayName: 'Pzt',
    dayFull: 'Pazartesi',
    status: _DayStatus.done,
    workoutDone: true,
    meals: 3,
    water: 2.4,
    exercises: const [
      _Exercise(name: 'Şınav', sets: '3×15', done: true),
      _Exercise(name: 'Squat', sets: '3×20', done: true),
      _Exercise(name: 'Plank', sets: '3×60s', done: true),
    ],
    mealList: const [
      _Meal(
        time: '08:00',
        name: 'Kahvaltı',
        desc: 'Yoğurt parfait',
        emoji: 'assets/icons/ic_meal_breakfast.png',
        kcal: 320,
      ),
      _Meal(
        time: '12:30',
        name: 'Öğle',
        desc: 'Izgara tavuk + salata',
        emoji: 'assets/icons/ic_meal_protein.png',
        kcal: 480,
      ),
      _Meal(
        time: '19:00',
        name: 'Akşam',
        desc: 'Fırın somon + sebze',
        emoji: 'assets/icons/ic_meal_protein.png',
        kcal: 540,
      ),
    ],
    notes: 'Bugün harika bir gündü! Tüm egzersizleri tamamladın. ',
    schedule: const [
      _HourSlot(
        hour: '07:00',
        title: 'Sabah Egzersizi',
        subtitle: 'Şınav · Squat · Plank',
        emoji: 'assets/icons/ic_routine_workout.png',
        type: _SlotType.workout,
      ),
      _HourSlot(
        hour: '08:00',
        title: 'Kahvaltı',
        subtitle: 'Yoğurt parfait — 320 kcal',
        emoji: 'assets/icons/ic_meal_breakfast.png',
        type: _SlotType.meal,
      ),
      _HourSlot(hour: '09:00'),
      _HourSlot(hour: '10:00'),
      _HourSlot(
        hour: '12:30',
        title: 'Öğle Yemeği',
        subtitle: 'Izgara tavuk + salata — 480 kcal',
        emoji: 'assets/icons/ic_meal_salad.png',
        type: _SlotType.meal,
      ),
      _HourSlot(
        hour: '17:00',
        title: 'Yürüyüş',
        subtitle: '30 dk tempolu yürüyüş',
        emoji: 'assets/icons/ic_routine_walking.png',
        type: _SlotType.workout,
      ),
      _HourSlot(
        hour: '19:00',
        title: 'Akşam Yemeği',
        subtitle: 'Fırın somon + sebze — 540 kcal',
        emoji: 'assets/icons/ic_meal_protein.png',
        type: _SlotType.meal,
      ),
      _HourSlot(
        hour: '22:30',
        title: 'Uyku',
        subtitle: 'Hedef: 8 saat',
        emoji: 'assets/icons/ic_routine_sleep.png',
        type: _SlotType.workout,
      ),
    ],
  ),
  _DayRoutine(
    dayName: 'Sal',
    dayFull: 'Salı',
    status: _DayStatus.pending,
    workoutDone: false,
    meals: 3,
    water: 0.0,
    exercises: const [
      _Exercise(name: 'Dambıl Rowing', sets: '3×12'),
      _Exercise(name: 'Lunge', sets: '3×15'),
      _Exercise(name: 'Burpee', sets: '2×10'),
    ],
    mealList: const [
      _Meal(
        time: '08:00',
        name: 'Kahvaltı',
        desc: 'Yulaf ezmesi + meyve',
        emoji: 'assets/icons/ic_meal_bowl.png',
        kcal: 350,
      ),
      _Meal(
        time: '13:00',
        name: 'Öğle',
        desc: 'Mercimek çorbası + ekmek',
        emoji: 'assets/icons/ic_meal_hot.png',
        kcal: 420,
      ),
      _Meal(
        time: '19:30',
        name: 'Akşam',
        desc: 'Tavuk sote + bulgur',
        emoji: 'assets/icons/ic_meal_protein.png',
        kcal: 510,
      ),
    ],
    notes: 'Prolife AI planın hazır. Antrenmanını tamamlamayı unutma!',
    schedule: const [
      _HourSlot(
        hour: '07:30',
        title: 'Sabah Egzersizi',
        subtitle: 'Dambıl Rowing · Lunge · Burpee',
        emoji: 'assets/icons/ic_routine_workout.png',
        type: _SlotType.workout,
      ),
      _HourSlot(
        hour: '08:00',
        title: 'Kahvaltı',
        subtitle: 'Yulaf ezmesi — 350 kcal',
        emoji: 'assets/icons/ic_meal_bowl.png',
        type: _SlotType.meal,
      ),
      _HourSlot(hour: '10:00'),
      _HourSlot(
        hour: '13:00',
        title: 'Öğle Yemeği',
        subtitle: 'Mercimek çorbası — 420 kcal',
        emoji: 'assets/icons/ic_meal_hot.png',
        type: _SlotType.meal,
      ),
      _HourSlot(hour: '15:00'),
      _HourSlot(
        hour: '19:30',
        title: 'Akşam Yemeği',
        subtitle: 'Tavuk sote — 510 kcal',
        emoji: 'assets/icons/ic_meal_protein.png',
        type: _SlotType.meal,
      ),
      _HourSlot(
        hour: '22:00',
        title: 'Uyku',
        subtitle: 'Hedef: 8 saat',
        emoji: 'assets/icons/ic_routine_sleep.png',
        type: _SlotType.workout,
      ),
    ],
  ),
  _DayRoutine(
    dayName: 'Çar',
    dayFull: 'Çarşamba',
    status: _DayStatus.pending,
    workoutDone: false,
    meals: 0,
    water: 0.0,
    exercises: const [],
    mealList: const [],
    notes: 'Plan henüz oluşturulmadı.',
    schedule: const [],
  ),
  _DayRoutine(
    dayName: 'Per',
    dayFull: 'Perşembe',
    status: _DayStatus.pending,
    workoutDone: false,
    meals: 0,
    water: 0.0,
    exercises: const [],
    mealList: const [],
    notes: 'Plan henüz oluşturulmadı.',
    schedule: const [],
  ),
  _DayRoutine(
    dayName: 'Cum',
    dayFull: 'Cuma',
    status: _DayStatus.pending,
    workoutDone: false,
    meals: 0,
    water: 0.0,
    exercises: const [],
    mealList: const [],
    notes: 'Plan henüz oluşturulmadı.',
    schedule: const [],
  ),
  _DayRoutine(
    dayName: 'Cmt',
    dayFull: 'Cumartesi',
    status: _DayStatus.rest,
    workoutDone: false,
    meals: 0,
    water: 0.0,
    exercises: const [],
    mealList: const [],
    notes: 'Dinlenme günü. Hafif yürüyüş yapılabilir.',
    schedule: const [],
  ),
  _DayRoutine(
    dayName: 'Paz',
    dayFull: 'Pazar',
    status: _DayStatus.rest,
    workoutDone: false,
    meals: 0,
    water: 0.0,
    exercises: const [],
    mealList: const [],
    notes: 'Dinlenme günü. Bir sonraki haftaya hazırlan.',
    schedule: const [],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// ROUTINE SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key});
  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen>
    with TickerProviderStateMixin {
  int _selectedDay = 0; // seçili gün index
  int _detailTab = 0; // 0: Exercises, 1: Meals, 2: Notes
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late PageController _detailPageCtrl;
  final ScrollController _scrollCtrl = ScrollController();
  final GlobalKey _detailKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _detailPageCtrl = PageController();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _detailPageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  _DayRoutine get _day => _weekData[_selectedDay];

  void _selectDay(int i) {
    setState(() {
      _selectedDay = i;
      _detailTab = 0;
      _detailPageCtrl.jumpToPage(0);
    });
    // Detay bölümüne otomatik kaydır
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _detailKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Arka plan
          Image.asset(
            'assets/images/routine_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          // ── 2. Karartma
          Container(color: Colors.black.withValues(alpha: 0.42)),
          // ── 3. İçerik
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                controller: _scrollCtrl,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverToBoxAdapter(child: const SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildWeeklyTable()),
                  SliverToBoxAdapter(child: const SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildScheduleCard()),
                  SliverToBoxAdapter(child: const SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildDetailsSection()),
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
          Text(
            'Rutinim',
            style: GoogleFonts.nunito(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: _C.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Günlük ilerleni takip et',
            style: GoogleFonts.nunito(fontSize: 13, color: _C.muted),
          ),
          const SizedBox(height: 14),
          // Vita AI banner with Test Button
          _FrostCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [_C.accent, _C.accent2]),
                  ),
                  child: const Center(
                    child: Text(
                      '✦',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prolife AI Haftalık Planın',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _C.textLight,
                        ),
                      ),
                      Text(
                        'Hedeflerine göre kişiselleştirildi',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          color: _C.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: generateWeeklyRoutine,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _C.willow.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _C.willow.withValues(alpha: 0.40),
                      ),
                    ),
                    child: Text(
                      'Test Çalıştır',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _C.willow,
                      ),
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

  // ─────────────────────────────────────────────
  // HAFTALIK TABLO
  // ─────────────────────────────────────────────
  Widget _buildWeeklyTable() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Tablo başlıkları
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      'Haftalık\nÖzet',
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.muted,
                        height: 1.3,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Durum',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.muted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Antrenman',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.muted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Öğünler',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.muted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Su',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),

            // Tablo satırları
            ...List.generate(_weekData.length, (i) {
              final d = _weekData[i];
              final isSelected = _selectedDay == i;
              return _TableRow(
                day: d,
                isSelected: isSelected,
                onTap: () => _selectDay(i),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // GÜNLÜK SAAT DETAYI
  // ─────────────────────────────────────────────
  Widget _buildScheduleCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_day.dayFull} Programı',
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                    Text(
                      'Saatlik plan',
                      style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                    ),
                  ],
                ),
                // Vita etiketi
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_C.accent, _C.accent2],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'AI Planı',
                    style: GoogleFonts.nunito(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1C1209),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
            const SizedBox(height: 8),

            // Rest günü mesajı
            if (_day.status == _DayStatus.rest)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/icons/ic_routine_rest.png',
                        width: 44,
                        height: 44,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Dinlenme Günü',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _C.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _day.notes,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: _C.muted,
                          textStyle: const TextStyle(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              // Saat satırları
              ...(_day.schedule.isEmpty
                  ? [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'Henüz plan yok',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: _C.muted,
                            ),
                          ),
                        ),
                      ),
                    ]
                  : _day.schedule.map((slot) => _HourRow(slot: slot)).toList()),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // DETAY BÖLÜMÜ (kaydırmalı sekmeler)
  // ─────────────────────────────────────────────
  Widget _buildDetailsSection() {
    return Padding(
      key: _detailKey,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Başlık + sekme butonları
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_day.dayFull} Detayları',
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _C.textLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tab butonları
                  Row(
                    children: [
                      _TabBtn(
                        label: 'Egzersizler',
                        index: 0,
                        current: _detailTab,
                        onTap: _switchTab,
                      ),
                      const SizedBox(width: 8),
                      _TabBtn(
                        label: 'Öğünler',
                        index: 1,
                        current: _detailTab,
                        onTap: _switchTab,
                      ),
                      const SizedBox(width: 8),
                      _TabBtn(
                        label: 'Notlar',
                        index: 2,
                        current: _detailTab,
                        onTap: _switchTab,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),

            // PageView (kaydırarak geçiş)
            SizedBox(
              height: 260,
              child: PageView(
                controller: _detailPageCtrl,
                onPageChanged: (i) => setState(() => _detailTab = i),
                children: [
                  _ExercisesTab(exercises: _day.exercises),
                  _MealsTab(meals: _day.mealList),
                  _NotesTab(notes: _day.notes, dayFull: _day.dayFull),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _switchTab(int i) {
    setState(() => _detailTab = i);
    _detailPageCtrl.animateToPage(
      i,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Supabase AI - Haftalık Rutin Üretme Fonksiyonu
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> generateWeeklyRoutine() async {
    try {
      print("🧠 ProLife AI çalışıyor, veriler analiz ediliyor...");

      // Supabase Edge Function'a istek atıyoruz
      final response = await Supabase.instance.client.functions.invoke(
        'weekly-routine-generator',
        body: {'targetWeek': 'bu_hafta'}, // İsteğe bağlı parametre gönderebiliriz
      );

      // Başarılı olursa Gemini'nin hazırladığı planı konsola yazdırıyoruz
      print("✅ AI Yanıtı Başarıyla Alındı!");
      print("--------------------------------------------------");
      print(response.data['plan']);
      print("--------------------------------------------------");

    } on FunctionException catch (e) {
      print("❌ Supabase Fonksiyon Hatası: $e");
    } catch (e) {
      print("❌ Beklenmeyen Hata: $e");
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TABLO SATIRI
// ─────────────────────────────────────────────────────────────────────────────
class _TableRow extends StatelessWidget {
  final _DayRoutine day;
  final bool isSelected;
  final VoidCallback onTap;
  const _TableRow({
    required this.day,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? _C.accent.withValues(alpha: 0.12)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected ? _C.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            // Gün adı
            SizedBox(
              width: 48,
              child: Text(
                day.dayName,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? _C.accent : _C.textLight,
                ),
              ),
            ),

            // Status
            Expanded(
              child: Center(child: _StatusIcon(status: day.status)),
            ),

            // Workout
            Expanded(
              child: Center(
                child: day.status == _DayStatus.rest
                    ? Text(
                        '—',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: _C.muted,
                        ),
                      )
                    : Icon(
                        day.workoutDone
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 16,
                        color: day.workoutDone ? _C.willow : _C.accent2,
                      ),
              ),
            ),

            // Meals
            Expanded(
              child: Center(
                child: day.meals > 0
                    ? Text(
                        '${day.meals}',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _C.textLight,
                        ),
                      )
                    : Text(
                        '—',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: _C.muted,
                        ),
                      ),
              ),
            ),

            // Water
            Expanded(
              child: Center(
                child: day.water > 0
                    ? Text(
                        '${day.water.toStringAsFixed(1)}L',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF56BFDF),
                        ),
                      )
                    : Text(
                        '—',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: _C.muted,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATUS İKONU
// ─────────────────────────────────────────────────────────────────────────────
class _StatusIcon extends StatelessWidget {
  final _DayStatus status;
  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case _DayStatus.done:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _C.willow.withValues(alpha: 0.15),
            border: Border.all(color: _C.willow, width: 1.5),
          ),
          child: const Icon(Icons.check_rounded, size: 14, color: _C.willow),
        );
      case _DayStatus.missed:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _C.accent2.withValues(alpha: 0.15),
            border: Border.all(color: _C.accent2, width: 1.5),
          ),
          child: const Icon(Icons.close_rounded, size: 14, color: _C.accent2),
        );
      case _DayStatus.rest:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _C.muted.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _C.muted.withValues(alpha: 0.40)),
          ),
          child: Text(
            'Dinlenme',
            style: GoogleFonts.nunito(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: _C.muted,
            ),
          ),
        );
      case _DayStatus.pending:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _C.accent.withValues(alpha: 0.15),
            border: Border.all(
              color: _C.accent.withValues(alpha: 0.50),
              width: 1.5,
            ),
          ),
          child: const Icon(Icons.schedule_rounded, size: 13, color: _C.accent),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SAAT SATIRI
// ─────────────────────────────────────────────────────────────────────────────
class _HourRow extends StatelessWidget {
  final _HourSlot slot;
  const _HourRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    final isEmpty = slot.type == _SlotType.empty;
    final isMeal = slot.type == _SlotType.meal;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Saat
          SizedBox(
            width: 44,
            child: Text(
              slot.hour,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isEmpty ? _C.muted : _C.textLight,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // İçerik
          Expanded(
            child: isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Plan yok',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        color: _C.muted.withValues(alpha: 0.50),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isMeal
                          ? _C.accent.withValues(alpha: 0.12)
                          : _C.willow.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isMeal
                            ? _C.accent.withValues(alpha: 0.30)
                            : _C.willow.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (slot.emoji != null) ...[
                          slot.emoji!.startsWith('assets/')
                              ? Image.asset(slot.emoji!, width: 36, height: 36)
                              : Text(
                                  slot.emoji!,
                                  style: const TextStyle(fontSize: 18),
                                ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                slot.title ?? '',
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isMeal ? _C.accent : _C.willow,
                                ),
                              ),
                              if (slot.subtitle != null)
                                Text(
                                  slot.subtitle!,
                                  style: GoogleFonts.nunito(
                                    fontSize: 11,
                                    color: _C.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB BUTONU
// ─────────────────────────────────────────────────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final int index;
  final int current;
  final ValueChanged<int> onTap;
  const _TabBtn({
    required this.label,
    required this.index,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? _C.accent.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _C.accent : Colors.white.withValues(alpha: 0.20),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
            color: isActive ? _C.accent : _C.muted,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EGZERSİZ SEKMESİ
// ─────────────────────────────────────────────────────────────────────────────
class _ExercisesTab extends StatelessWidget {
  final List<_Exercise> exercises;
  const _ExercisesTab({required this.exercises});

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/ic_routine_rest.png',
              width: 40,
              height: 40,
            ),
            const SizedBox(height: 10),
            Text(
              'Bugün için egzersiz yok',
              style: GoogleFonts.nunito(fontSize: 13, color: _C.muted),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: exercises.length,
      itemBuilder: (_, i) {
        final ex = exercises[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ex.done
                      ? _C.willow.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.08),
                  border: Border.all(
                    color: ex.done
                        ? _C.willow
                        : Colors.white.withValues(alpha: 0.20),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  ex.done ? Icons.check_rounded : Icons.circle_outlined,
                  size: 14,
                  color: ex.done ? _C.willow : _C.muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ex.name,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ex.done
                        ? _C.textLight
                        : _C.textLight.withValues(alpha: 0.75),
                    decoration: ex.done ? TextDecoration.lineThrough : null,
                    decorationColor: _C.muted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ex.sets,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _C.accent,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MEALS SEKMESİ
// ─────────────────────────────────────────────────────────────────────────────
class _MealsTab extends StatelessWidget {
  final List<_Meal> meals;
  const _MealsTab({required this.meals});

  @override
  Widget build(BuildContext context) {
    if (meals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/ic_routine_no_meal.png',
              width: 60,
              height: 60,
            ),
            const SizedBox(height: 10),
            Text(
              'Bugün için öğün yok',
              style: GoogleFonts.nunito(fontSize: 13, color: _C.muted),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: meals.length,
      itemBuilder: (_, i) {
        final m = meals[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _C.accent.withValues(alpha: 0.12),
                  border: Border.all(color: _C.accent.withValues(alpha: 0.25)),
                ),
                child: Center(
                  child: Image.asset(m.emoji, width: 38, height: 38),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          m.name,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _C.textLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          m.time,
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            color: _C.muted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      m.desc,
                      style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                    ),
                  ],
                ),
              ),
              Text(
                '${m.kcal} kcal',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _C.accent2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTES SEKMESİ
// ─────────────────────────────────────────────────────────────────────────────
class _NotesTab extends StatelessWidget {
  final String notes;
  final String dayFull;
  const _NotesTab({required this.notes, required this.dayFull});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [_C.accent, _C.accent2]),
                ),
                child: const Center(
                  child: Text(
                    '✦',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Prolife AI Notu',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _C.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Text(
              notes,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: _C.textLight.withValues(alpha: 0.85),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${dayFull.toUpperCase()} ÖZET',
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _C.muted,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BUZLU CAM KART
// ─────────────────────────────────────────────────────────────────────────────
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
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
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
