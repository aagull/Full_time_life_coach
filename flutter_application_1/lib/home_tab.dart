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
import 'package:flutter_application_1/services/chat_service.dart';
import 'package:flutter_application_1/services/water_service.dart';
import 'package:flutter_application_1/services/notification_service.dart';
import 'package:flutter_application_1/services/step_service.dart';
import 'package:flutter_application_1/services/meal_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';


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
  final VoidCallback? onNavigateToCalories;
  final VoidCallback? onNavigateToRoutine;
  const HomeTab({super.key, this.onNavigateToCalories, this.onNavigateToRoutine});
  @override
  State<HomeTab> createState() => HomeTabState();
}

class HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _page = 0;

  // Su
  final _waterService = WaterService();
  int _waterMl = 0;
  int _waterGoal = 4000;

  // Adım
  final _stepService = StepService();
  int _steps = 0;
  int _stepGoal = 10000;

  // Kalori
  final _mealService = MealService();
  int _kcalIn = 0;
  int _kcalGoal = 2000;

  // Streak
  int _streakCount = 0;
  Set<int> _doneDays = {};

  // Chat
  var _msgs = <Map<String, dynamic>>[];
  final _chatCtrl = TextEditingController();
  final _chatScroll = ScrollController();

  final _chatService = ChatService();
  String? _activeConversationId;
  String? _planRoomId; // Eklenen değişken
  bool _isChatLoading = false;
  List<Map<String, dynamic>> _conversations = [];

  // Bildirim Ayarları
  bool _notifSleep = true;
  bool _notifWater = true;
  bool _notifMove = true;
  bool _notifMeal = true;
  bool _notifRoutine = true;

  // Animasyonlar
  late AnimationController _waveCtrl; // su dalgası
  late AnimationController _ecgCtrl; // ECG border
  late AnimationController _morphCtrl; // küre şekil geçişi

  @override
  void initState() {
    super.initState();
    _initWater();
    _initChat();
    _initStepsAndCalories();
    _initNotifications();
    _initStreakAndDays();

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

  Future<void> _initNotifications() async {
    final ns = NotificationService();
    await ns.init();
    await ns.requestPermissions();
  }

  Future<void> _initStepsAndCalories() async {
    // Adım sayar
    await _stepService.init();
    _stepService.onStepCountChanged = (steps) {
      if (mounted) setState(() => _steps = steps);
    };
    if (mounted) setState(() => _steps = _stepService.todaySteps);

    // Kalori hesaplama
    try {
      final meals = await _mealService.fetchTodayMeals();
      double totalKcal = 0;
      for (var m in meals) {
        totalKcal += (m['total_calories'] as num?)?.toDouble() ?? 0;
      }

      // Çok basit varsayılan kalori hedefi
      final waterGoal = await _waterService.calculateWaterGoal();
      // Su hedefini kullanarak basit bir orantı ile kalori hedefini alabiliriz veya profil'den çekilebilir
      // Şimdilik ortalama 2200 kabul edelim
      if (mounted) {
        setState(() {
          _kcalIn = totalKcal.round();
          _kcalGoal = 2200; // İstenirse physical_info'dan alınabilir
        });
        setState(() {}); // Kalori güncellendi
      }
    } catch (e) {
      debugPrint('HomeTab kalori verisi ekilemedi: $e');
    }
  }

  Future<void> _initStreakAndDays() async {
    final prefs = await SharedPreferences.getInstance();
    
    int streak = prefs.getInt('streak_count') ?? 0;
    String? lastActiveStr = prefs.getString('last_active_date');
    List<String> activeDates = prefs.getStringList('weekly_active_dates') ?? [];
    String? weekStartStr = prefs.getString('current_week_start');

    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    
    if (lastActiveStr != null) {
      DateTime lastActive = DateTime.parse(lastActiveStr);
      final difference = today.difference(lastActive).inDays;
      
      if (difference == 1) {
        streak++;
      } else if (difference > 1) {
        streak = 1;
      }
    } else {
      streak = 1;
    }
    
    int daysToSubtract = today.weekday - 1;
    DateTime currentWeekStart = today.subtract(Duration(days: daysToSubtract));
    String currentWeekStartStr = currentWeekStart.toIso8601String();

    if (weekStartStr != currentWeekStartStr) {
      activeDates.clear();
      weekStartStr = currentWeekStartStr;
    }

    String todayStr = today.toIso8601String();
    if (!activeDates.contains(todayStr)) {
      activeDates.add(todayStr);
    }

    Set<int> doneDays = {};
    for (String dateStr in activeDates) {
      DateTime d = DateTime.parse(dateStr);
      doneDays.add(d.weekday - 1);
    }

    await prefs.setInt('streak_count', streak);
    await prefs.setString('last_active_date', todayStr);
    await prefs.setStringList('weekly_active_dates', activeDates);
    await prefs.setString('current_week_start', weekStartStr ?? '');

    if (mounted) {
      setState(() {
        _streakCount = streak;
        _doneDays = doneDays;
      });
    }
  }

  Future<void> _initWater() async {
    final goal = await _waterService.calculateWaterGoal();
    final todayData = await _waterService.fetchTodayWater();

    if (mounted) {
      setState(() {
        _waterGoal = goal;
        _waterMl = todayData != null ? (todayData['water_ml'] as int) : 0;
      });
    }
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

  void _addWater() async {
    if (_waterMl >= _waterGoal) return;
    final newWater = math.min(_waterMl + 200, _waterGoal);
    setState(() => _waterMl = newWater);
    await _waterService.updateWater(newWater, _waterGoal);

    // Su eklendiğinde bildirimi güncelle
    NotificationService().scheduleWaterReminder(
      newWater,
      _waterGoal,
      _notifWater,
    );
  }

  Future<void> _initChat() async {
    final convs = await _chatService.fetchConversations();
    if (mounted) {
      setState(() {
        _conversations = convs;
      });
      if (convs.isNotEmpty) {
        if (_activeConversationId == null) {
          _loadConversation(convs.first['id']);
        }
      } else {
        setState(() {
          _msgs = [
            {'text': 'Merhaba! Sana nasıl yardımcı olabilirim? 😊', 'ai': true},
          ];
        });
      }
    }
  }

  Future<void> _loadConversation(String id) async {
    setState(() {
      _activeConversationId = id;
      _isChatLoading = true;
    });
    try {
      final messages = await _chatService.fetchMessages(id);
      if (mounted) {
        setState(() {
          _msgs = messages
              .map((m) => {'text': m['content'], 'ai': m['role'] != 'user'})
              .toList();
        });
        _scrollToBottom();
      }
    } finally {
      if (mounted) {
        setState(() => _isChatLoading = false);
      }
    }
  }

  void _startNewChat() {
    setState(() {
      _activeConversationId = null;
      _msgs = [
        {'text': 'Yeni bir konudan bahsedelim! 😊', 'ai': true},
      ];
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> openPlanRoom() async {
    try {
      // Sohbet sayfasına geç
      _pageCtrl.animateToPage(1, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      setState(() => _page = 1);
      
      // Plan Odası ID'sini al veya oluştur
      final planRoomId = await _chatService.ensurePlanRoom();
      setState(() => _planRoomId = planRoomId);
      
      // Listeyi yenile
      final convs = await _chatService.fetchConversations();
      setState(() => _conversations = convs);
      
      // Yükle
      await _loadConversation(planRoomId);
      
      // Eğer ilk kez açılıyorsa (mesaj yoksa) AI hoş geldin mesajı göster
      if (_msgs.isEmpty) {
        final welcomeText = 'Merhaba! ☆ Ben senin kişisel plan asistanınım. Haftalık programını mümkün olduğunca kişisel ve gerçekçi yapabilmem için sana birkaç soru sormam gerekiyor.\n\nHaydi başlayalım: Öğrenci misin, çalışıyor musun, yoksa ikisi de mi? 📚';
        setState(() {
          _msgs = [{'text': welcomeText, 'ai': true}];
        });
        // İlk mesajı veritabanına da kaydet ki geçmişten geldiğinde görebilsin
        try {
          await Supabase.instance.client.from('ai_messages').insert({
            'conversation_id': planRoomId,
            'user_id': Supabase.instance.client.auth.currentUser!.id,
            'role': 'assistant',
            'content': welcomeText,
            'date': DateTime.now().toIso8601String().split('T')[0]
          });
        } catch (e) {
          debugPrint('İlk mesaj DB ye yazılamadı: $e');
        }
      }
    } catch (e) {
      debugPrint('Plan Odası açılırken hata oluştu: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan Odası açılamadı: $e')));
      }
    }
  }

  void _showChatHistoryDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1A1A2E),
            title: Text(
              'Sohbet Geçmişi',
              style: GoogleFonts.nunito(color: Colors.white),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: _conversations.isEmpty
                  ? Center(
                      child: Text(
                        'Geçmiş bulunamadı',
                        style: TextStyle(color: TC.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _conversations.where((c) => c['context_type'] != 'plan').length,
                      itemBuilder: (context, i) {
                        final filtered = _conversations.where((c) => c['context_type'] != 'plan').toList();
                        final c = filtered[i];
                        final isPlanRoom = false;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: isPlanRoom ? BoxDecoration(
                            gradient: LinearGradient(
                              colors: [TC.accent.withValues(alpha: 0.2), TC.accent2.withValues(alpha: 0.1)],
                            ),
                            border: Border.all(color: TC.accent.withValues(alpha: 0.5)),
                            borderRadius: BorderRadius.circular(12),
                          ) : null,
                          child: ListTile(
                            leading: isPlanRoom ? const Icon(Icons.star_rounded, color: TC.accent) : null,
                            title: Text(
                              c['title'] ?? 'Sohbet',
                              style: TextStyle(
                                color: isPlanRoom ? TC.accent : TC.textLight,
                                fontWeight: isPlanRoom ? FontWeight.w800 : FontWeight.normal,
                              ),
                            ),
                            subtitle: Text(
                              c['created_at'].toString().split('T')[0],
                              style: TextStyle(color: TC.muted, fontSize: 10),
                            ),
                            trailing: isPlanRoom ? null : IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              onPressed: () async {
                                await _chatService.deleteConversation(c['id']);
                                setDialogState(() {
                                  _conversations.removeAt(i);
                                });
                                setState(() {});
                              },
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              _loadConversation(c['id']);
                            },
                          ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _sendMsg(String t) async {
    if (t.trim().isEmpty) return;
    setState(() {
      _msgs.add({'text': t.trim(), 'ai': false});
      _isChatLoading = true;
    });
    _chatCtrl.clear();
    _scrollToBottom();

    try {
      final response = await _chatService.sendMessage(
        t.trim(),
        _activeConversationId,
      );
      if (mounted) {
        setState(() {
          _msgs.add({'text': response['reply'], 'ai': true});
          _activeConversationId = response['conversationId'];
        });
        _scrollToBottom();

        // Plan oluşturuldu action'ı: Rutin sayfasına yönlendir
        if (response['action'] == 'navigate_to_routine') {
          await Future.delayed(const Duration(milliseconds: 1200));
          if (mounted && widget.onNavigateToRoutine != null) {
            widget.onNavigateToRoutine!();
          }
        }

        // Sohbet listesini yenile
        if (_conversations.isEmpty ||
            _conversations.first['id'] != _activeConversationId) {
          _chatService.fetchConversations().then((convs) {
            if (mounted) {
              setState(() {
                _conversations = convs;
              });
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Sohbet Hatası: $e");
      if (mounted) {
        setState(() {
          _msgs.add({
            'text': 'Bağlantı hatası oluştu, lütfen tekrar dene.',
            'ai': true,
          });
        });
        _scrollToBottom();
      }
    } finally {
      if (mounted) {
        setState(() => _isChatLoading = false);
      }
    }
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
        GestureDetector(
          onTap: () => _showNotificationSettings(context),
          child: const _GlassBtn(
            child: Icon(
              Icons.notifications_outlined,
              color: TC.textLight,
              size: 19,
            ),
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
                                  isLoading: _isChatLoading,
                                  onNewChat: _startNewChat,
                                  onShowHistory: _showChatHistoryDialog,
                                  onOpenPlanRoom: openPlanRoom,
                                  isPlanRoom: _activeConversationId != null && _activeConversationId == _planRoomId,
                                ),
                                _CaloriePage(
                                  eaten: _kcalIn,
                                  goal: _kcalGoal,
                                  onAdd: widget.onNavigateToCalories,
                                ),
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

              const SizedBox(height: 10),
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

  void _showNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            Widget buildSwitch(
              String title,
              bool value,
              ValueChanged<bool> onChanged,
            ) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: TC.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: TC.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: TC.textLight,
                      ),
                    ),
                    Switch(
                      value: value,
                      onChanged: onChanged,
                      activeColor: TC.accent,
                      activeTrackColor: TC.accent.withOpacity(0.5),
                      inactiveThumbColor: TC.muted,
                      inactiveTrackColor: Colors.black.withOpacity(0.3),
                    ),
                  ],
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              decoration: const BoxDecoration(
                color: Color(0xFF141414), // Koyu arka plan
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    'Bildirim Ayarları',
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: TC.textLight,
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildSwitch('Uyku Hatırlatıcı', _notifSleep, (v) {
                    setModalState(() => _notifSleep = v);
                    setState(() => _notifSleep = v);
                  }),
                  buildSwitch('Su Hatırlatıcı', _notifWater, (v) {
                    setModalState(() => _notifWater = v);
                    setState(() => _notifWater = v);
                    if (v) {
                      NotificationService().scheduleWaterReminder(
                        _waterMl,
                        _waterGoal,
                        true,
                      );
                    } else {
                      NotificationService()
                          .cancelAll(); // veya su spesifik id'yi iptal et
                    }
                  }),
                  buildSwitch('Hareket Hatırlatıcı', _notifMove, (v) {
                    setModalState(() => _notifMove = v);
                    setState(() => _notifMove = v);
                  }),
                  buildSwitch('Öğün Takibi Bildirimleri', _notifMeal, (v) {
                    setModalState(() => _notifMeal = v);
                    setState(() => _notifMeal = v);
                  }),
                  buildSwitch('Rutin Bildirimleri', _notifRoutine, (v) {
                    setModalState(() => _notifRoutine = v);
                    setState(() => _notifRoutine = v);
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ECG BORDER PAINTER  v2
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
            filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
            child: Stack(
              children: [
                // ── Sol yarım: Su
                Positioned(
                  left: 0,
                  top: 0,
                  width: w,
                  height: h,
                  child: CustomPaint(painter: _LeftBgPainter()),
                ),
                // ── Sağ yarım: Adım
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
            const Color(0xFF1F92C0).withValues(alpha: 0.15),
            const Color(0xFF1A3A5C).withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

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
            TC.willow.withValues(alpha: 0.15),
            const Color(0xFF1B2810).withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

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
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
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
  final bool isLoading;
  final VoidCallback onNewChat;
  final VoidCallback onShowHistory;
  final VoidCallback onOpenPlanRoom;
  final bool isPlanRoom;

  const _ChatPage({
    required this.msgs,
    required this.ctrl,
    required this.scroll,
    required this.onSend,
    required this.isLoading,
    required this.onNewChat,
    required this.onShowHistory,
    required this.onOpenPlanRoom,
    required this.isPlanRoom,
  });

  @override
  Widget build(BuildContext context) {
    // YENİ: Sayfanın şeffaf görünmemesi için koyu arka plan eklendi
    // Plan odasındaysa çok şeffaf bir turuncu filtre eklendi
    return Container(
      color: isPlanRoom 
          ? TC.accent.withValues(alpha: 0.12)
          : const Color(0xFF111424).withValues(alpha: 0.85),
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
                        isPlanRoom ? 'Plan Odası ✦' : 'ProLife Asistan',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isPlanRoom ? TC.accent : TC.textLight,
                        ),
                      ),
                      isLoading
                          ? Text(
                              'Yazıyor...',
                              style: GoogleFonts.nunito(
                                fontSize: 9.5,
                                color: TC.willow,
                              ),
                            )
                          : Text(
                              'Kişisel asistanın',
                              style: GoogleFonts.nunito(
                                fontSize: 9.5,
                                color: TC.muted,
                              ),
                            ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onShowHistory,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.history,
                      color: TC.textLight,
                      size: 14,
                    ),
                  ),
                ),
                // Plan butonu
                GestureDetector(
                  onTap: onOpenPlanRoom,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [TC.accent.withValues(alpha: 0.22), TC.accent2.withValues(alpha: 0.18)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: TC.accent.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      '✦ Plan',
                      style: GoogleFonts.nunito(
                        fontSize: 9,
                        color: TC.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onNewChat,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: TC.willow.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: TC.willow.withValues(alpha: 0.40),
                      ),
                    ),
                    child: Text(
                      '+ Yeni',
                      style: GoogleFonts.nunito(
                        fontSize: 9,
                        color: TC.willow,
                        fontWeight: FontWeight.w700,
                      ),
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: isPlanRoom ? [TC.accent, TC.accent2] : [TC.accent, TC.accent2]),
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
  final int eaten;
  final int goal;
  final VoidCallback? onAdd;

  const _CaloriePage({required this.eaten, required this.goal, this.onAdd});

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
                onTap: onAdd,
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
