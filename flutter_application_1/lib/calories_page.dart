// ─────────────────────────────────────────────────────────────────────────────
// calories_page.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_application_1/services/meal_service.dart';

// ── Lokal Renk Paleti (Diğer sayfalarla uyumlu)
class _C {
  static const accent = Color(0xFFF9D892); // marzipan
  static const accent2 = Color(0xFFE3738C); // lilium
  static const willow = Color(0xFFBFCC6B); // willow
  static const muted = Color(0xFF90908E);
  static const textLight = Color(0xFFF5EDD8);
  static const cardBorder = Color(0x55FFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
// ANA SAYFA WIDGET'I
// ─────────────────────────────────────────────────────────────────────────────
class CaloriesPage extends StatefulWidget {
  const CaloriesPage({super.key});

  @override
  State<CaloriesPage> createState() => _CaloriesPageState();
}

class _CaloriesPageState extends State<CaloriesPage> {
  final MealService _mealService = MealService();
  final ImagePicker _imagePicker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();

  List<Map<String, dynamic>> _savedMeals = [];
  bool _isLoading = false;
  String? _dailyAdvice;
  bool _isAdviceLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMeals();
    _mealService.cleanupOldPhotos();
  }

  Future<void> _loadMeals() async {
    try {
      final meals = await _mealService.fetchRecentMeals();
      if (mounted) {
        setState(() => _savedMeals = meals);
      }
      _fetchDailyAdvice();
    } catch (e) {
      debugPrint('Öğün yükleme hatası: $e');
    }
  }

  Future<void> _fetchDailyAdvice() async {
    if (_isAdviceLoading) return;
    setState(() => _isAdviceLoading = true);
    try {
      final advice = await _mealService.getDailyAdvice();
      if (mounted) setState(() => _dailyAdvice = advice);
    } catch (e) {
      debugPrint('Tavsiye çekme hatası: $e');
    } finally {
      if (mounted) setState(() => _isAdviceLoading = false);
    }
  }

  // ── Fotoğraf Çek: Kamera / Galeri Seçim Menüsü
  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Fotoğraf Kaynağı',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _C.textLight,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SourceButton(
                        icon: Icons.camera_alt_rounded,
                        label: 'Kamera',
                        color: _C.accent2,
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(ImageSource.camera);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _SourceButton(
                        icon: Icons.photo_library_rounded,
                        label: 'Galeri',
                        color: _C.willow,
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(ImageSource.gallery);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      final imageFile = File(picked.path);
      _showAnalyzingDialog();

      final analysis = await _mealService.analyzeMeal(imageFile: imageFile);
      if (mounted) Navigator.pop(context); // Analyzing dialog kapat

      if (mounted) {
        _showAIAnalysisDialog(
          analysis: analysis,
          imageFile: imageFile,
          inputMethod: 'photo',
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Analyzing dialog kapat
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Analiz hatası: ${e.toString().replaceAll('Exception: ', '')}',
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // ── Sesli Anlat
  void _startVoiceInput() async {
    bool available = await _speech.initialize(
      onStatus: (status) => debugPrint('STT Status: $status'),
      onError: (error) => debugPrint('STT Error: $error'),
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ses tanıma kullanılamıyor',
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    }

    _showVoiceDialog();
  }

  void _showVoiceDialog() {
    String recognizedText = '';
    bool isListening = false;
    final pageContext = context; // State'in context'ini yakala

    showDialog(
      context: pageContext,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          void startListening() {
            _speech.listen(
              onResult: (result) {
                setDialogState(() {
                  recognizedText = result.recognizedWords;
                });
              },
              localeId: 'tr_TR',
              listenMode: stt.ListenMode.dictation,
            );
            setDialogState(() => isListening = true);
          }

          void stopListening() {
            _speech.stop();
            setDialogState(() => isListening = false);
          }

          return Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(dialogContext).size.width * 0.85,
                margin: const EdgeInsets.all(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isListening ? Icons.mic : Icons.mic_none,
                            color: isListening ? _C.willow : _C.muted,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isListening ? 'Dinleniyor...' : 'Mikrofona Basın',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _C.textLight,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            constraints: const BoxConstraints(minHeight: 80),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              recognizedText.isEmpty
                                  ? '"Bir tabak makarna yanında ayran içtim"'
                                  : recognizedText,
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: recognizedText.isEmpty
                                    ? _C.muted
                                    : _C.textLight,
                                fontStyle: recognizedText.isEmpty
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Mikrofon Butonu
                              GestureDetector(
                                onTap: isListening
                                    ? stopListening
                                    : startListening,
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isListening
                                          ? [Colors.redAccent, Colors.red]
                                          : [
                                              _C.willow,
                                              const Color(0xFF8FA03E),
                                            ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            (isListening
                                                    ? Colors.redAccent
                                                    : _C.willow)
                                                .withValues(alpha: 0.4),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    isListening ? Icons.stop : Icons.mic,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  _speech.stop();
                                  Navigator.pop(ctx);
                                },
                                child: Text(
                                  'İptal',
                                  style: GoogleFonts.nunito(
                                    color: _C.muted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: recognizedText.isEmpty
                                    ? null
                                    : () async {
                                        _speech.stop();
                                        Navigator.pop(ctx);
                                        _showAnalyzingDialog();

                                        try {
                                          final analysis = await _mealService
                                              .analyzeMeal(
                                                description: recognizedText,
                                              );
                                          if (mounted) Navigator.pop(pageContext);

                                          if (mounted) {
                                            _showAIAnalysisDialog(
                                              analysis: analysis,
                                              inputMethod: 'voice',
                                            );
                                          }
                                        } catch (e) {
                                          if (mounted) Navigator.pop(pageContext);
                                          if (mounted) {
                                            ScaffoldMessenger.of(
                                              pageContext,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Analiz hatası: $e',
                                                  style: GoogleFonts.nunito(),
                                                ),
                                                backgroundColor:
                                                    Colors.redAccent,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: recognizedText.isEmpty
                                          ? [_C.muted, _C.muted]
                                          : [
                                              _C.willow,
                                              const Color(0xFF8FA03E),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    'Analiz Et',
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Analiz Yükleniyor Dialog
  void _showAnalyzingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: _C.accent,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'AI Analiz Ediyor...',
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Besin değerleri hesaplanıyor',
                      style: GoogleFonts.nunito(fontSize: 12, color: _C.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── AI Analiz Sonuç Popup'ı (Gerçek Verilerle)
  void _showAIAnalysisDialog({
    required Map<String, dynamic> analysis,
    File? imageFile,
    required String inputMethod,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            margin: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Resim Alanı
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (imageFile != null)
                              Image.file(
                                imageFile,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 180,
                              )
                            else
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.restaurant_menu,
                                    color: _C.accent,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    analysis['meal_name'] ?? '',
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _C.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _C.accent.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'AI Analizi Tamamlandı',
                                  style: GoogleFonts.nunito(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // İçerik ve Değerler
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tahmini İçerik',
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                color: _C.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              analysis['meal_name'] ?? 'Bilinmeyen Öğün',
                              style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: _C.textLight,
                              ),
                            ),
                            if (analysis['description'] != null &&
                                (analysis['description'] as String)
                                    .isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                analysis['description'],
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  color: _C.muted,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 20),

                            // Makro Değerler
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _MacroItem(
                                  label: 'Kalori',
                                  value: '${analysis['calories'] ?? 0}',
                                  unit: 'kcal',
                                  color: _C.accent,
                                ),
                                _MacroItem(
                                  label: 'Protein',
                                  value: '${analysis['protein_g'] ?? 0}',
                                  unit: 'g',
                                  color: _C.accent2,
                                ),
                                _MacroItem(
                                  label: 'Karbon.',
                                  value: '${analysis['carbs_g'] ?? 0}',
                                  unit: 'g',
                                  color: _C.willow,
                                ),
                                _MacroItem(
                                  label: 'Yağ',
                                  value: '${analysis['fat_g'] ?? 0}',
                                  unit: 'g',
                                  color: Colors.orangeAccent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Alt Kısım: Kapat ve Kaydet
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                'İptal',
                                style: GoogleFonts.nunito(
                                  color: _C.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _isLoading
                                  ? null
                                  : () async {
                                      setState(() => _isLoading = true);
                                      try {
                                        String? localPath;
                                        if (imageFile != null) {
                                          localPath = await _mealService
                                              .saveImageLocally(imageFile);
                                        }

                                        await _mealService.saveMeal(
                                          analysis: analysis,
                                          mealType: _guessMealType(),
                                          inputMethod: inputMethod,
                                          localImagePath: localPath,
                                        );

                                        await _loadMeals();

                                        if (mounted) Navigator.pop(ctx);
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Öğün günlüğe kaydedildi 🍱',
                                                style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              backgroundColor: _C.willow,
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Kaydetme hatası: $e',
                                                style: GoogleFonts.nunito(),
                                              ),
                                              backgroundColor: Colors.redAccent,
                                            ),
                                          );
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isLoading = false);
                                        }
                                      }
                                    },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_C.accent, Color(0xFFD6B26A)],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _C.accent.withValues(alpha: 0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.bookmark_rounded,
                                      color: Colors.black,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Günlüğe Kaydet',
                                      style: GoogleFonts.nunito(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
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
          ),
        ),
      ),
    );
  }

  String _guessMealType() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'breakfast';
    if (hour < 15) return 'lunch';
    if (hour < 20) return 'dinner';
    return 'snack';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/calories_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          Container(color: const Color(0xFF0A0E17).withValues(alpha: 0.75)),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                SliverToBoxAdapter(child: _buildAIFeedbackCard()),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(child: _buildInputSection()),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Öğün Günlüğün',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(child: _buildGallery()),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Calories',
            style: GoogleFonts.nunito(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: _C.textLight,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _C.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _C.accent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _C.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'AI Aktif',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _C.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIFeedbackCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _FrostCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/icons/ic_header_star.png',
                  width: 32,
                  height: 32,
                ),
                const SizedBox(width: 10),
                Text(
                  'Prolife AI Tavsiyesi',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _C.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _isAdviceLoading
                ? Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _C.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'AI verilerini analiz ediyor...',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: _C.muted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  )
                : Text(
                    _dailyAdvice ?? 'Tavsiye yüklenemedi. Yeni bir öğün eklemeyi dene!',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: _C.textLight,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _showImageSourcePicker,
              child: _FrostCard(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.camera_alt_rounded,
                      color: _C.accent2,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Fotoğraf\nÇek',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: _startVoiceInput,
              child: _FrostCard(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Icon(Icons.mic_rounded, color: _C.willow, size: 32),
                    const SizedBox(height: 12),
                    Text(
                      'Sesli\nAnlat',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _C.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGallery() {
    if (_savedMeals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'Henüz bir öğün kaydetmedin.\nİlk tabağını AI ile analiz et!',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(fontSize: 13, color: _C.muted),
          ),
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _savedMeals.length,
        itemBuilder: (ctx, i) {
          final meal = _savedMeals[i];
          final imagePath = meal['image_url'] as String? ?? '';
          final mealName = meal['meal_name'] ?? 'Öğün';
          final kcal = (meal['total_calories'] as num?)?.toInt() ?? 0;
          final time = (meal['created_at'] as String?)?.substring(11, 16) ?? '';

          // meal_nutrition çek
          final nutritionList = meal['meal_nutrition'] as List?;
          final nutrition = nutritionList != null && nutritionList.isNotEmpty
              ? nutritionList[0]
              : null;
          final protein = (nutrition?['protein_g'] as num?)?.toInt() ?? 0;

          return Container(
            width: 160,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: _FrostCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.05),
                      child:
                          imagePath.isNotEmpty && File(imagePath).existsSync()
                          ? Image.file(File(imagePath), fit: BoxFit.cover)
                          : Center(
                              child: Icon(
                                Icons.restaurant_menu,
                                color: _C.accent.withValues(alpha: 0.4),
                                size: 36,
                              ),
                            ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            mealName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _C.textLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$kcal kcal',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _C.accent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$time • ${protein}g Protein',
                            style: GoogleFonts.nunito(
                              fontSize: 9,
                              color: _C.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Kaynak Seçim Butonu (Kamera / Galeri)
class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _FrostCard(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _C.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  const _MacroItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          unit,
          style: GoogleFonts.nunito(
            fontSize: 10,
            color: color.withValues(alpha: 0.7),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: GoogleFonts.nunito(fontSize: 10, color: _C.muted)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// BUZLU CAM KART BİLEŞENİ
// ─────────────────────────────────────────────
class _FrostCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const _FrostCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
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
    );
  }
}
