import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'registration_steps.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw Exception(
      'SUPABASE_URL veya SUPABASE_ANON_KEY .env dosyasında bulunamadı.',
    );
  }

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProlifeApp());
}

// ─────────────────────────────────────────────
// THEME COLORS
// ─────────────────────────────────────────────
class AppColors {
  static const bg = Color(0xFF1C1209);
  static const surface = Color(0xFF251A0F);
  static const card = Color(0xFF2E2114);
  static const accent = Color(0xFFF9D892); // marzipan
  static const accent2 = Color(0xFFE3738C); // lilium
  static const accent3 = Color.fromARGB(255, 205, 222, 91); // willow
  static const textLight = Color(0xFFF5EDD8);
  static const muted = Color.fromARGB(255, 128, 128, 127); // star dust
  static const border = Color(0x33F9D892);
  static const glow = Color(0x44F9D892);
}

// ─────────────────────────────────────────────
// LOCALISATION
// ─────────────────────────────────────────────
class AppStrings {
  static const Map<String, Map<String, String>> _data = {
    'tr': {
      'tagline': 'Yapay Zeka Destekli',
      'headline': 'Sağlık\nKoçun',
      'subtitle':
          'Fizyolojik verilerini analiz ederek sana özel, sürekli güncellenen bir yaşam planı oluşturuyoruz.',
      'stat1_val': '98%',
      'stat1_lbl': 'Verimlilik',
      'stat2_val': '24/7',
      'stat2_lbl': 'Canlı Takip',
      'stat3_val': 'AI',
      'stat3_lbl': 'Odaklı',
      'btn_start': 'Başlamak İstiyorum',
      'btn_login': 'Giriş Yap',
      // Login sheet
      'login_title': 'Hoş Geldin',
      'login_sub': 'Hesabına giriş yap',
      'email_lbl': 'E-Posta',
      'email_hint': 'ornek@email.com',
      'pass_lbl': 'Şifre',
      'pass_hint': '••••••••',
      'forgot': 'Şifreni mi unuttun?',
      'submit_login': 'Giriş Yap',
      'or': 'veya',
      'google': 'Google ile Devam Et',
      'apple': 'Apple ile Devam Et',
      'no_account': 'Hesabın yok mu? ',
      'register_link': 'Kayıt Ol',
      // Register sheet
      'reg_title': 'Hesap Oluştur',
      'reg_sub': 'Sağlık yolculuğuna başla',
      'name_lbl': 'Ad Soyad',
      'name_hint': 'Adın ve soyadın',
      'submit_reg': 'Kayıt Ol',
      'have_account': 'Zaten hesabın var mı? ',
      'login_link': 'Giriş Yap',
    },
    'en': {
      'tagline': 'AI-Powered',
      'headline': 'Your Health\nCoach',
      'subtitle':
          'We analyze your physiological data to create a personalized, continuously updated life plan just for you.',
      'stat1_val': '98%',
      'stat1_lbl': 'Efficiency',
      'stat2_val': '24/7',
      'stat2_lbl': 'Live Tracking',
      'stat3_val': 'AI',
      'stat3_lbl': 'Centric',
      'btn_start': 'Get Started',
      'btn_login': 'Log In',
      // Login sheet
      'login_title': 'Welcome Back',
      'login_sub': 'Sign in to your account',
      'email_lbl': 'Email',
      'email_hint': 'example@email.com',
      'pass_lbl': 'Password',
      'pass_hint': '••••••••',
      'forgot': 'Forgot your password?',
      'submit_login': 'Log In',
      'or': 'or',
      'google': 'Continue with Google',
      'apple': 'Continue with Apple',
      'no_account': "Don't have an account? ",
      'register_link': 'Sign Up',
      // Register sheet
      'reg_title': 'Create Account',
      'reg_sub': 'Start your health journey',
      'name_lbl': 'Full Name',
      'name_hint': 'Your full name',
      'submit_reg': 'Create Account',
      'have_account': 'Already have an account? ',
      'login_link': 'Log In',
    },
  };

  static String get(String lang, String key) => _data[lang]?[key] ?? '';
}

// ─────────────────────────────────────────────
// ROOT APP
// ─────────────────────────────────────────────
class ProlifeApp extends StatelessWidget {
  const ProlifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prolife',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(primary: AppColors.accent),
        textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
      ),
      home: Supabase.instance.client.auth.currentSession != null
          ? const HomeScreen()
          : const OnboardingScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// ONBOARDING SCREEN
