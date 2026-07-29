// ──────────────────────────────────────────────────────────────
//  registration_steps.dart
//  Prolife – AI Health Coach
//  Kayıt Akışı Adım 2 ve 3: Hedefler & Çalışma Takvimi
// ──────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'services/auth_service.dart';

// ─── RENK PALETİ ─────────────────────────────────────────────
class AppColors {
  static const bg = Color(0xFF1C1209);
  static const surface = Color(0xFF251A0F);
  static const card = Color(0xFF2E2114);
  static const cardLight = Color(0xFF3A2A18);
  static const accent = Color(0xFFF9D892); // marzipan
  static const accent2 = Color(0xFFE3738C); // lilium
  static const willow = Color(0xFFBFCC6B);
  static const gold = Color(0xFFF9D892);
  static const textLight = Color(0xFFF5EDD8);
  static const muted = Color(0xFF90908E);
  static const border = Color(0x33F9D892);
}

// ─── YERELLEŞTIRME ───────────────────────────────────────────
class RS {
  static const Map<String, Map<String, dynamic>> _d = {
    'tr': {
      'step_of': 'Adım',
      'step_goals_title': 'Hedeflerim',
      'step_sched_title': 'Programım',
      'robot_name': 'Prolife AI',
      'robot_greeting':
          'Merhaba! Ben Prolife AI, senin kişisel sağlık koçunum! 👋\nSana gerçekten özel bir plan hazırlayabilmem için seni biraz tanımak istiyorum. Hazır mısın?',
      'goals_heading': 'Ana hedefin ne?',
      'goals_sub': 'Birden fazla seçebilirsin',
      'goals': [
        {'icon': 'assets/icons/ic_goal_weight.png', 'label': 'Kilo Vermek'},
        {'icon': 'assets/icons/ic_goal_muscle.png', 'label': 'Kas Kazanmak'},
        {
          'icon': 'assets/icons/ic_goal_nutrition.png',
          'label': 'Sağlıklı Beslenmek',
        },
        {'icon': 'assets/icons/ic_goal_sleep.png', 'label': 'Uyku Düzeni'},
        {'icon': 'assets/icons/ic_goal_stress.png', 'label': 'Stres Azaltmak'},
        {'icon': 'assets/icons/ic_goal_active.png', 'label': 'Aktif Yaşam'},
        {'icon': 'assets/icons/ic_goal_heart.png', 'label': 'Kalp Sağlığı'},
        {
          'icon': 'assets/icons/ic_goal_wellness.png',
          'label': 'Genel Yaşam Kalitesi',
        },
      ],
      'extra_label': 'Eklemek istediğin bir şey var mı?',
      'extra_hint': 'Sağlık geçmişin, alerjilerin, özel durumların...',
      'btn_next': 'Devam Et',
      'sched_heading': 'Günlük programın nasıl?',
      'sched_sub': 'Prolife AI planini buna gore ayarlasın',
      'days_heading': 'Hangi günler çalışıyorsun?',
      'days': ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      'hours_heading': 'Günde ortalama kaç saat çalışıyorsun?',
      'hours_opts': ['0 – 4 Saat', '4 – 8 Saat', '8 – 12 Saat'],
      'hours_icons': [
        'assets/icons/ic_hours_flexible.png',
        'assets/icons/ic_hours_standard.png',
        'assets/icons/ic_hours_intense.png',
      ],
      'hours_descs': ['Esnek & Serbest', 'Standart Mesai', 'Yoğun Tempo'],
      'free_heading': 'Kendin için kaç saat ayırabilirsin?',
      'free_opts': ['< 1 Saat', '1 – 2 Saat', '2+ Saat'],
      'free_icons': [
        'assets/icons/ic_free_1h.png',
        'assets/icons/ic_free_2h.png',
        'assets/icons/ic_free_3h.png',
      ],
      'allergen_heading': 'Alerjilerin var mı?',
      'allergen_sub': 'Birden fazla seçebilirsin',
      'allergen_custom_label': 'Listede yok mu?',
      'allergen_custom_hint': 'Alerjeni yaz ve ekle...',
      'allergen_add': 'Ekle',
      'allergens': [
        {'icon': 'assets/icons/ic_allergen_egg.png', 'label': 'Yumurta'},
        {'icon': 'assets/icons/ic_allergen_milk.png', 'label': 'Süt / Laktoz'},
        {'icon': 'assets/icons/ic_allergen_fish.png', 'label': 'Balık'},
        {'icon': 'assets/icons/ic_allergen_sesame.png', 'label': 'Susam'},
        {
          'icon': 'assets/icons/ic_allergen_shellfish.png',
          'label': 'Kabuklu Deniz Ürünleri',
        },
        {'icon': 'assets/icons/ic_allergen_soy.png', 'label': 'Soya'},
        {
          'icon': 'assets/icons/ic_allergen_gluten.png',
          'label': 'Gluten / Buğday',
        },
        {'icon': 'assets/icons/ic_allergen_peanut.png', 'label': 'Fıstık'},
        {'icon': 'assets/icons/ic_allergen_nut.png', 'label': 'Fındık / Ceviz'},
        {
          'icon': 'assets/icons/ic_allergen_pollen.png',
          'label': 'Meyve Poleni',
        },
      ],
      'physical_heading': 'Fiziksel Bilgilerin',
      'physical_sub': 'Planını kişiselleştirmek için kullanacağız',
      'gender_heading': 'Cinsiyet',
      'gender_male': 'Erkek',
      'gender_female': 'Kadın',
      'gender_other': 'Belirtmek İstemiyorum',
      'height_lbl': 'Boy (cm)',
      'height_hint': 'örn. 175',
      'weight_lbl': 'Kilo (kg)',
      'weight_hint': 'örn. 70',
      'birth_lbl': 'Doğum Yılı',
      'birth_hint': 'örn. 1995',
      'progress_allergen': 'Alerjiler',
      'progress_physical': 'Fiziksel',
      'btn_complete': 'Tamamla',
      'btn_finish': 'Hadi Devam Edelim!',
      'btn_back': 'Geri',
      'progress_goals': 'Hedefler',
      'progress_sched': 'Program',
    },
    'en': {
      'step_of': 'Step',
      'step_goals_title': 'My Goals',
      'step_sched_title': 'My Schedule',
      'robot_name': 'Prolife AI',
      'robot_greeting':
          "Hi there! I'm Prolife AI, your personal health coach!\nTo build a truly personalized plan for you, I'd love to get to know you better. Ready?",
      'goals_heading': 'What\'s your main goal?',
      'goals_sub': 'You can choose more than one',
      'goals': [
        {'icon': '⚖️', 'label': 'Lose Weight'},
        {'icon': '💪', 'label': 'Build Muscle'},
        {'icon': '🥗', 'label': 'Eat Healthy'},
        {'icon': '😴', 'label': 'Sleep Better'},
        {'icon': '🧘', 'label': 'Reduce Stress'},
        {'icon': '🏃', 'label': 'Active Lifestyle'},
        {'icon': '❤️', 'label': 'Heart Health'},
        {'icon': '🌿', 'label': 'Overall Wellness'},
      ],
      'extra_label': 'Anything else you\'d like to share?',
      'extra_hint': 'Health history, allergies, special conditions...',
      'btn_next': 'Continue',
      'sched_heading': 'What does your daily schedule look like?',
      'sched_sub': 'Prolife AI will tailor your plan accordingly',
      'days_heading': 'Which days do you work?',
      'days': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      'hours_heading': 'How many hours do you work per day on average?',
      'hours_opts': ['0 - 4 Hours', '4 - 8 Hours', '8 - 12 Hours'],
      'hours_icons': [
        'assets/icons/ic_hours_flexible.png',
        'assets/icons/ic_hours_standard.png',
        'assets/icons/ic_hours_intense.png',
      ],
      'hours_descs': ['Flexible & Free', 'Standard Hours', 'Intense Pace'],
      'free_heading': 'How many hours can you dedicate to yourself?',
      'free_opts': ['< 1 Hour', '1 - 2 Hours', '2+ Hours'],
      'free_icons': ['⚡', '🌱', '🌟'],
      'allergen_heading': 'Do you have any allergies?',
      'allergen_sub': 'You can choose more than one',
      'allergen_custom_label': 'Not in the list?',
      'allergen_custom_hint': 'Type an allergen and add...',
      'allergen_add': 'Add',
      'allergens': [
        {'icon': '🥛', 'label': 'Milk / Lactose'},
        {'icon': '🌾', 'label': 'Gluten / Wheat'},
        {'icon': '🥜', 'label': 'Peanuts'},
        {'icon': '🌰', 'label': 'Tree Nuts'},
        {'icon': '🥚', 'label': 'Eggs'},
        {'icon': '🐟', 'label': 'Fish'},
        {'icon': '🦐', 'label': 'Shellfish'},
        {'icon': '🫘', 'label': 'Soy'},
        {'icon': '🌱', 'label': 'Sesame'},
        {'icon': '🍑', 'label': 'Fruit Pollen'},
      ],
      'physical_heading': 'Physical Information',
      'physical_sub': 'We\'ll use this to personalize your plan',
      'gender_heading': 'Gender',
      'gender_male': 'Male',
      'gender_female': 'Female',
      'gender_other': 'Prefer Not to Say',
      'height_lbl': 'Height (cm)',
      'height_hint': 'e.g. 175',
      'weight_lbl': 'Weight (kg)',
      'weight_hint': 'e.g. 70',
      'birth_lbl': 'Birth Year',
      'birth_hint': 'e.g. 1995',
      'progress_allergen': 'Allergies',
      'progress_physical': 'Physical',
      'btn_complete': 'Complete',
      'btn_finish': "Let's Go!",
      'btn_back': 'Back',
      'progress_goals': 'Goals',
      'progress_sched': 'Schedule',
    },
  };

