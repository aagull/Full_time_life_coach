import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WaterService {
  final _supabase = Supabase.instance.client;

  /// Kullanıcının kilosuna ve cinsiyetine göre dinamik su hedefini hesaplar
  Future<int> calculateWaterGoal() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return 4000; // Varsayılan

    try {
      final physResList = await _supabase
          .from('physical_info')
          .select('weight_kg, gender')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1);

      if (physResList.isEmpty) return 4000;

      final physRes = physResList.first;
      final weight = double.tryParse(physRes['weight_kg']?.toString() ?? '70') ?? 70.0;
      final gender = physRes['gender']?.toString() ?? 'male';

      // Temel formül: Kilo * 35 ml
      double goal = weight * 35.0;

      // Erkekler için ortalama %10 daha fazla kas kütlesi varsayımıyla ufak bir ek
      if (gender == 'male') {
        goal += 300;
      }

      // Yuvarlama (örn: 2750 -> 2800)
      return ((goal / 100).round() * 100);
    } catch (e) {
      debugPrint('Su hedefi hesaplama hatası: $e');
      return 4000; // Hata durumunda varsayılan
    }
  }

  /// Bugünkü su tüketimini getirir
  Future<Map<String, dynamic>?> fetchTodayWater() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final today = DateTime.now().toIso8601String().split('T')[0];

    try {
      final res = await _supabase
          .from('water_tracking')
          .select()
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();
      
      return res;
    } catch (e) {
      debugPrint('Bugünkü suyu çekme hatası: $e');
      return null;
    }
  }

  /// Su tüketimini günceller veya yeni gün kaydı oluşturur
  Future<void> updateWater(int waterMl, int goalMl) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final today = DateTime.now().toIso8601String().split('T')[0];

    try {
      // Upsert mantığı kullanacağız. user_id + date benzersiz olmalı.
      // Eğer veritabanında unique constraint yoksa, önce var mı diye bakıp update/insert yaparız.
      final existing = await fetchTodayWater();

      if (existing != null) {
        await _supabase.from('water_tracking').update({
          'water_ml': waterMl,
          'goal_ml': goalMl,
        }).eq('id', existing['id']);
      } else {
        await _supabase.from('water_tracking').insert({
          'user_id': user.id,
          'date': today,
          'water_ml': waterMl,
          'goal_ml': goalMl,
        });
      }
    } catch (e) {
      debugPrint('Su güncelleme hatası: $e');
    }
  }
}