// ─────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  String _lang = 'tr';
  bool _langMenuOpen = false;

  late AnimationController _pulseCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _fadeCtrl;

  late Animation<double> _pulseAnim;
  late Animation<double> _floatAnim;
  late Animation<double> _fadeAnim;

  String t(String key) => AppStrings.get(_lang, key);

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _pulseAnim = Tween<double>(
      begin: 0.85,
      end: 1.35,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut));

    _floatAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _floatCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _setLang(String lang) {
    setState(() {
      _lang = lang;
      _langMenuOpen = false;
    });
  }

  void _showLoginSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AuthSheet(
        initialLang: _lang,
        isLogin: true,
        onRegisterSuccess: _goToSteps,
        onLoginSuccess: _goToHome,
      ),
    );
  }

  void _showRegisterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AuthSheet(
        initialLang: _lang,
        isLogin: false,
        onRegisterSuccess: _goToSteps,
        onLoginSuccess: _goToHome,
      ),
    );
  }

  void _goToSteps(String name) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) =>
            RegistrationStepsScreen(lang: _lang, firstName: name),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _langMenuOpen = false),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Stack(
          children: [
            // ── Background gradient orbs ──
            _buildOrbBackground(),

            // ── Main content ──
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              _buildHeader(),
                              Expanded(child: _buildHero()),
                              _buildBottomButtons(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Ambient orb background ──
  Widget _buildOrbBackground() {
    return Stack(
      children: [
        Positioned(
          top: -80,
          left: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 120,
          right: -50,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent2.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 360,
          left: 80,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF5C842).withValues(alpha: 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Header row ──
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Text(
            'Prolife',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.accent,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero section ──
  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pulse icon
          AnimatedBuilder(
            animation: Listenable.merge([_pulseCtrl, _floatCtrl]),
            builder: (_, _) => Transform.translate(
              offset: Offset(0, _floatAnim.value),
              child: SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulse ring
                    Opacity(
                      opacity: (1 - _pulseCtrl.value).clamp(0, 1),
                      child: Transform.scale(
                        scale: _pulseAnim.value,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Inner circle
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.accent.withValues(alpha: 0.18),
                            AppColors.accent2.withValues(alpha: 0.12),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.2),
                            blurRadius: 40,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    // Heart icon
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.accent, AppColors.accent2],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.45),
                            blurRadius: 28,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/ic_goal_heart_2.png',
                          width: 65,
                          height: 65,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Tagline
          Text(
            t('tagline'),
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: AppColors.accent,
            ),
          ),

          const SizedBox(height: 12),

          // Headline
          Text(
            t('headline'),
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              height: 1.08,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [AppColors.textLight, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(const Rect.fromLTWH(0, 0, 300, 80)),
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            t('subtitle'),
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              height: 1.65,
              color: AppColors.muted,
            ),
          ),

          const SizedBox(height: 32),

          // Stats row
          _buildStatsRow(),
        ],
      ),
    );
  }

  // ── Stats ──
  Widget _buildStatsRow() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
        color: AppColors.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            _StatCell(value: t('stat1_val'), label: t('stat1_lbl')),
            Container(width: 1, height: 54, color: AppColors.border),
            _StatCell(value: t('stat2_val'), label: t('stat2_lbl')),
            Container(width: 1, height: 54, color: AppColors.border),
            _StatCell(value: t('stat3_val'), label: t('stat3_lbl')),
          ],
        ),
      ),
    );
  }

  // ── Bottom buttons ──
  Widget _buildBottomButtons() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        children: [
          // Start / Register button
          _GradientButton(
            label: t('btn_start'),
            icon: '✦',
            onTap: _showRegisterSheet,
          ),
          const SizedBox(height: 12),
          // Login button
          _OutlineButton(label: t('btn_login'), onTap: _showLoginSheet),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LANGUAGE BUTTON
// ─────────────────────────────────────────────
class _LangButton extends StatelessWidget {
  final String lang;
  final VoidCallback onTap;
  const _LangButton({required this.lang, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.glow.withValues(alpha: 0.3),
              blurRadius: 10,
            ),
          ],
        ),
        child: Center(child: FlagWidget(lang: lang, width: 32, height: 20)),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LANGUAGE DROPDOWN
// ─────────────────────────────────────────────
class _LangDropdown extends StatelessWidget {
  final String currentLang;
  final ValueChanged<String> onSelect;
  const _LangDropdown({required this.currentLang, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangOption(
            lang: 'tr',
            label: 'Türkçe',
            isActive: currentLang == 'tr',
            onTap: () => onSelect('tr'),
          ),
          Divider(height: 1, color: AppColors.border),
          _LangOption(
            lang: 'en',
            label: 'English',
            isActive: currentLang == 'en',
            onTap: () => onSelect('en'),
          ),
        ],
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  final String lang;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _LangOption({
    required this.lang,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.accent.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: lang == 'tr'
              ? const BorderRadius.vertical(top: Radius.circular(14))
              : const BorderRadius.vertical(bottom: Radius.circular(14)),
        ),
        child: Row(
          children: [
            FlagWidget(lang: lang, width: 24, height: 16),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive ? AppColors.accent : AppColors.textLight,
              ),
            ),
            const Spacer(),
            if (isActive)
              const Icon(Icons.check, size: 14, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FLAG WIDGET (Custom Painted)
// ─────────────────────────────────────────────
class FlagWidget extends StatelessWidget {
  final String lang;
  final double width;
  final double height;
  const FlagWidget({
    super.key,
    required this.lang,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: lang == 'tr' ? _TurkishFlagPainter() : _UKFlagPainter(),
        ),
      ),
    );
  }
}

class _TurkishFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFE30A17);
    canvas.drawRect(Offset.zero & size, red);

    final white = Paint()..color = Colors.white;
    final cx = size.width * 0.38;
    final cy = size.height * 0.5;
    final r = size.height * 0.30;
    canvas.drawCircle(Offset(cx, cy), r, white);

    final redCircle = Paint()..color = const Color(0xFFE30A17);
    canvas.drawCircle(Offset(cx + r * 0.30, cy), r * 0.78, redCircle);

    // Star
    final starPaint = Paint()..color = Colors.white;
    final starPath = _starPath(
      Offset(cx + r * 1.05, cy),
      r * 0.38,
      r * 0.16,
      5,
      -math.pi / 2,
    );
    canvas.drawPath(starPath, starPaint);
  }

  Path _starPath(
    Offset center,
    double outer,
    double inner,
    int points,
    double startAngle,
  ) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = startAngle + (i * math.pi / points);
      final radius = i.isEven ? outer : inner;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(_) => false;
}

