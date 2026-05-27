import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Google ile giriş
  Future<void> signInWithGoogle() async {
    try {
      const webClientId =
          '841312158603-inqmhuhn1v4m2c2t6aidt26d4n410crk.apps.googleusercontent.com';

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
        await _supabase.from('profiles').insert({
          'id': user.id,
          'email': user.email ?? '',
          'first_name': user.userMetadata?['given_name'] ?? '',
          'last_name': user.userMetadata?['family_name'] ?? '',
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
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) throw Exception('Kayıt başarısız');

    await _supabase.from('profiles').insert({
      'id': user.id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
    });
  }

  // Çıkış yap
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _supabase.auth.signOut();
  }

  // Mevcut kullanıcıyı al
  User? get currentUser => _supabase.auth.currentUser;

  // Kullanıcı giriş yapmış mı?
  bool get isLoggedIn => _supabase.auth.currentUser != null;
}