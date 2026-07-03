import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/complete_profile_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    // ignore: deprecated_member_use
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      final event = state.event;

      debugPrint('Auth State Event: $event');

      if (event == AuthChangeEvent.passwordRecovery) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen(isFromDeepLink: true)),
          (_) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Jurnal Mengajar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // Tampilkan splash selama 2 detik lalu cek sesi
    Future.delayed(const Duration(seconds: 2), _checkSession);
  }

  /// Mengecek sesi aktif saat aplikasi pertama dibuka.
  Future<void> _checkSession() async {
    if (!mounted) return;

    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      // Sinkronisasi profil ke tabel guru jika belum ada
      Map<String, dynamic>? existingGuru;
      try {
        final client = Supabase.instance.client;
        existingGuru = await client
            .from('guru')
            .select()
            .eq('auth_user_id', session.user.id)
            .maybeSingle();
      } catch (e) {
        debugPrint('Gagal mengambil profil guru: $e');
      }

      if (mounted) {
        if (existingGuru == null) {
          // Pengguna baru mendaftar/login lewat Google dan belum membuat profil guru
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => CompleteProfileScreen(user: session.user),
            ),
          );
        } else {
          // Route based on jabatan/role yang sudah ada
          final jabatan = existingGuru['jabatan'] ?? 'Guru';
          final isAdmin = jabatan == 'Administrator';
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) =>
                  isAdmin ? const AdminDashboardScreen() : const DashboardScreen(),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD4E4F7),
      body: Center(
        child: Image.asset(
          'assets/images/logo.png',
          width: 280,
        ),
      ),
    );
  }
}