class _UKFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Blue background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF012169),
    );

    final whitePaint = Paint()..color = Colors.white;
    final redPaint = Paint()..color = const Color(0xFFC8102E);

    // White diagonals (St. Andrew's cross)
    final diagPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = h * 0.34
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(Offset.zero, Offset(w, h), diagPaint);
    canvas.drawLine(Offset(w, 0), Offset(0, h), diagPaint);

    // Red diagonals
    final redDiag = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = h * 0.22
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(Offset.zero, Offset(w, h), redDiag);
    canvas.drawLine(Offset(w, 0), Offset(0, h), redDiag);

    // White cross (St. George)
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h * 0.34),
      whitePaint,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.24, height: h),
      whitePaint,
    );

    // Red cross (St. George)
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h * 0.22),
      redPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.15, height: h),
      redPaint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────
// STAT CELL
// ─────────────────────────────────────────────
class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 10,
                color: AppColors.muted,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// GRADIENT BUTTON
// ─────────────────────────────────────────────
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
                  alpha: _pressed ? 0.25 : 0.38,
                ),
                blurRadius: 28,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.icon, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF04130D),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// OUTLINE BUTTON
// ─────────────────────────────────────────────
class _OutlineButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineButton({required this.label, required this.onTap});

  @override
  State<_OutlineButton> createState() => _OutlineButtonState();
}

class _OutlineButtonState extends State<_OutlineButton> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: _pressed
                ? AppColors.accent.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _pressed
                  ? AppColors.accent.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '→',
                style: TextStyle(color: AppColors.textLight, fontSize: 16),
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AUTH BOTTOM SHEET  (Login + Register)
// ─────────────────────────────────────────────
class _AuthSheet extends StatefulWidget {
  final String initialLang;
  final bool isLogin;
  final Function(String firstName) onRegisterSuccess;
  final VoidCallback onLoginSuccess;
  const _AuthSheet({
    required this.initialLang,
    required this.isLogin,
    required this.onRegisterSuccess,
    required this.onLoginSuccess,
  });

