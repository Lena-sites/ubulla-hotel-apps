import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

//all proses authentication diatur ama backend dari supabase
//Memanggil Google OAuth melalui Supabase
//Membuka proses login Google
//Mengarahkan pengguna kembali ke Flutter Web setelah autentikasi (sudah tersetting juga di Supabasenya)
class AuthService {
  final supabase = Supabase.instance.client;

  //login dengan google
  Future<void> loginWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      // redirectTo: 'http://localhost:5000',
      redirectTo: kIsWeb
          ? 'http://localhost:5000'
          : 'com.example.hotelapps://login-callback/',
    );
  }

  //login dengan email (manual)
  //return value karna hasil login digunakan Flutter untuk melakukan pemeriksaan kondisi sebelum berpindah halaman
  Future<AuthResponse> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password
    );
  }

  //signup dengan google
  Future<void> signUpWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      // redirectTo: 'http://localhost:5000',
      redirectTo: kIsWeb
          ? 'http://localhost:5000'
          : 'com.example.hotelapps://login-callback/',
    );
  }

  //signup manual (return value karna datanya mau dipake)
  Future<AuthResponse> signUp({
    required String email,
    required String username,
    required String password,
  }) async {
    return await supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: kIsWeb
            ? 'http://localhost:5000'
            : 'com.example.hotelapps://login-callback/',
        data: {
          'username': username,
        }
    );
  }
}