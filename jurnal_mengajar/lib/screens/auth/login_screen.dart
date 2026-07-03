import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'register_screen.dart';
import 'complete_profile_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../../services/google_auth_service.dart';

// ─── Palet warna dari logo Jurnal Mengajar ───────────────────────────────────
class _C {
  static const navy = Color(0xFF2D3A5C);
  static const blue = Color(0xFF2D5BA0);
  static const mid = Color(0xFF3B9FD4);
  static const cyan = Color(0xFF4DC8E8);
  static const bg = Color(0xFFF0F6FB);
  static const card = Colors.white;
  static const textSub = Color(0xFF6B7A99);
  static const inputFill = Color(0xFFF4F8FC);
  static const inputBorder = Color(0xFFDDE8F5);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePass = true;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final StreamSubscription<AuthState> _authSub;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();

    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((state) async {
      if (!mounted) return;
      final event = state.event;
      final session = state.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        final user = session.user;
        final provider = user.appMetadata['provider'] ?? '';
        if (provider == 'google') {
          setState(() => _isLoading = true);
          Map<String, dynamic>? existingGuru;
          try {
            existingGuru = await Supabase.instance.client
                .from('guru')
                .select()
                .eq('auth_user_id', user.id)
                .maybeSingle();
          } catch (e) {
            debugPrint('Error checking existing guru: $e');
          }

          if (mounted) {
            setState(() => _isLoading = false);
            if (existingGuru == null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => CompleteProfileScreen(user: user),
                ),
              );
            } else {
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
        }
      }
    });
  }

  @override
  void dispose() {
    _authSub.cancel();
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _snack('Lengkapi Email dan Password', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null && mounted) {
        final guruData = await Supabase.instance.client
            .from('guru')
            .select('jabatan')
            .eq('auth_user_id', user.id)
            .maybeSingle();
        final jabatan = guruData?['jabatan'] ?? 'Guru';
        final isAdmin = jabatan == 'Administrator';
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) =>
                  isAdmin ? const AdminDashboardScreen() : const DashboardScreen(),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) _snack('Email atau password salah', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      await GoogleAuthService.signInWithGoogleOAuth();
    } catch (e) {
      if (mounted) _snack('Gagal login Google: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg, style: GoogleFonts.poppins(fontSize: 13))),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF38A169),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _showForgotPasswordSheet() async {
    final resetEmailCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        bool isSending = false;
        bool isSent = false;
        // Track whether the sheet's BuildContext is still alive after async gaps
        bool sheetMounted = true;

        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Header
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [_C.blue, _C.cyan],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.lock_reset_rounded,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lupa Password?',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _C.navy,
                              ),
                            ),
                            Text(
                              'Kami kirimkan link reset ke email Anda',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: _C.textSub,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    if (!isSent) ...[
                      // Email field
                      TextField(
                        controller: resetEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: GoogleFonts.poppins(fontSize: 14, color: _C.navy),
                        decoration: InputDecoration(
                          labelText: 'Email terdaftar',
                          labelStyle:
                              GoogleFonts.poppins(color: _C.textSub, fontSize: 13),
                          prefixIcon: const Icon(Icons.email_outlined, color: _C.mid),
                          filled: true,
                          fillColor: _C.inputFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _C.inputBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: _C.blue, width: 1.8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Kirim button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [_C.navy, _C.blue, _C.mid],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: _C.blue.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: isSending
                                ? null
                                : () async {
                                    final email = resetEmailCtrl.text.trim();
                                    if (email.isEmpty) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Masukkan email Anda terlebih dahulu',
                                            style: GoogleFonts.poppins(fontSize: 13),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    // Capture messenger BEFORE the async gap to satisfy lint
                                    final scaffoldMsg = ScaffoldMessenger.of(ctx);
                                    if (sheetMounted) {
                                      setSheetState(() => isSending = true);
                                    }
                                    try {
                                      await Supabase.instance.client.auth
                                          .resetPasswordForEmail(
                                        email,
                                        redirectTo:
                                            'io.supabase.jurnalmengajar://password-recovery',
                                      );
                                      // Only update state if sheet is still alive
                                      if (sheetMounted) {
                                        setSheetState(() {
                                          isSending = false;
                                          isSent = true;
                                        });
                                      }
                                    } catch (e) {
                                      if (sheetMounted) {
                                        setSheetState(() => isSending = false);
                                        String errorMsg = 'Gagal mengirim email: $e';
                                        if (e.toString().contains('429') ||
                                            e.toString().contains('rate limit')) {
                                          errorMsg =
                                              'Tunggu beberapa saat sebelum mengirim ulang link reset password (rate limit).';
                                        }
                                        scaffoldMsg.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              errorMsg,
                                              style: GoogleFonts.poppins(fontSize: 13),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isSending
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2.5),
                                  )
                                : Text(
                                    'Kirim Link Reset Password',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ] else ...[
                      // Success state
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _C.cyan.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: Color(0xFF38A169), size: 30),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Email terkirim! 🎉',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF276749),
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Cek inbox ${resetEmailCtrl.text.trim()} dan klik link untuk membuat password baru.',
                                    style: GoogleFonts.poppins(
                                      color: const Color(0xFF38A169),
                                      fontSize: 13,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _C.blue, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            foregroundColor: _C.blue,
                          ),
                          child: Text(
                            'Kembali ke Login',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // Mark sheet as disposed so in-flight callbacks don't try to call setSheetState
      resetEmailCtrl.dispose();
    });
  }



  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // ── Gradient header background ──────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: size.height * 0.38,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // ── Wave clipper di bawah header ────────────────────────────
          Positioned(
            top: size.height * 0.32,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                height: 60,
                color: _C.bg,
              ),
            ),
          ),

          // ── Dekorasi lingkaran di background ───────────────────────
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _C.blue.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: -40,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _C.cyan.withValues(alpha: 0.12),
              ),
            ),
          ),

          // ── Konten utama ────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // Logo
                      Image.asset(
                        'assets/images/logo.png',
                        height: 90,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.school,
                          size: 90,
                          color: _C.navy,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Selamat Datang!',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: _C.navy,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Card Form ─────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: _C.navy.withValues(alpha: 0.12),
                                blurRadius: 32,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Masuk ke Akun',
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: _C.navy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Silakan isi email dan password Anda',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: _C.textSub,
                                ),
                              ),

                              const SizedBox(height: 28),

                              // Email field
                              _buildField(
                                controller: _emailCtrl,
                                label: 'Email',
                                icon: Icons.email_outlined,
                                type: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 16),

                              // Password field
                              _buildField(
                                controller: _passCtrl,
                                label: 'Password',
                                icon: Icons.lock_outline_rounded,
                                obscure: _obscurePass,
                                onToggle: () =>
                                    setState(() => _obscurePass = !_obscurePass),
                              ),

                              // Lupa password
                              Align(
                                alignment: Alignment.center,
                                child: TextButton(
                                  onPressed: _showForgotPasswordSheet,
                                  style: TextButton.styleFrom(
                                    foregroundColor: _C.blue,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4, horizontal: 0),
                                  ),
                                  child: Text(
                                    'Lupa Password?',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _C.mid,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Login button
                              _buildGradientButton(
                                label: 'Masuk',
                                isLoading: _isLoading,
                                onPressed: _isLoading ? null : _login,
                                icon: Icons.login_rounded,
                              ),

                              const SizedBox(height: 24),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                        color: Colors.grey.shade200,
                                        thickness: 1),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                    child: Text(
                                      'atau masuk dengan',
                                      style: GoogleFonts.poppins(
                                        color: _C.textSub,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                        color: Colors.grey.shade200,
                                        thickness: 1),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // Google button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: _isLoading ? null : _loginWithGoogle,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xFFF8FBFF),
                                    side: const BorderSide(
                                        color: _C.inputBorder, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.network(
                                        'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Google_%22G%22_Logo.svg/512px-Google_%22G%22_Logo.svg.png',
                                        width: 22,
                                        height: 22,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.g_mobiledata,
                                                size: 22, color: Colors.blue),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Masuk dengan Google',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _C.navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Daftar link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum punya akun? ',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: _C.textSub,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen()),
                            ),
                            child: Text(
                              'Daftar Sekarang',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _C.blue,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.15),
              child: const Center(
                child: CircularProgressIndicator(
                  color: _C.blue,
                  strokeWidth: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType type = TextInputType.text,
    bool obscure = false,
    VoidCallback? onToggle,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14, color: _C.navy),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: _C.textSub, fontSize: 13),
        prefixIcon: Icon(icon, color: _C.mid, size: 20),
        suffixIcon: onToggle != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
                onPressed: onToggle,
              )
            : null,
        filled: true,
        fillColor: _C.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.blue, width: 1.8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildGradientButton({
    required String label,
    required bool isLoading,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: onPressed == null
                ? [Colors.grey.shade300, Colors.grey.shade400]
                : [_C.navy, _C.blue, _C.mid],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: onPressed == null
              ? []
              : [
                  BoxShadow(
                    color: _C.blue.withValues(alpha: 0.38),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Custom wave clipper untuk efek melengkung di bawah header
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.5,
      size.width,
      0,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}