  @override
  State<_AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<_AuthSheet> {
  late bool _isLogin;
  late String _lang;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;

  String t(String key) => AppStrings.get(_lang, key);

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
    _lang = widget.initialLang;
  }

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottom),
      duration: const Duration(milliseconds: 200),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 36),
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
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              Text(
                _isLogin ? t('login_title') : t('reg_title'),
                style: GoogleFonts.nunito(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isLogin ? t('login_sub') : t('reg_sub'),
                style: GoogleFonts.nunito(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 8),

              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.redAccent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: GoogleFonts.nunito(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Name field (register only)
              if (!_isLogin) ...[
                _InputField(
                  label: t('name_lbl'),
                  hint: t('name_hint'),
                  controller: _nameCtrl,
                  keyboardType: TextInputType.name,
                ),
                const SizedBox(height: 16),
              ],

              // Email
              _InputField(
                label: t('email_lbl'),
                hint: t('email_hint'),
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Password
              _InputField(
                label: t('pass_lbl'),
                hint: t('pass_hint'),
                controller: _passCtrl,
                isPassword: true,
                obscure: _obscurePass,
                onToggleObscure: () =>
                    setState(() => _obscurePass = !_obscurePass),
              ),

              // Forgot password (login only)
              if (_isLogin) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {},
                    child: Text(
                      t('forgot'),
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Submit button
              _GradientButton(
                label: _isLogin ? t('submit_login') : t('submit_reg'),
                icon: _isLogin ? '→' : '✦',
                onTap: _handleSubmit,
              ),

              const SizedBox(height: 20),

              // Or divider
              Row(
                children: [
                  Expanded(child: Divider(color: AppColors.border, height: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      t('or'),
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: AppColors.border, height: 1)),
                ],
              ),

              const SizedBox(height: 18),

              // Social buttons
              Row(
                children: [
                  Expanded(
                    child: _SocialButton(
                      label: t('google'),
                      svgAsset: 'assets/icons/ic_google.svg',
                      onTap: _handleGoogleSignIn,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Switch to login/register
              Center(
                child: GestureDetector(
                  onTap: () => setState(() => _isLogin = !_isLogin),
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                      children: [
                        TextSpan(
                          text: _isLogin ? t('no_account') : t('have_account'),
                        ),
                        TextSpan(
                          text: _isLogin ? t('register_link') : t('login_link'),
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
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

  void _handleSubmit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty || (!_isLogin && name.isEmpty)) {
      setState(() {
        _errorMessage = _lang == 'tr'
            ? 'Lütfen tüm alanları doldurun.'
            : 'Please fill in all fields.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    try {
      if (_isLogin) {
        await _authService.signInWithEmail(email: email, password: pass);
        Navigator.pop(context);
        widget.onLoginSuccess();
      } else {
        final nameParts = name.split(' ');
        final firstName = nameParts.first;
        final lastName = nameParts.length > 1
            ? nameParts.sublist(1).join(' ')
            : '';

        await _authService.signUpWithEmail(
          email: email,
          password: pass,
          firstName: firstName,
          lastName: lastName,
        );

        Navigator.pop(context);
        widget.onRegisterSuccess(firstName);
      }
    } catch (e) {
      setState(() {
        String errString = e.toString().toLowerCase();
        String msg = '';

        if (errString.contains('password should be at least 6 characters') ||
            errString.contains('weak_password')) {
          msg = _lang == 'tr'
              ? 'Şifreniz güvenli değil. Lütfen en az 6 karakterli bir şifre belirleyin.'
              : 'Password is too short. Please use at least 6 characters.';
        } else if (errString.contains('invalid format') ||
            errString.contains('invalid email') ||
            errString.contains('unable to validate email')) {
          msg = _lang == 'tr'
              ? 'E-posta biçimi uygun değil. Lütfen geçerli bir e-posta girin.'
              : 'Invalid email format. Please enter a valid email.';
        } else if (errString.contains('invalid login credentials')) {
          msg = _lang == 'tr'
              ? 'Girdiğiniz e-posta veya şifre yanlış.'
              : 'Invalid email or password.';
        } else if (errString.contains('already registered') ||
            errString.contains('already in use')) {
          msg = _lang == 'tr'
              ? 'Bu e-posta adresi ile zaten bir hesap oluşturulmuş.'
              : 'An account already exists with this email.';
        } else {
          final errText = e
              .toString()
              .replaceAll('Exception: ', '')
              .replaceAll('AuthApiException(message: ', '')
              .split(',')
              .first
              .replaceAll(')', '');
          msg = _lang == 'tr'
              ? 'İşlem başarısız: $errText'
              : 'Operation failed: $errText';
        }

        _errorMessage = msg;
      });
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      await _authService.signInWithGoogle();

      // Google ile girişte kayıtlı mı diye anlamanın yolları vardır.
      // Eğer yeni kayıt ise onRegisterSuccess, değilse onLoginSuccess olmalı ama
      // _authService'deki existingProfile kontrolü bunu arka planda ayarlıyor.
      // Basitçe giriş başarılı varsayalım:
      Navigator.pop(context);
      widget.onLoginSuccess();
    } catch (e) {
      setState(() {
        _errorMessage = _lang == 'tr'
            ? 'Google ile giriş yapılamadı: ${e.toString().replaceAll('Exception: ', '')}'
            : 'Google sign-in failed: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }
}

// ─────────────────────────────────────────────
// INPUT FIELD WIDGET
// ─────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  const _InputField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.obscure = false,
    this.onToggleObscure,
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
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword && obscure,
          style: GoogleFonts.nunito(fontSize: 15, color: AppColors.textLight),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.nunito(fontSize: 15, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                      size: 20,
                    ),
                    onPressed: onToggleObscure,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// SOCIAL BUTTON
// ─────────────────────────────────────────────
class _SocialButton extends StatelessWidget {
  final String label;
  final String svgAsset;
  final VoidCallback? onTap;
  const _SocialButton({
    required this.label,
    required this.svgAsset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(svgAsset, width: 20, height: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
