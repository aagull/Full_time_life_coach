import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Google ile giriş
  Future<void> signInWithGoogle() async {
    try {
      final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '';
      if (webClientId.isEmpty) {
        throw Exception('GOOGLE_WEB_CLIENT_ID .env dosyasında bulunamadı');
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google ile giriş iptal edildi');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw Exception('Google token alınamadı');
      }

      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = response.user;
      if (user == null) throw Exception('Kullanıcı oluşturulamadı');

      // Profil var mı kontrol et
      final existingProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('id', user.id)
          .maybeSingle();

      // Profil yoksa oluştur
      if (existingProfile == null) {
        final meta = user.userMetadata ?? {};
        final fullName = meta['full_name'] ?? meta['name'] ?? '';
        final givenName = meta['given_name'] ?? (fullName.isNotEmpty ? fullName.split(' ').first : '');
        final familyName = meta['family_name'] ?? (fullName.contains(' ') ? fullName.split(' ').sublist(1).join(' ') : '');

        await _supabase.from('profiles').insert({
          'id': user.id,
          'email': user.email ?? '',
          'first_name': givenName,
          'last_name': familyName,
        });
      }
    } catch (e) {
      throw Exception('Google giriş hatası: $e');
    }
  }

  // Email ile giriş
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) {
      throw Exception('Email veya şifre hatalı');
    }
  }

  // Email ile kayıt
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    // Yeni bir kullanıcı kayıt olduğunda, önceki local verileri sıfırla
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) throw Exception('Kayıt başarısız');

    await _supabase.from('profiles').upsert({
      'id': user.id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
    });
  }

  // Profil detaylarını güncelle (Kayıt aşaması 2 ve 3)
  Future<void> updateProfileDetails({
    required List<String> goals,
    required String extraGoals,
    required List<int> workDays,
    required int workHoursIndex,
    required int freeHoursIndex,
    required List<String> allergens,
    required List<String> customAllergens,
    required String gender,
    required double? height,
    required double? weight,
    required int? birthYear,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Kullanıcı oturumu bulunamadı');

    // 1. physical_info tablosunu güncelle
    await _supabase.from('physical_info').delete().eq('user_id', user.id);
    await _supabase.from('physical_info').insert({
      'user_id': user.id,
      'gender': gender,
      'height_cm': height,
      'weight_kg': weight,
      'birth_year': birthYear,
    });

    // 2. user_schedule tablosunu güncelle
    double workHours = 6.0;
    if (workHoursIndex == 0) workHours = 2.0;
    else if (workHoursIndex == 2) workHours = 10.0;

    double freeHours = 1.5;
    if (freeHoursIndex == 0) freeHours = 0.5;
    else if (freeHoursIndex == 2) freeHours = 3.0;

    await _supabase.from('user_schedule').delete().eq('user_id', user.id);
    await _supabase.from('user_schedule').insert({
      'user_id': user.id,
      'work_days': workDays,
      'daily_work_hours': workHours,
      'daily_personal_hours': freeHours,
    });

    // 3. user_goals tablosunu güncelle (is_custom=true ile metin olarak kaydet)
    await _supabase.from('user_goals').delete().eq('user_id', user.id);
    final allGoals = [...goals, if (extraGoals.isNotEmpty) extraGoals];
    if (allGoals.isNotEmpty) {
      final goalsData = allGoals.map((g) => {
        'user_id': user.id,
        'custom_goal_text': g,
        'is_custom': true,
        'is_active': true,
      }).toList();
      await _supabase.from('user_goals').insert(goalsData);
    }

    // 4. user_allergies tablosunu güncelle
    await _supabase.from('user_allergies').delete().eq('user_id', user.id);
    final allAllergens = [...allergens, ...customAllergens];
    if (allAllergens.isNotEmpty) {
      final allergenData = allAllergens.map((a) => {
        'user_id': user.id,
        'custom_allergy_text': a,
        'is_custom': true,
      }).toList();
      await _supabase.from('user_allergies').insert(allergenData);
    }
  }

  // Çıkış yap
  Future<void> signOut() async {
    // Çıkış yaparken telefon hafızasındaki (adım, su, streak) tüm eski kullanıcı verilerini sil
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await GoogleSignIn().signOut();
    await _supabase.auth.signOut();
  }

  // Mevcut kullanıcıyı al
  User? get currentUser => _supabase.auth.currentUser;

  // Kullanıcı giriş yapmış mı?
  bool get isLoggedIn => _supabase.auth.currentUser != null;
}