  static dynamic get(String lang, String key) => _d[lang]?[key] ?? '';
  static List<Map<String, String>> goals(String lang) =>
      List<Map<String, String>>.from(
        (_d[lang]?['goals'] as List).map((e) => Map<String, String>.from(e)),
      );
  static List<Map<String, String>> allergens(String lang) =>
      List<Map<String, String>>.from(
        (_d[lang]?['allergens'] as List).map(
          (e) => Map<String, String>.from(e),
        ),
      );
}

// ─── ANA EKRAN ────────────────────────────────────────────────
class RegistrationStepsScreen extends StatefulWidget {
  final String lang;
  final String firstName;

  const RegistrationStepsScreen({
    super.key,
    required this.lang,
    required this.firstName,
  });

  @override
  State<RegistrationStepsScreen> createState() =>
      _RegistrationStepsScreenState();
}

class _RegistrationStepsScreenState extends State<RegistrationStepsScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  final int _totalSteps = 4;

  final Set<int> _selectedGoals = {};
  final TextEditingController _extraCtrl = TextEditingController();

  final Set<int> _workDays = {0, 1, 2, 3, 4};
  int _workHoursIndex = 1;
  int _freeHoursIndex = 1;

  final Set<int> _selectedAllergens = {};
  final List<String> _customAllergens = [];
  final TextEditingController _customAllergenCtrl = TextEditingController();

  String _gender = '';
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _birthCtrl = TextEditingController();

  late AnimationController _slideCtrl;
  late AnimationController _robotCtrl;
  late Animation<double> _robotBounce;
  late Animation<Offset> _slideAnim;

  String t(String key) => RS.get(widget.lang, key).toString();
  List<Map<String, String>> get goals => RS.goals(widget.lang);

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.06, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _slideCtrl.forward();

    _robotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _robotBounce = Tween<double>(
      begin: -4,
      end: 4,
    ).animate(CurvedAnimation(parent: _robotCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _robotCtrl.dispose();
    _extraCtrl.dispose();
    _customAllergenCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _birthCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _slideCtrl.reset();
      setState(() => _currentStep++);
      _slideCtrl.forward();
    } else {
      _onFinish();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _slideCtrl.reset();
      setState(() => _currentStep--);
      _slideCtrl.forward();
    }
  }

  Future<void> _onFinish() async {
    // 1. Verileri topla ve kaydet
    try {
      final selectedGoalLabels = _selectedGoals.map((i) => goals[i]['label']!).toList();
      final extraGoals = _extraCtrl.text.trim();
      final allergenList = RS.allergens(widget.lang);
      final selectedAllergenLabels = _selectedAllergens.map((i) => allergenList[i]['label']!).toList();

      await AuthService().updateProfileDetails(
        goals: selectedGoalLabels,
        extraGoals: extraGoals,
        workDays: _workDays.toList(),
        workHoursIndex: _workHoursIndex,
        freeHoursIndex: _freeHoursIndex,
        allergens: selectedAllergenLabels,
        customAllergens: _customAllergens,
        gender: _gender,
        height: double.tryParse(_heightCtrl.text),
        weight: double.tryParse(_weightCtrl.text),
        birthYear: int.tryParse(_birthCtrl.text),
      );
    } catch (e) {
      debugPrint('Profil güncellenirken hata: $e');
      // İsteğe bağlı: Hata mesajı gösterilebilir, ancak şimdilik devam edelim.
    }

    // 2. Ana Ekrana Yönlendir
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, anim, _) => const HomeScreen(),
          transitionsBuilder: (_, anim, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 500),
        ),
        (route) => false,
      );
    }
  }

  // ─── ADIM 3: ALERJILER ───────────────────────────────────
  Widget _buildAllergenStep() {
    final allergenList = RS.allergens(widget.lang);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: 'assets/icons/ic_header_allergen.png',
            title: t('allergen_heading'),
            sub: t('allergen_sub'),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allergenList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.8,
            ),
            itemBuilder: (_, i) {
              final isSelected = _selectedAllergens.contains(i);
              return _GoalChip(
                icon: allergenList[i]['icon']!,
                label: allergenList[i]['label']!,
                isSelected: isSelected,
                onTap: () => setState(() {
                  isSelected
                      ? _selectedAllergens.remove(i)
                      : _selectedAllergens.add(i);
                }),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            t('allergen_custom_label').toUpperCase(),
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _customAllergenCtrl,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                  decoration: InputDecoration(
                    hintText: t('allergen_custom_hint'),
                    hintStyle: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                    filled: true,
                    fillColor: AppColors.card,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.accent,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  final val = _customAllergenCtrl.text.trim();
                  if (val.isNotEmpty) {
                    setState(() {
                      _customAllergens.add(val);
                      _customAllergenCtrl.clear();
                    });
                  }
                },
                child: Container(
                  height: 48,
                  width: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.accent, AppColors.accent2],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      t('allergen_add'),
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1C1209),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_customAllergens.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _customAllergens.asMap().entries.map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+ ${e.value}',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _customAllergens.removeAt(e.key)),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─── ADIM 4: FIZIKSEL BILGILER ───────────────────────────
  Widget _buildPhysicalStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: 'assets/icons/ic_header_physical.png',
            title: t('physical_heading'),
            sub: t('physical_sub'),
          ),
          const SizedBox(height: 28),
          _CardBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BlockTitle(t('gender_heading')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _GenderChip(
                      icon: 'assets/icons/ic_physical_male.png',
                      label: t('gender_male'),
                      isSelected: _gender == 'male',
                      onTap: () => setState(() => _gender = 'male'),
                    ),
                    const SizedBox(width: 10),
                    _GenderChip(
                      icon: 'assets/icons/ic_physical_female.png',
                      label: t('gender_female'),
                      isSelected: _gender == 'female',
                      onTap: () => setState(() => _gender = 'female'),
                    ),
                    const SizedBox(width: 10),
                    _GenderChip(
                      icon: 'assets/icons/ic_physical_other.png',
                      label: t('gender_other'),
                      isSelected: _gender == 'other',
                      onTap: () => setState(() => _gender = 'other'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CardBlock(
                  child: _PhysicalInput(
                    icon: 'assets/icons/ic_physical_height.png',
                    label: t('height_lbl'),
                    hint: t('height_hint'),
                    controller: _heightCtrl,
                    type: TextInputType.number,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CardBlock(
                  child: _PhysicalInput(
                    icon: 'assets/icons/ic_physical_weight.png',
                    label: t('weight_lbl'),
                    hint: t('weight_hint'),
                    controller: _weightCtrl,
                    type: TextInputType.number,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _CardBlock(
            child: _PhysicalInput(
              icon: 'assets/icons/ic_physical_birth.png',
              label: t('birth_lbl'),
              hint: t('birth_hint'),
              controller: _birthCtrl,
              type: TextInputType.number,
            ),
          ),
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: _robotBounce,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, _robotBounce.value * 0.5),
              child: child,
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.10),
                    AppColors.accent2.withValues(alpha: 0.06),
                  ],
                ),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.accent, AppColors.accent2],
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/icons/ic_header_star.png',
                        width: 22,
                        height: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.lang == 'tr'
                          ? 'Harika! Tüm bilgilerini aldım. Sana özel sağlık planın hazırlanıyor... 🌟'
                          : 'Amazing! I have all your info. Your personalized health plan is being prepared... 🌟',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        height: 1.55,
                        color: AppColors.textLight.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          _buildAmbientOrbs(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildProgressBar(),
                Expanded(
                  child: SlideTransition(
                    position: _slideAnim,
                    child: FadeTransition(
                      opacity: _slideCtrl,
                      child: switch (_currentStep) {
                        0 => _buildGoalsStep(),
                        1 => _buildScheduleStep(),
                        2 => _buildAllergenStep(),
                        3 => _buildPhysicalStep(),
                        _ => _buildGoalsStep(),
                      },
                    ),
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmbientOrbs() {
    return Stack(
      children: [
        Positioned(
          top: -60,
          right: -40,
          child: _Orb(
            size: 260,
            color: AppColors.accent2.withValues(alpha: 0.10),
          ),
        ),
        Positioned(
          bottom: 60,
          left: -50,
          child: _Orb(
            size: 220,
            color: AppColors.accent.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Row(
        children: [
          if (_currentStep > 0)
            GestureDetector(
              onTap: _prevStep,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textLight,
                  size: 16,
                ),
              ),
            )
          else
            const SizedBox(width: 40),
          const Spacer(),
          Text(
            'Prolife',
            style: GoogleFonts.nunito(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.accent,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              '${t('step_of')} ${_currentStep + 1}/$_totalSteps',
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: List.generate(_totalSteps, (i) {
          final isActive = i == _currentStep;
          final isDone = i < _currentStep;
          final labels = [
            t('progress_goals'),
            t('progress_sched'),
            t('progress_allergen'),
            t('progress_physical'),
          ];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < _totalSteps - 1 ? 8 : 0),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: isActive || isDone
                          ? const LinearGradient(
                              colors: [AppColors.accent, AppColors.accent2],
                            )
                          : null,
                      color: isActive || isDone ? null : AppColors.card,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    style: GoogleFonts.nunito(
                      fontSize: 10,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive
                          ? AppColors.accent
                          : isDone
                          ? AppColors.accent.withValues(alpha: 0.6)
                          : AppColors.muted,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGoalsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RobotGreeting(
            lang: widget.lang,
            bounceAnim: _robotBounce,
            firstName: widget.firstName,
          ),
          const SizedBox(height: 28),
          Text(
            t('goals_heading'),
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t('goals_sub'),
            style: GoogleFonts.nunito(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: goals.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.8,
            ),
            itemBuilder: (_, i) {
              final isSelected = _selectedGoals.contains(i);
              return _GoalChip(
                icon: goals[i]['icon']!,
                label: goals[i]['label']!,
                isSelected: isSelected,
                onTap: () => setState(() {
                  isSelected ? _selectedGoals.remove(i) : _selectedGoals.add(i);
                }),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            t('extra_label').toUpperCase(),
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _extraCtrl,
            maxLines: 3,
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textLight),
            decoration: InputDecoration(
              hintText: t('extra_hint'),
              hintStyle: GoogleFonts.nunito(
                fontSize: 13,
                color: AppColors.muted,
              ),
              filled: true,
              fillColor: AppColors.card,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.accent,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildScheduleStep() {
    final days = List<String>.from(RS.get(widget.lang, 'days') as List);
    final hoursOpts = List<String>.from(
      RS.get(widget.lang, 'hours_opts') as List,
    );
    final hoursIcons = List<String>.from(
      RS.get(widget.lang, 'hours_icons') as List,
    );
    final hoursDesc = List<String>.from(
      RS.get(widget.lang, 'hours_descs') as List,
    );
    final freeOpts = List<String>.from(
      RS.get(widget.lang, 'free_opts') as List,
    );
    final freeIcons = List<String>.from(
      RS.get(widget.lang, 'free_icons') as List,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: 'assets/icons/ic_header_schedule.png',
            title: t('sched_heading'),
            sub: t('sched_sub'),
          ),
          const SizedBox(height: 28),
          _CardBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BlockTitle(t('days_heading')),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final isSelected = _workDays.contains(i);
                    final isWeekend = i >= 5;
                    return _DayCircle(
                      label: days[i],
                      isSelected: isSelected,
                      isWeekend: isWeekend,
                      onTap: () => setState(() {
                        isSelected ? _workDays.remove(i) : _workDays.add(i);
                      }),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                _SelectedDaysIndicator(
                  count: _workDays.length,
                  lang: widget.lang,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _CardBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BlockTitle(t('hours_heading')),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(3, (i) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 8.0 : 0),
                        child: _HourOptionCard(
                          icon: hoursIcons[i],
                          label: hoursOpts[i],
                          desc: hoursDesc[i],
                          isSelected: _workHoursIndex == i,
                          onTap: () => setState(() => _workHoursIndex = i),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _CardBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BlockTitle(t('free_heading')),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(3, (i) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 8.0 : 0),
                        child: _FreeTimeChip(
                          icon: freeIcons[i],
                          label: freeOpts[i],
                          isSelected: _freeHoursIndex == i,
                          onTap: () => setState(() => _freeHoursIndex = i),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _VitaPlanPreview(
            lang: widget.lang,
            workDayCount: _workDays.length,
            workHoursLabel: hoursOpts[_workHoursIndex],
            freeHoursLabel: freeOpts[_freeHoursIndex],
            bounceAnim: _robotBounce,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final isLast = _currentStep == _totalSteps - 1;
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: _GradientButton(
        label: isLast ? t('btn_complete') : t('btn_next'),
        icon: isLast ? '🚀' : '→',
        onTap: _nextStep,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// ROBOT KARSILAMA
// ──────────────────────────────────────────────────────────────
class _RobotGreeting extends StatelessWidget {
  final String lang;
  final Animation<double> bounceAnim;
  final String firstName;

  const _RobotGreeting({
    required this.lang,
    required this.bounceAnim,
    required this.firstName,
  });

  @override
  Widget build(BuildContext context) {
    final greeting = RS.get(lang, 'robot_greeting').toString();
    final name = firstName.isNotEmpty ? firstName : '';
    final fullGreeting = name.isNotEmpty
        ? '${lang == 'tr' ? 'Merhaba $name!' : 'Hey $name!'}\n${greeting.substring(greeting.indexOf('\n') + 1)}'
        : greeting;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedBuilder(
          animation: bounceAnim,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, bounceAnim.value),
            child: child,
          ),
          child: const _RobotAvatar(),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.accent, AppColors.accent2],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      RS.get(lang, 'robot_name').toString(),
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1C1209),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const _PulseDot(),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardLight,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(color: AppColors.border, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.06),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Text(
                  fullGreeting,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    height: 1.6,
                    color: AppColors.textLight.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RobotAvatar extends StatelessWidget {
  const _RobotAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, AppColors.accent2],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Image.asset('assets/icons/ic_header_star.png', width: 32, height: 32),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.accent.withValues(alpha: 0.4 + 0.6 * _ctrl.value),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// HEDEF CHIP
// ──────────────────────────────────────────────────────────────
class _GoalChip extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0x33F9D892), Color(0x22E3738C)],
                )
              : null,
          color: isSelected ? null : AppColors.card,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Image.asset(icon, width: 32, height: 32),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected ? AppColors.accent : AppColors.textLight,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accent,
                size: 14,
              ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// GUN DAIRESI
// ──────────────────────────────────────────────────────────────
class _DayCircle extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isWeekend;
  final VoidCallback onTap;

  const _DayCircle({
    required this.label,
    required this.isSelected,
    required this.isWeekend,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 38,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.accent, AppColors.accent2],
                )
              : null,
          color: isSelected ? null : AppColors.bg,
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : isWeekend
                ? AppColors.gold.withValues(alpha: 0.25)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? const Color(0xFF1C1209)
                    : isWeekend
                    ? AppColors.gold.withValues(alpha: 0.8)
                    : AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF1C1209).withValues(alpha: 0.5)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedDaysIndicator extends StatelessWidget {
  final int count;
  final String lang;
  const _SelectedDaysIndicator({required this.count, required this.lang});

  @override
  Widget build(BuildContext context) {
    final text = lang == 'tr'
        ? '$count gün seçildi'
        : '$count day${count != 1 ? 's' : ''} selected';
    return Row(
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          color: AppColors.accent,
          size: 13,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.nunito(
            fontSize: 12,
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// SAAT SECIM KARTI
// ──────────────────────────────────────────────────────────────
class _HourOptionCard extends StatelessWidget {
  final String icon;
  final String label;
  final String desc;
  final bool isSelected;
  final VoidCallback onTap;

  const _HourOptionCard({
    required this.icon,
    required this.label,
    required this.desc,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x44F9D892), Color(0x33E3738C)],
                )
              : null,
          color: isSelected ? null : AppColors.bg,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.18),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Image.asset(icon, width: 58, height: 58),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.accent : AppColors.textLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(fontSize: 9, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// BOSLUK ZAMANI CHIPI
// ──────────────────────────────────────────────────────────────
class _FreeTimeChip extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FreeTimeChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 62,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0x33F9D892), Color(0x22E3738C)],
                )
              : null,
          color: isSelected ? null : AppColors.bg,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(icon, width: 40, height: 40),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.accent : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// PROLIFE AI PLAN ONIZLEMESI
// ──────────────────────────────────────────────────────────────
class _VitaPlanPreview extends StatelessWidget {
  final String lang;
  final int workDayCount;
  final String workHoursLabel;
  final String freeHoursLabel;
  final Animation<double> bounceAnim;

  const _VitaPlanPreview({
    required this.lang,
    required this.workDayCount,
    required this.workHoursLabel,
    required this.freeHoursLabel,
    required this.bounceAnim,
  });

  @override
  Widget build(BuildContext context) {
    final msg = lang == 'tr'
        ? 'Haftada $workDayCount gün, $workHoursLabel çalışıyorsun ve kendine $freeHoursLabel ayırabiliyorsun. Bunu baz alarak sana mükemmel bir plan hazırlayacağım! ✨'
        : "You work $workDayCount days/week for $workHoursLabel and can dedicate $freeHoursLabel to yourself. I'll build you the perfect plan based on this! ✨";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent.withValues(alpha: 0.10),
            AppColors.accent2.withValues(alpha: 0.06),
          ],
        ),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: bounceAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, bounceAnim.value * 0.5),
              child: child,
            ),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.accent2],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  'assets/icons/ic_header_star.png',
                  width: 22,
                  height: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang == 'tr' ? 'Prolife AI diyor ki:' : 'Prolife AI says:',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  msg,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    height: 1.55,
                    color: AppColors.textLight.withValues(alpha: 0.85),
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

// ──────────────────────────────────────────────────────────────
// YARDIMCI KUCUK BILESENLERI
// ──────────────────────────────────────────────────────────────
class _CardBlock extends StatelessWidget {
  final Widget child;
  const _CardBlock({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: child,
    );
  }
}

class _BlockTitle extends StatelessWidget {
  final String text;
  const _BlockTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textLight,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String icon;
  final String title;
  final String sub;
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.accent2],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.3),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: icon.startsWith('assets/')
                ? Image.asset(icon, width: 36, height: 36)
                : Text(icon, style: const TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: GoogleFonts.nunito(
                  fontSize: 12.5,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String icon, label;
  final bool isSelected;
  final VoidCallback onTap;
  const _GenderChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0x44F9D892), Color(0x33E3738C)],
                  )
                : null,
            color: isSelected ? null : AppColors.bg,
            border: Border.all(
              color: isSelected ? AppColors.accent : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Image.asset(icon, width: 40, height: 40),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.accent : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhysicalInput extends StatelessWidget {
  final String icon, label, hint;
  final TextEditingController controller;
  final TextInputType type;
  const _PhysicalInput({
    required this.icon,
    required this.label,
    required this.hint,
    required this.controller,
    this.type = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(icon, width: 32, height: 32),
            const SizedBox(width: 8),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: type,
          style: GoogleFonts.nunito(fontSize: 15, color: AppColors.textLight),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.nunito(fontSize: 14, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.bg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final Color color;
  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// GRADYAN BUTON
// ──────────────────────────────────────────────────────────────
class _GradientButton extends StatefulWidget {
  final String label;
  final String icon;
  final VoidCallback onTap;
  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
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
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.accent2],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(
                  alpha: _pressed ? 0.2 : 0.35,
                ),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1C1209),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
