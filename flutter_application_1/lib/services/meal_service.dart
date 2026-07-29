import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MealService {
  final _supabase = Supabase.instance.client;

  /// AI ile yemek analizi yap (fotoğraf veya metin)
  Future<Map<String, dynamic>> analyzeMeal({
    File? imageFile,
    String? description,
    String mealType = 'lunch',
  }) async {
    final body = <String, dynamic>{'meal_type': mealType};

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      body['image_base64'] = base64Encode(bytes);
    } else if (description != null && description.isNotEmpty) {
      body['description'] = description;
    } else {
      throw Exception('Fotoğraf veya açıklama gerekli!');
    }

    final response = await _supabase.functions.invoke(
      'analyze-meal',
      body: body,
    );

    final data = response.data as Map<String, dynamic>;
    if (data['error'] != null) {
      throw Exception(data['error']);
    }
    return data['analysis'] as Map<String, dynamic>;
  }

  /// Fotoğrafı yerel depolamaya kaydet
  Future<String> saveImageLocally(File imageFile) async {
    final dir = await getApplicationDocumentsDirectory();
    final mealDir = Directory('${dir.path}/meal_photos');
    if (!await mealDir.exists()) {
      await mealDir.create(recursive: true);
    }
    final fileName = 'meal_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await imageFile.copy('${mealDir.path}/$fileName');
    return saved.path;
  }

  /// Öğünü Supabase'e kaydet (meals + meal_nutrition)
  Future<void> saveMeal({
    required Map<String, dynamic> analysis,
    required String mealType,
    required String inputMethod, // 'photo' veya 'voice'
    String? localImagePath,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı oturumu bulunamadı');

    final today = DateTime.now().toIso8601String().split('T')[0];

    // 1. meals tablosuna kaydet
    final mealInsert = await _supabase.from('meals').insert({
      'user_id': user.id,
      'meal_name': analysis['meal_name'] ?? 'Bilinmeyen Öğün',
      'meal_type': mealType,
      'total_calories': (analysis['calories'] as num?)?.toDouble() ?? 0,
      'date': today,
      'input_method': inputMethod,
      'image_url': localImagePath ?? '',
      'description': analysis['description'] ?? '',
    }).select().single();

    final mealId = mealInsert['id'];

    // 2. meal_nutrition tablosuna kaydet
    await _supabase.from('meal_nutrition').insert({
      'meal_id': mealId,
      'protein_g': (analysis['protein_g'] as num?)?.toDouble() ?? 0,
      'carbs_g': (analysis['carbs_g'] as num?)?.toDouble() ?? 0,
      'fat_g': (analysis['fat_g'] as num?)?.toDouble() ?? 0,
      'fiber_g': (analysis['fiber_g'] as num?)?.toDouble() ?? 0,
      'sugar_g': (analysis['sugar_g'] as num?)?.toDouble() ?? 0,
      'sodium_mg': (analysis['sodium_mg'] as num?)?.toDouble() ?? 0,
    });
  }

  /// Bugünün öğünlerini getir (besin değerleriyle birlikte)
  Future<List<Map<String, dynamic>>> fetchTodayMeals() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final today = DateTime.now().toIso8601String().split('T')[0];

    final res = await _supabase
        .from('meals')
        .select('*, meal_nutrition(*)')
        .eq('user_id', user.id)
        .eq('date', today)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  /// Son 2 haftanın öğünlerini getir
  Future<List<Map<String, dynamic>>> fetchRecentMeals() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final twoWeeksAgo = DateTime.now()
        .subtract(const Duration(days: 14))
        .toIso8601String()
        .split('T')[0];

    final res = await _supabase
        .from('meals')
        .select('*, meal_nutrition(*)')
        .eq('user_id', user.id)
        .gte('date', twoWeeksAgo)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  /// 2 haftadan eski yerel fotoğrafları temizle
  Future<void> cleanupOldPhotos() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final mealDir = Directory('${dir.path}/meal_photos');
      if (!await mealDir.exists()) return;

      final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
      final files = mealDir.listSync();
      for (final file in files) {
        if (file is File) {
          final stat = await file.stat();
          if (stat.modified.isBefore(twoWeeksAgo)) {
            await file.delete();
            debugPrint('Eski fotoğraf silindi: ${file.path}');
          }
        }
      }
    } catch (e) {
      debugPrint('Fotoğraf temizleme hatası: $e');
    }
  }

  /// AI'dan günlük genel değerlendirme/tavsiye metni al
  Future<String> getDailyAdvice() async {
    try {
      final response = await _supabase.functions.invoke('generate-daily-advice');
      final data = response.data as Map<String, dynamic>;
      if (data['error'] != null) {
        throw Exception(data['error']);
      }
      return data['advice'] as String;
    } catch (e) {
      debugPrint('AI Tavsiyesi alma hatası: $e');
      return 'Bugünlük verilerin yüklenirken bir sorun oluştu. Ancak hedeflerine odaklanmaya ve suyunu içmeye devam et!';
    }
  }
}
