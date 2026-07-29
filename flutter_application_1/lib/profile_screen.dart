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
import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'screens/crop_screen.dart';
import 'main.dart';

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

  String _name = 'Yükleniyor...';
  String _email = '';
  String? _avatarUrl;
  double _height = 178;
  double _weight = 74.5;
  String _phone = '';
  String _gender = 'male';
  int? _birthYear;

  int _selectedDayIndex = 4;

  List<_DayStat> _weekStats = [
    _DayStat(day: 'Pzt', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Sal', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Çar', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Per', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Cum', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Cmt', progress: 0.0, calories: 0, steps: 0, water: 0.0),
    _DayStat(day: 'Paz', progress: 0.0, calories: 0, steps: 0, water: 0.0),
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
    _selectedDayIndex = DateTime.now().weekday - 1; // Bugün seçili gelsin
    _fetchProfile();
    _fetchWeekStats();
  }

  Future<void> _fetchProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        // 1. Profil Temel Bilgileri
        final profileRes = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        // 2. Fiziksel Bilgiler
        final physResList = await Supabase.instance.client
            .from('physical_info')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(1);
            
        final physRes = physResList.isNotEmpty ? physResList.first : null;

        if (mounted) {
          setState(() {
            if (profileRes != null) {
              _name = '${profileRes['first_name'] ?? ''} ${profileRes['last_name'] ?? ''}'.trim();
              if (_name.isEmpty) _name = 'Kullanıcı';
              _email = profileRes['email'] ?? user.email ?? '';
              _avatarUrl = profileRes['avatar_url'];
              _phone = profileRes['phone'] ?? '';
            }
            if (physRes != null) {
              _height = double.tryParse(physRes['height_cm']?.toString() ?? '178') ?? 178;
              _weight = double.tryParse(physRes['weight_kg']?.toString() ?? '74.5') ?? 74.5;
              _gender = physRes['gender'] ?? 'male';
              _birthYear = physRes['birth_year'];
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Profil çekilirken hata: $e');
    }
  }

  bool _isLoggingOut = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile == null) return;
      
      final bytes = await pickedFile.readAsBytes();
      
      if (!mounted) return;
      final croppedBytes = await Navigator.push<Uint8List>(
        context,
        MaterialPageRoute(
          builder: (_) => CropScreen(imageBytes: bytes),
        ),
      );
      
      if (croppedBytes != null) {
        await _uploadAvatar(croppedBytes);
      }
    } catch (e) {
      debugPrint('Resim seçilirken hata: $e');
    }
  }

  Future<void> _uploadAvatar(Uint8List bytes) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    try {
      final fileName = '${user.id}_avatar.png';
      
      await Supabase.instance.client.storage
          .from('profile-photos')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(upsert: true, contentType: 'image/png'),
          );
          
      final url = Supabase.instance.client.storage
          .from('profile-photos')
          .getPublicUrl(fileName);
          
      final finalUrl = '$url?t=${DateTime.now().millisecondsSinceEpoch}';
          
      await Supabase.instance.client
          .from('profiles')
          .update({'avatar_url': finalUrl})
          .eq('id', user.id);
          
      setState(() {
        _avatarUrl = finalUrl;
      });
      
    } catch (e) {
      debugPrint('Avatar yüklenirken hata: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profil fotoğrafı yüklenemedi: $e')));
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E), // bgDark
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _C.accent.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Profil Fotoğrafı',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _C.textLight,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ImagePickerOption(
                    icon: Icons.camera_alt_outlined,
                    label: 'Kamera',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _ImagePickerOption(
                    icon: Icons.photo_library_outlined,
                    label: 'Galeri',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      }
    );
  }

  Future<void> _fetchWeekStats() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    // Haftanın başı (Pazartesi)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startStr = startOfWeek.toIso8601String().split('T')[0];

    try {
      // 1. Öğünler (Kalori)
      final mealsRes = await Supabase.instance.client
          .from('meals')
          .select('date, total_calories')
          .eq('user_id', user.id)
          .gte('date', startStr);

      // 2. Adımlar
      final stepsRes = await Supabase.instance.client
          .from('step_tracking')
          .select('date, steps, goal_steps')
          .eq('user_id', user.id)
          .gte('date', startStr);

      // 3. Su
      final waterRes = await Supabase.instance.client
          .from('water_tracking')
          .select('date, water_ml, goal_ml')
          .eq('user_id', user.id)
          .gte('date', startStr);

      final List<_DayStat> newStats = [];
      final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

      for (int i = 0; i < 7; i++) {
        final currentDay = startOfWeek.add(Duration(days: i));
        final dayStr = currentDay.toIso8601String().split('T')[0];

        // Kalori topla
        double totalKcal = 0;
        for (var m in mealsRes) {
          if (m['date'] == dayStr) {
            totalKcal += (m['total_calories'] as num?)?.toDouble() ?? 0;
          }
        }

        // Adım bul
        int steps = 0;
        int stepGoal = 10000;
        for (var s in stepsRes) {
          if (s['date'] == dayStr) {
            steps = s['steps'] as int;
            stepGoal = s['goal_steps'] as int;
            break;
          }
        }

        // Su bul
        double waterLiters = 0;
        int waterGoal = 4000;
        for (var w in waterRes) {
          if (w['date'] == dayStr) {
            waterLiters = (w['water_ml'] as int) / 1000.0;
            waterGoal = w['goal_ml'] as int;
            break;
          }
        }

        // Basit bir ortalama progress hesaplaması
        // Örn: kalori hedefi varsayılan 2200 kabul edelim
        double calorieProgress = (totalKcal / 2200).clamp(0.0, 1.0);
        double stepProgress = (steps / stepGoal).clamp(0.0, 1.0);
        double waterProgress = ((waterLiters * 1000) / waterGoal).clamp(0.0, 1.0);

        // Ağırlıklı genel progress
        double progress = (calorieProgress + stepProgress + waterProgress) / 3;

        newStats.add(_DayStat(
          day: dayNames[i],
          progress: progress,
          calories: totalKcal.round(),
          steps: steps,
          water: waterLiters,
        ));
      }

      if (mounted) {
        setState(() {
          _weekStats = newStats;
        });
      }
    } catch (e) {
      debugPrint('İstatistikleri çekerken hata: $e');
    }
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
  Timer? _logoutTimer;

  Widget _buildLogoutButton() {
    return TapRegion(
      onTapOutside: (_) {
        if (_isLoggingOut) {
          setState(() => _isLoggingOut = false);
          _logoutTimer?.cancel();
        }
      },
      child: GestureDetector(
        onTap: () async {
          if (!_isLoggingOut) {
            setState(() => _isLoggingOut = true);
            _logoutTimer?.cancel();
            _logoutTimer = Timer(const Duration(seconds: 3), () {
              if (mounted && _isLoggingOut) {
                setState(() => _isLoggingOut = false);
              }
            });
          } else {
            _logoutTimer?.cancel();
            await Supabase.instance.client.auth.signOut();
            if (mounted) {
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ProlifeApp()), 
                (route) => false,
              );
            }
          }
        },
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: _isLoggingOut ? 160 : 40,
        height: 40,
        decoration: BoxDecoration(
          color: _isLoggingOut ? Colors.redAccent.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isLoggingOut ? Colors.redAccent : Colors.white.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout,
              color: _isLoggingOut ? Colors.white : _C.textLight,
              size: 20,
            ),
            if (_isLoggingOut) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hesaptan Çık',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]
          ],
        ),
      ),
    ));
  }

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
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: _buildLogoutButton(),
          ),
          const SizedBox(height: 8),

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
                    child: _avatarUrl != null && _avatarUrl!.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              _avatarUrl!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Text('👤', style: TextStyle(fontSize: 34)),
                                );
                              },
                            ),
                          )
                        : const Center(
                            child: Text('👤', style: TextStyle(fontSize: 34)),
                          ),
                  ),
                  GestureDetector(
                    onTap: _showImagePickerOptions,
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_weekStats.length, (i) {
          final stat = _weekStats[i];
          final isSelected = i == _selectedDayIndex;
          final barH = (stat.progress * maxBarH).clamp(8.0, maxBarH);

          return GestureDetector(
            onTap: () => setState(() => _selectedDayIndex = i),
            child: Container(
              width: 50, // Sabit genişlik
              color: Colors.transparent, // Dokunma alanı için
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
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? _C.accent : _C.muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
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
        phone: _phone,
        gender: _gender,
        birthYear: _birthYear,
        onSaved: _fetchProfile,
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
                              Expanded(
                                child: Column(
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
  final String email;
  final String phone;
  final String gender;
  final int? birthYear;
  final VoidCallback onSaved;

  const _EditProfileSheet({
    required this.name,
    required this.height,
    required this.weight,
    required this.email,
    required this.phone,
    required this.gender,
    this.birthYear,
    required this.onSaved,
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
    _birthCtrl = TextEditingController(text: widget.birthYear?.toString() ?? '');
    _emailCtrl = TextEditingController(text: widget.email);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _gender = widget.gender;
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
                    onTap: () async {
                      final user = Supabase.instance.client.auth.currentUser;
                      if (user == null) return;
                      
                      try {
                        final names = _nameCtrl.text.trim().split(' ');
                        final firstName = names.isNotEmpty ? names.first : '';
                        final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
                        
                        await Supabase.instance.client.from('profiles').upsert({
                          'id': user.id,
                          'first_name': firstName,
                          'last_name': lastName,
                          'email': _emailCtrl.text.trim(),
                        });
                        
                        final physResList = await Supabase.instance.client
                            .from('physical_info')
                            .select('id')
                            .eq('user_id', user.id)
                            .order('created_at', ascending: false)
                            .limit(1);
                            
                        final physRes = physResList.isNotEmpty ? physResList.first : null;

                        final physPayload = {
                          'user_id': user.id,
                          'height_cm': double.tryParse(_heightCtrl.text),
                          'weight_kg': double.tryParse(_weightCtrl.text),
                          'birth_year': int.tryParse(_birthCtrl.text),
                          'gender': _gender,
                        };
                        
                        if (physRes != null && physRes['id'] != null) {
                          physPayload['id'] = physRes['id'];
                        }

                        await Supabase.instance.client.from('physical_info').upsert(physPayload);
                        
                        widget.onSaved();
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        debugPrint('Profil güncellenemedi: $e');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Güncellenirken bir hata oluştu: $e', style: GoogleFonts.nunito()),
                              backgroundColor: Colors.redAccent,
                            )
                          );
                        }
                      }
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
class _ImagePickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImagePickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _C.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: _C.accent.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, color: _C.accent, size: 32),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.nunito(color: _C.textLight)),
        ],
      ),
    );
  }
}
