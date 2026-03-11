// ─────────────────────────────────────────────────────────────────────────────
// calories_page.dart
// KURULUM:
// pubspec.yaml içine arka plan görselini eklemeyi unutma:
// - assets/images/calories_bg.png
// - assets/images/dummy_food.png (Test için bir yemek görseli)
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Lokal Renk Paleti (Diğer sayfalarla uyumlu)
class _C {
  static const accent = Color(0xFFF9D892); // marzipan
  static const accent2 = Color(0xFFE3738C); // lilium
  static const willow = Color(0xFFBFCC6B); // willow
  static const muted = Color(0xFF90908E);
  static const textLight = Color(0xFFF5EDD8);
  static const cardBorder = Color(0x55FFFFFF);
}

// ── Yemek Veri Modeli (AI'a gönderilecek yapı)
class MealRecord {
  final String title;
  final String imagePath;
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;
  final String time;

  MealRecord({
    required this.title,
    required this.imagePath,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.time,
  });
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
  // Kaydedilen öğünlerin tutulduğu liste (Galeri)
  final List<MealRecord> _savedMeals = [];

  // Yapay Zeka Analiz Penceresi (Dialog)
  // Yapay Zeka Analiz Penceresi (Dialog)
  void _showAIAnalysisDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(
        alpha: 0.65,
      ), // (İsteğe bağlı) Arka planı biraz daha karartır, daha şık durur
      builder: (ctx) => _AIAnalysisPopup(
        onSave: (MealRecord record) {
          setState(() => _savedMeals.insert(0, record)); // En başa ekle
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Öğün günlüğe kaydedildi 🍱',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
              ),
              backgroundColor: _C.willow,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Arka plan görseli
          Image.asset(
            'assets/images/calories_bg.png', // Kendi arka planını buraya koy
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // ── 2. Karartma katmanı
          Container(color: const Color(0xFF0A0E17).withValues(alpha: 0.75)),

          // ── 3. İçerik
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: const SizedBox(height: 20)),

                // Yapay Zeka Haftalık Tavsiye Kartı
                SliverToBoxAdapter(child: _buildAIFeedbackCard()),
                SliverToBoxAdapter(child: const SizedBox(height: 24)),

                // Girdi Butonları (Ses ve Kamera)
                SliverToBoxAdapter(child: _buildInputSection()),
                SliverToBoxAdapter(child: const SizedBox(height: 32)),

                // Galeri Başlığı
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
                SliverToBoxAdapter(child: const SizedBox(height: 12)),

                // Kaydedilen Öğünler Galerisi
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

  // ── AI Haftalık Tavsiye Kartı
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
                const Text('✨', style: TextStyle(fontSize: 22)),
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
            Text(
              'Bu hafta genel olarak protein alımın hedefin %15 altında kalmış. Vücut geliştirme hedefin için bugünkü öğünlerine ızgara tavuk, mercimek veya fazladan 2 yumurta eklemeni öneririm. Ayrıca su tüketimin harika, böyle devam et!',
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

  // ── Sesli ve Görüntülü Girdi Alanı
  Widget _buildInputSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _showAIAnalysisDialog, // Şimdilik direkt popup'ı tetikler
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
              onTap: _showAIAnalysisDialog,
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

  // ── Öğün Galerisi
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
                      // child: Image.asset(meal.imagePath, fit: BoxFit.cover), // Gerçek resim
                      child: const Center(
                        child: Text('🍲', style: TextStyle(fontSize: 50)),
                      ), // Placeholder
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
                            meal.title,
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
                            '${meal.kcal} kcal',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _C.accent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${meal.time} • ${meal.protein}g Protein',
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

// ─────────────────────────────────────────────────────────────────────────────
// YAPAY ZEKA ANALİZ PENCERESİ (POPUP)
// ─────────────────────────────────────────────────────────────────────────────
class _AIAnalysisPopup extends StatelessWidget {
  final Function(MealRecord) onSave;

  const _AIAnalysisPopup({required this.onSave});

  @override
  Widget build(BuildContext context) {
    // Örnek AI Çıktısı (Backend'den böyle bir veri dönecek)
    final dummyRecord = MealRecord(
      title: 'Izgara Somon & Kuşkonmaz',
      imagePath: 'assets/images/dummy_food.png',
      kcal: 485,
      protein: 42,
      carbs: 12,
      fat: 28,
      time:
          '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
    );

    return Center(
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
                      // child: Image.asset(dummyRecord.imagePath, fit: BoxFit.cover), // Resim eklendiğinde aç
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Text(
                            '🐟 🥦',
                            style: TextStyle(fontSize: 60),
                          ), // Placeholder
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
                            dummyRecord.title,
                            style: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: _C.textLight,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Makro Değerler
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _MacroItem(
                                label: 'Kalori',
                                value: '${dummyRecord.kcal}',
                                unit: 'kcal',
                                color: _C.accent,
                              ),
                              _MacroItem(
                                label: 'Protein',
                                value: '${dummyRecord.protein}',
                                unit: 'g',
                                color: _C.accent2,
                              ),
                              _MacroItem(
                                label: 'Karbon.',
                                value: '${dummyRecord.carbs}',
                                unit: 'g',
                                color: _C.willow,
                              ),
                              _MacroItem(
                                label: 'Yağ',
                                value: '${dummyRecord.fat}',
                                unit: 'g',
                                color: Colors.orangeAccent,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Alt Kısım: Kapat ve Kaydet Butonları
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
                            onPressed: () => Navigator.pop(context),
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
                            onTap: () => onSave(dummyRecord),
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
