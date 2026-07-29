// ─────────────────────────────────────────────────────────────────────────────
// routine_screen.dart  —  lib/routine_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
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
// MODEL
// ─────────────────────────────────────────────────────────────────────────────
enum _DayStatus { done, missed, rest, pending }

class _DayRoutine {
  final String dayName;
  final String dayFull;
  final _DayStatus status;
  final bool workoutDone;
  final int meals;
  final double water;
  final List<_HourSlot> schedule;
  final List<_Exercise> exercises;
  final List<_Meal> mealList;
  final String notes;

  _DayRoutine({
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

  _DayRoutine copyWithSlotAdded(_HourSlot newSlot) {
    final newSchedule = List<_HourSlot>.from(schedule)..add(newSlot);
    newSchedule.sort((a, b) => a.hour.compareTo(b.hour));
    return _DayRoutine(
      dayName: dayName,
      dayFull: dayFull,
      status: status,
      workoutDone: workoutDone,
      meals: meals,
      water: water,
      schedule: newSchedule,
      exercises: exercises,
      mealList: mealList,
      notes: notes,
    );
  }
}

class _HourSlot {
  final String hour;
  final String? title;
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

enum _SlotType { empty, meal, workout, event }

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

// ── Boş haftalık şablon ───────────────────────────────────────────────────
List<_DayRoutine> _buildEmptyWeek() {
  final days = [
    ('Pzt', 'Pazartesi'),
    ('Sal', 'Salı'),
    ('Çar', 'Çarşamba'),
    ('Per', 'Perşembe'),
    ('Cum', 'Cuma'),
    ('Cmt', 'Cumartesi'),
    ('Paz', 'Pazar'),
  ];
  return days
      .map((d) => _DayRoutine(
            dayName: d.$1,
            dayFull: d.$2,
            status: _DayStatus.pending,
            workoutDone: false,
            meals: 0,
            water: 0.0,
            schedule: [],
            exercises: [],
            mealList: [],
            notes: 'Henüz plan yok. "Güncelle" butonuna bas!',
          ))
      .toList();
}

// ─────────────────────────────────────────────────────────────────────────────
// ROUTINE SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class RoutineScreen extends StatefulWidget {
  final VoidCallback? onNavigateToPlanRoom;
  const RoutineScreen({super.key, this.onNavigateToPlanRoom});
  @override
  State<RoutineScreen> createState() => RoutineScreenState();
}

class RoutineScreenState extends State<RoutineScreen>
    with SingleTickerProviderStateMixin {
  List<_DayRoutine> _currentWeekData = _buildEmptyWeek();
  bool _isLoading = false;
  bool _isListening = false;
  int _selectedDay = 0;
  int _detailTab = 0;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late PageController _detailPageCtrl;
  final ScrollController _scrollCtrl = ScrollController();
  final GlobalKey _detailKey = GlobalKey();
  final stt.SpeechToText _speech = stt.SpeechToText();

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _detailPageCtrl = PageController();

    // Bugün seçili gelsin
    final todayIndex = DateTime.now().weekday - 1; // Mon=0
    _selectedDay = todayIndex.clamp(0, 6);

    // Kaydedilmiş planı yükle
    _loadSavedPlan();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _detailPageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  _DayRoutine get _day => _currentWeekData[_selectedDay];

  // ─── Supabase'den kayıtlı planı yükle ───────────────────────────────────
  Future<void> _loadSavedPlan() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final dayOfWeek = now.weekday; // Mon=1
    final weekStart = now.subtract(Duration(days: dayOfWeek - 1));
    final weekStartStr = weekStart.toIso8601String().split('T')[0];

    try {
      final res = await Supabase.instance.client
          .from('routine_plans')
          .select('plan_json')
          .eq('user_id', user.id)
          .eq('week_start', weekStartStr)
          .maybeSingle();

      if (res != null && res['plan_json'] != null) {
        final planJson = res['plan_json'];
        final parsed = _parseWeekPlan(planJson is String ? jsonDecode(planJson) : planJson);
        if (mounted && parsed.isNotEmpty) {
          setState(() => _currentWeekData = parsed);
        }
      }

      // Gerçek öğün ve su verilerini çek (haftalık tablo için)
      await _overlayRealWeekData();
    } catch (e) {
      debugPrint('Plan yükleme hatası: $e');
    }
  }

  // ─── Gerçek haftalık verilerle (su, öğün) tabloyu güncelle ──────────────
  Future<void> _overlayRealWeekData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartStr = weekStart.toIso8601String().split('T')[0];

    try {
      final mealsRes = await Supabase.instance.client
          .from('meals')
          .select('date, meal_name, meal_type, total_calories, created_at')
          .eq('user_id', user.id)
          .gte('date', weekStartStr);

      final waterRes = await Supabase.instance.client
          .from('water_tracking')
          .select('date, water_ml')
          .eq('user_id', user.id)
          .gte('date', weekStartStr);

      final newWeekData = List<_DayRoutine>.from(_currentWeekData);

      for (int i = 0; i < 7; i++) {
        final dayDate = weekStart.add(Duration(days: i));
        final dayStr = dayDate.toIso8601String().split('T')[0];

        final dayMeals = (mealsRes as List)
            .where((m) => m['date'] == dayStr)
            .toList();
        final dayWater = (waterRes as List)
            .where((w) => w['date'] == dayStr)
            .toList();

        double waterLiters = 0;
        if (dayWater.isNotEmpty) {
          waterLiters = (dayWater.first['water_ml'] as int) / 1000.0;
        }

        // Gerçek öğün listesi oluştur
        final realMeals = dayMeals.map((m) {
          final mealTypeMap = {
            'breakfast': ('Kahvaltı', 'assets/icons/ic_meal_breakfast.png'),
            'lunch': ('Öğle', 'assets/icons/ic_meal_protein.png'),
            'dinner': ('Akşam', 'assets/icons/ic_meal_protein.png'),
            'snack': ('Ara Öğün', 'assets/icons/ic_meal_bowl.png'),
          };
          final typeInfo = mealTypeMap[m['meal_type']] ??
              ('Öğün', 'assets/icons/ic_meal_breakfast.png');
          final time = m['created_at'] != null
              ? (m['created_at'] as String).substring(11, 16)
              : '00:00';
          return _Meal(
            time: time,
            name: typeInfo.$1,
            desc: m['meal_name'] ?? '',
            emoji: typeInfo.$2,
            kcal: (m['total_calories'] as num?)?.toInt() ?? 0,
          );
        }).toList();

        // Statüyü güncelle
        _DayStatus newStatus;
        final isPast = dayDate.isBefore(DateTime(now.year, now.month, now.day));
        final isToday = dayStr == now.toIso8601String().split('T')[0];
        if (isPast || isToday) {
          newStatus = dayMeals.isNotEmpty || waterLiters > 0
              ? _DayStatus.done
              : _DayStatus.pending;
        } else {
          newStatus = newWeekData[i].status == _DayStatus.rest
              ? _DayStatus.rest
              : _DayStatus.pending;
        }

        newWeekData[i] = _DayRoutine(
          dayName: newWeekData[i].dayName,
          dayFull: newWeekData[i].dayFull,
          status: newStatus,
          workoutDone: newWeekData[i].workoutDone,
          meals: realMeals.isNotEmpty ? realMeals.length : newWeekData[i].meals,
          water: waterLiters > 0 ? waterLiters : newWeekData[i].water,
          schedule: newWeekData[i].schedule,
          exercises: newWeekData[i].exercises,
          mealList: realMeals.isNotEmpty ? realMeals : newWeekData[i].mealList,
          notes: newWeekData[i].notes,
        );
      }

      if (mounted) setState(() => _currentWeekData = newWeekData);
    } catch (e) {
      debugPrint('Gerçek veri yükleme hatası: $e');
    }
  }

