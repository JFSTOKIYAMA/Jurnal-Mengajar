import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class GoogleAuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Melakukan login / registrasi menggunakan Native Google SDK (Google Sign-In)
  static Future<User?> signInWithGoogle() async {
    try {
      // 1. Validasi Client ID jika dijalankan di Web
      if (kIsWeb && SupabaseConfig.googleWebClientId.isEmpty) {
        throw Exception(
          'Google Web Client ID belum diatur.\n'
          'Silakan masukkan Client ID dari Google Cloud Console Anda ke dalam variabel '
          'googleWebClientId di file lib/config/supabase_config.dart.',
        );
      }

      // 2. Inisialisasi Google Sign-In
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: kIsWeb ? SupabaseConfig.googleWebClientId : null,
      );

      // 2. Jalankan proses Google Sign-In
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        // Pengguna membatalkan dialog login
        return null;
      }

      // 3. Dapatkan token autentikasi Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw Exception('Google ID Token tidak ditemukan.');
      }

      // 4. Masuk ke Supabase menggunakan ID Token Google
      final AuthResponse response = await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final User? user = response.user;
      if (user == null) {
        throw Exception('Gagal mendapatkan user dari Supabase.');
      }

      // Sinkronisasi data ke tabel 'guru' akan ditangani oleh CompleteProfileScreen
      // jika belum ada profil di database.

      return user;
    } catch (e) {
      debugPrint('Error signInWithGoogle: $e');
      rethrow;
    }
  }

  /// Melakukan login / registrasi menggunakan Supabase Web OAuth Flow (jika native gagal / sebagai alternatif)
  static Future<void> signInWithGoogleOAuth() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb
            ? Uri.base.origin
            : 'io.supabase.jurnalmengajar://login-callback',
      );
    } catch (e) {
      debugPrint('Error signInWithGoogleOAuth: $e');
      rethrow;
    }
  }

  /// Sinkronisasi data user dari Supabase Auth ke tabel 'guru' di public database
  static Future<void> syncUserProfile(User user) async {
    try {
      // Cek apakah user sudah terdaftar di tabel guru
      final existingGuru = await _client
          .from('guru')
          .select()
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (existingGuru == null) {
        // Jika tidak ada, insert data baru dari Google user metadata
        final String namaLengkap =
            user.userMetadata?['full_name'] ??
            user.userMetadata?['name'] ??
            user.email?.split('@').first ??
            'Guru Google';

        final String? fotoUrl =
            user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'];

        await _client.from('guru').insert({
          'auth_user_id': user.id,
          'nama_lengkap': namaLengkap,
          'email': user.email ?? '',
          'foto_url': fotoUrl,
          'jabatan': 'Guru', // nilai default
          'alamat': '',
          'no_telp': '',
        });
      }
    } catch (e) {
      debugPrint('Error syncing user profile to guru table: $e');
      rethrow;
    }
  }
}