  // ─── JSON parse ──────────────────────────────────────────────────────────
  List<_DayRoutine> _parseWeekPlan(List<dynamic> parsedList) {
    return parsedList.map((dayMap) {
      return _DayRoutine(
        dayName: dayMap['dayName'] ?? '',
        dayFull: dayMap['dayFull'] ?? '',
        status: dayMap['status'] == 'rest'
            ? _DayStatus.rest
            : dayMap['status'] == 'done'
                ? _DayStatus.done
                : _DayStatus.pending,
        workoutDone: dayMap['workoutDone'] == true,
        meals: dayMap['meals'] ?? 0,
        water: (dayMap['water'] ?? 0).toDouble(),
        exercises: (dayMap['exercises'] as List<dynamic>? ?? []).map((e) =>
            _Exercise(
              name: e['name'] ?? '',
              sets: e['sets'] ?? '',
              done: e['done'] == true,
            )).toList(),
        mealList: (dayMap['mealList'] as List<dynamic>? ?? []).map((m) =>
            _Meal(
              time: m['time'] ?? '',
              name: m['name'] ?? '',
              desc: m['desc'] ?? '',
              emoji: m['emoji'] ?? 'assets/icons/ic_meal_breakfast.png',
              kcal: m['kcal'] ?? 0,
            )).toList(),
        notes: dayMap['notes'] ?? '',
        schedule: (dayMap['schedule'] as List<dynamic>? ?? []).map((s) {
          _SlotType t = _SlotType.empty;
          if (s['type'] == 'workout') t = _SlotType.workout;
          if (s['type'] == 'meal') t = _SlotType.meal;
          if (s['type'] == 'event') t = _SlotType.event;
          return _HourSlot(
            hour: s['hour'] ?? '',
            title: s['title'],
            subtitle: s['subtitle'],
            emoji: s['emoji'],
            type: t,
          );
        }).toList(),
      );
    }).toList();
  }

  void _selectDay(int i) {
    setState(() {
      _selectedDay = i;
      _detailTab = 0;
      _detailPageCtrl.jumpToPage(0);
    });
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
          Image.asset(
            'assets/images/routine_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          Container(color: Colors.black.withValues(alpha: 0.42)),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                controller: _scrollCtrl,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildMainTitle()),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildWeeklyTable()),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildAiHeader()),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(child: _buildScheduleCard()),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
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
  // ANA BAŞLIK
  // ─────────────────────────────────────────────
  Widget _buildMainTitle() {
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
            'AI destekli haftalık planın',
            style: GoogleFonts.nunito(fontSize: 13, color: _C.muted),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // AI HAFTALIK PLAN KARTI
  // ─────────────────────────────────────────────
  Widget _buildAiHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Satır 1: İkon + Başlık
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [_C.accent, _C.accent2]),
                      ),
                      child: const Center(
                        child: Text('\u2726', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ProLife AI Haftalık Planın',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _C.textLight,
                            ),
                          ),
                          Text(
                            _isListening ? '🎤 Dinleniyor...' : 'Hedeflerine göre kişisel',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: _isListening ? _C.accent : _C.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Satır 2: Butonlar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Mikrofon
                    GestureDetector(
                      onTap: _voiceAddEvent,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isListening ? _C.accent2.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.10),
                          border: Border.all(color: _isListening ? _C.accent2 : Colors.white.withValues(alpha: 0.25)),
                        ),
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none_rounded,
                          size: 16,
                          color: _isListening ? _C.accent2 : _C.muted,
                        ),
                      ),
                    ),
                    // Plan Oluştur
                    GestureDetector(
                      onTap: () {
                        if (widget.onNavigateToPlanRoom != null) {
                          widget.onNavigateToPlanRoom!();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_C.accent.withValues(alpha: 0.25), _C.accent2.withValues(alpha: 0.20)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _C.accent.withValues(alpha: 0.50)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome_rounded, size: 13, color: _C.accent),
                            const SizedBox(width: 5),
                            Text(
                              'Plan Oluştur',
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _C.accent,
                              ),
                            ),
                          ],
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Haftalık Özet',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                  ),
                  // Özeti Güncelle Butonu
                  GestureDetector(
                    onTap: _isLoading ? null : () async {
                      setState(() => _isLoading = true);
                      await _overlayRealWeekData();
                      setState(() => _isLoading = false);
                      _showToast('✓ Haftalık özet güncellendi');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _isLoading
                              ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.refresh_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text('Güncelle', style: GoogleFonts.nunito(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                  ),
                  Expanded(
                    child: Text('Durum',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _C.muted)),
                  ),
                  Expanded(
                    child: Text('Antrenman',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _C.muted)),
                  ),
                  Expanded(
                    child: Text('Öğünler',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _C.muted)),
                  ),
                  Expanded(
                    child: Text('Su',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _C.muted)),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
            ...List.generate(_currentWeekData.length, (i) {
              final d = _currentWeekData[i];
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
  // GÜNLÜK PROGRAM — 00:00 - 23:00 tam liste
  // ─────────────────────────────────────────────
  Widget _buildScheduleCard() {
    // Saatlik slotları event varsa doldur, yoksa empty bırak
    final Map<String, _HourSlot> slotMap = {};
    for (final slot in _day.schedule) {
      // Saat anahtarını HH:MM şeklinde normalize et
      final key = slot.hour.length >= 5 ? slot.hour.substring(0, 5) : slot.hour;
      slotMap[key] = slot;
    }

    final List<_HourSlot> fullDaySlots = List.generate(24, (h) {
      final hourStr = '${h.toString().padLeft(2, '0')}:00';
      return slotMap[hourStr] ?? _HourSlot(hour: hourStr);
    });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      '00:00 – 23:00',
                      style: GoogleFonts.nunito(fontSize: 11, color: _C.muted),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [_C.accent, _C.accent2]),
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
            const SizedBox(height: 4),

            if (_day.status == _DayStatus.rest)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Image.asset('assets/icons/ic_routine_rest.png',
                          width: 44, height: 44),
                      const SizedBox(height: 10),
                      Text('Dinlenme Günü',
                          style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _C.textLight)),
                      const SizedBox(height: 4),
                      Text(_day.notes,
                          style: GoogleFonts.nunito(
                              fontSize: 12, color: _C.muted)),
                    ],
                  ),
                ),
              )
            else
              // Saatlik kaydırılabilir liste
              SizedBox(
                height: 360,
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: fullDaySlots.length,
                  itemBuilder: (_, idx) => _HourRow(slot: fullDaySlots[idx]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // DETAY SEKMELERİ
  // ─────────────────────────────────────────────
  Widget _buildDetailsSection() {
    return Padding(
      key: _detailKey,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _TabBtn(
                            label: 'Egzersiz',
                            index: 0,
                            current: _detailTab,
                            onTap: _switchTab),
                        const SizedBox(width: 8),
                        _TabBtn(
                            label: 'Öğün',
                            index: 1,
                            current: _detailTab,
                            onTap: _switchTab),
                        const SizedBox(width: 8),
                        _TabBtn(
                            label: 'Kritik',
                            index: 2,
                            current: _detailTab,
                            onTap: _switchTab),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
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

  // ─── Custom toast / popup ─────────────────────────────────────────────────
  void _showToast(String message) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 32,
        left: 24,
        right: 24,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1A10).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _C.accent.withValues(alpha: 0.45), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: _C.accent.withValues(alpha: 0.15),
                  blurRadius: 24,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline_rounded, color: _C.accent, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _C.textLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 2500), entry.remove);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PLAN — AI Haftalık Plan Üret
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> generateWeeklyRoutine() async {
    setState(() => _isLoading = true);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'weekly-routine-generator',
        body: {'targetWeek': 'bu_hafta'},
      );

      final responseData = response.data['plan'];
      String cleanJson = responseData.toString().trim();

      final RegExp jsonRegex = RegExp(r'\[.*\]', dotAll: true);
      final match = jsonRegex.firstMatch(cleanJson);
      if (match != null) {
        cleanJson = match.group(0)!;
      } else {
        throw FormatException('JSON dizisi bulunamadı: $cleanJson');
      }

      final List<dynamic> parsedList = jsonDecode(cleanJson);
      final List<_DayRoutine> aiPlan = _parseWeekPlan(parsedList);

      if (aiPlan.isNotEmpty && mounted) {
        // Sadece schedule/exercises/notes güncellenir — performance verileri korunur
        final List<_DayRoutine> newWeekData = List.from(_currentWeekData);
        for (int i = 0; i < newWeekData.length && i < aiPlan.length; i++) {
          newWeekData[i] = _DayRoutine(
            dayName: newWeekData[i].dayName,
            dayFull: newWeekData[i].dayFull,
            status: newWeekData[i].status,         // gerçek veri korunuyor
            workoutDone: newWeekData[i].workoutDone, // gerçek veri korunuyor
            meals: newWeekData[i].meals,             // gerçek veri korunuyor
            water: newWeekData[i].water,             // gerçek veri korunuyor
            mealList: newWeekData[i].mealList,       // gerçek veri korunuyor
            schedule: aiPlan[i].schedule,            // AI planından geliyor
            exercises: aiPlan[i].exercises,          // AI planından geliyor
            notes: aiPlan[i].notes,                  // AI planından geliyor
          );
        }
        setState(() => _currentWeekData = newWeekData);
        _showToast('✦ Haftalık programın hazırlandı!');
      }
    } on FunctionException catch (e) {
      debugPrint('Supabase Fonksiyon Hatası: $e');
      if (mounted) _showToast('Hata: ${e.details}');
    } catch (e) {
      debugPrint('Beklenmeyen Hata: $e');
      if (mounted) _showToast('Bağlantı hatası, tekrar dene');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Dışarıdan veriyi yenilemek için
  Future<void> reloadData() async {
    setState(() => _isLoading = true);
    await _loadSavedPlan();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SESLİ EVENT EKLE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _voiceAddEvent() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mikrofon kullanılamıyor')),
        );
      }
      return;
    }

    setState(() => _isListening = true);

    _speech.listen(
      onResult: (result) async {
        if (result.finalResult) {
          setState(() => _isListening = false);
          final voiceText = result.recognizedWords;
          if (voiceText.isEmpty) return;
          await _processVoiceCommand(voiceText);
        }
      },
      // Sistem varsayılan dilini kullan, locale zorlama
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> _processVoiceCommand(String voiceText) async {
    try {
      // Mini yükleme göster
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$voiceText" işleniyor...'),
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF2A2018),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      }

      final response = await Supabase.instance.client.functions.invoke(
        'routine-voice-event',
        body: {'voiceText': voiceText},
      );

      final data = response.data;
      if (data == null || data['error'] != null) {
        throw Exception(data?['error'] ?? 'AI anlamadı');
      }

      final dayShort = data['day'] as String?;
      final hour = data['hour'] as String?;
      final title = data['title'] as String?;
      final subtitle = data['subtitle'] as String?;

      if (dayShort == null || hour == null || title == null) {
        throw Exception('Gün veya saat anlaşılamadı');
      }

      // Onay diyaloğu göster
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1710),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Event Ekle',
              style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800, color: _C.textLight)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Şunu ekleyeyim mi?',
                  style: GoogleFonts.nunito(color: _C.muted, fontSize: 13)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _C.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _C.accent.withValues(alpha: 0.30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📅 $dayShort · $hour',
                        style: GoogleFonts.nunito(
                            color: _C.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(title,
                        style: GoogleFonts.nunito(
                            color: _C.textLight,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    if (subtitle != null)
                      Text(subtitle,
                          style: GoogleFonts.nunito(
                              color: _C.muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('İptal',
                  style: GoogleFonts.nunito(color: _C.muted)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Ekle',
                  style: GoogleFonts.nunito(
                      color: _C.accent, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      // Hangi gün index?
      final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
      final dayIndex = dayNames.indexOf(dayShort);
      if (dayIndex < 0) throw Exception('Gün tanınamadı: $dayShort');

      final newSlot = _HourSlot(
        hour: hour,
        title: title,
        subtitle: subtitle,
        type: _SlotType.event,
      );

      setState(() {
        _currentWeekData[dayIndex] =
            _currentWeekData[dayIndex].copyWithSlotAdded(newSlot);
        _selectedDay = dayIndex;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ "$title" $dayShort $hour\'e eklendi!',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
            ),
            backgroundColor: const Color(0xFF2A2018),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Ses komutu hatası: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Anlaşılamadı, tekrar dene: $e')),
        );
      }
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
            SizedBox(
              width: 48,
              child: Text(
                day.dayName,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight:
                      isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? _C.accent : _C.textLight,
                ),
              ),
            ),
            Expanded(
                child: Center(child: _StatusIcon(status: day.status))),
            Expanded(
              child: Center(
                child: day.status == _DayStatus.rest
                    ? Text('—',
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: _C.muted))
                    : Icon(
                        day.workoutDone
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 16,
                        color: day.workoutDone ? _C.willow : _C.accent2,
                      ),
              ),
            ),
            Expanded(
              child: Center(
                child: day.meals > 0
                    ? Text(
                        '${day.meals}',
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _C.textLight),
                      )
                    : Text('—',
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: _C.muted)),
              ),
            ),
            Expanded(
              child: Center(
                child: day.water > 0
                    ? Text(
                        '${day.water.toStringAsFixed(1)}L',
                        style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF56BFDF)),
                      )
                    : Text('—',
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: _C.muted)),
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
          child:
              const Icon(Icons.close_rounded, size: 14, color: _C.accent2),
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
                fontSize: 9, fontWeight: FontWeight.w700, color: _C.muted),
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
                color: _C.accent.withValues(alpha: 0.50), width: 1.5),
          ),
          child: const Icon(Icons.schedule_rounded,
              size: 13, color: _C.accent),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SAAT SATIRI — event varsa kart, yoksa sadece saat + ince çizgi
// ─────────────────────────────────────────────────────────────────────────────
class _HourRow extends StatelessWidget {
  final _HourSlot slot;
  const _HourRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    final isEmpty = slot.type == _SlotType.empty;
    final isMeal = slot.type == _SlotType.meal;
    final isEvent = slot.type == _SlotType.event;

    Color accentColor = isMeal
        ? _C.accent
        : isEvent
            ? _C.accent2
            : _C.willow;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isEmpty ? 2 : 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Text(
              slot.hour,
              style: GoogleFonts.nunito(
                fontSize: isEmpty ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: isEmpty
                    ? _C.muted.withValues(alpha: 0.45)
                    : _C.textLight,
              ),
            ),
          ),
          if (isEmpty) ...[
            Expanded(
              child: Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ] else ...[
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: accentColor.withValues(alpha: 0.30)),
                ),
                child: Row(
                  children: [
                    if (slot.emoji != null && slot.emoji!.isNotEmpty) ...[
                      slot.emoji!.startsWith('assets/')
                          ? Image.asset(slot.emoji!,
                              width: 32, height: 32)
                          : Text(slot.emoji!,
                              style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                    ] else ...[
                      Icon(
                        isEvent
                            ? Icons.event_rounded
                            : Icons.fitness_center_rounded,
                        size: 20,
                        color: accentColor,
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
                              color: accentColor,
                            ),
                          ),
                          if (slot.subtitle != null)
                            Text(
                              slot.subtitle!,
                              style: GoogleFonts.nunito(
                                  fontSize: 11, color: _C.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
  const _TabBtn(
      {required this.label,
      required this.index,
      required this.current,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? _C.accent.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? _C.accent
                : Colors.white.withValues(alpha: 0.20),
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
            Image.asset('assets/icons/ic_routine_rest.png',
                width: 40, height: 40),
            const SizedBox(height: 10),
            Text('Bugün için egzersiz yok',
                style:
                    GoogleFonts.nunito(fontSize: 13, color: _C.muted)),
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
                  ex.done
                      ? Icons.check_rounded
                      : Icons.circle_outlined,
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
                    decoration:
                        ex.done ? TextDecoration.lineThrough : null,
                    decorationColor: _C.muted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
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
// ÖĞÜNLER SEKMESİ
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
            Image.asset('assets/icons/ic_routine_no_meal.png',
                width: 60, height: 60),
            const SizedBox(height: 10),
            Text('Bugün için öğün yok',
                style:
                    GoogleFonts.nunito(fontSize: 13, color: _C.muted)),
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
                  border: Border.all(
                      color: _C.accent.withValues(alpha: 0.25)),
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
                        Text(m.time,
                            style: GoogleFonts.nunito(
                                fontSize: 10, color: _C.muted)),
                      ],
                    ),
                    Text(m.desc,
                        style: GoogleFonts.nunito(
                            fontSize: 11, color: _C.muted)),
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
// AI KRİTİK SEKMESİ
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
                  gradient: LinearGradient(
                      colors: [_C.accent, _C.accent2]),
                ),
                child: const Center(
                  child: Text('✦',
                      style: TextStyle(fontSize: 14, color: Colors.white)),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Prolife AI Kritiği',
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
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Text(
              notes.isEmpty
                  ? 'Bu gün için henüz AI notu yok. Planı güncelle!'
                  : notes,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: _C.textLight.withValues(alpha: 0.85),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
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
