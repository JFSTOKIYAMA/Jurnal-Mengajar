import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'complete_profile_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import 'dart:typed_data';
import '../../services/google_auth_service.dart';

// ─── Palet warna dari logo Jurnal Mengajar ───────────────────────────────────
class _C {
  static const navy = Color(0xFF2D3A5C);
  static const blue = Color(0xFF2D5BA0);
  static const mid = Color(0xFF3B9FD4);
  static const cyan = Color(0xFF4DC8E8);
  static const bg = Color(0xFFF0F6FB);
  static const textSub = Color(0xFF6B7A99);
  static const inputFill = Color(0xFFF4F8FC);
  static const inputBorder = Color(0xFFDDE8F5);
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isLoading = false;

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
    _nameCtrl.dispose();
    _jobCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = image.name;
        });
      }
    } catch (e) {
      if (mounted) _snack('Gagal memilih foto: $e', isError: true);
    }
  }

  Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _passCtrl.text.trim().isEmpty) {
      _snack('Lengkapi Nama, Email, dan Password', isError: true);
      return;
    }
    if (_passCtrl.text != _confirmCtrl.text) {
      _snack('Password dan Konfirmasi tidak cocok', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final AuthResponse res = await Supabase.instance.client.auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      final String? userId = res.user?.id;
      if (userId == null) throw Exception('Gagal membuat user.');

      String? fotoUrl;
      if (_selectedImageBytes != null) {
        try {
          final ext = _selectedImageName?.split('.').last ?? 'png';
          final fileName = '$userId/avatar.$ext';
          await Supabase.instance.client.storage.from('avatars').uploadBinary(
            fileName,
            _selectedImageBytes!,
            fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
          );
          fotoUrl = Supabase.instance.client.storage
              .from('avatars')
              .getPublicUrl(fileName);
        } catch (storageError) {
          debugPrint('Gagal upload foto: $storageError');
          if (mounted) {
            _snack('Foto gagal diunggah, registrasi dilanjutkan', isError: false);
          }
        }
      }

      await Supabase.instance.client.from('guru').insert({
        'auth_user_id': userId,
        'nama_lengkap': _nameCtrl.text.trim(),
        'jabatan': _jobCtrl.text.trim(),
        'alamat': _addressCtrl.text.trim(),
        'no_telp': _phoneCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'foto_url': fotoUrl,
      });

      if (mounted) {
        _snack('Pendaftaran berhasil! Silakan login.');
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) _snack('Gagal registrasi: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _registerWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      await GoogleAuthService.signInWithGoogleOAuth();
    } catch (e) {
      if (mounted) _snack('Gagal daftar Google: $e', isError: true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // ── Gradient header ──────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // ── Dekorasi lingkaran ───────────────────────────────────────
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _C.blue.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            top: 30,
            left: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _C.cyan.withValues(alpha: 0.12),
              ),
            ),
          ),

          // ── Konten utama ─────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  children: [
                    // ── AppBar custom ─────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: _C.navy, size: 20),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const Spacer(),
                          Text(
                            'Buat Akun Baru',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _C.navy,
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),

                    // ── Scrollable content ────────────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            const SizedBox(height: 12),

                            // ── Avatar picker ─────────────────────────
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [_C.mid, _C.cyan],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _C.blue.withValues(alpha: 0.35),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: _selectedImageBytes != null
                                      ? ClipOval(
                                          child: Image.memory(
                                            _selectedImageBytes!,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : const Icon(Icons.person_rounded,
                                          size: 50, color: Colors.white),
                                ),
                                GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 18,
                                      color: _C.blue,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Text(
                              _selectedImageBytes == null
                                  ? 'Upload Foto Profil'
                                  : 'Foto dipilih ✓',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: _C.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 24),

                            // ── Card form ──────────────────────────────
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _C.navy.withValues(alpha: 0.10),
                                      blurRadius: 32,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                padding:
                                    const EdgeInsets.fromLTRB(24, 28, 24, 28),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Section: Data Diri
                                    _sectionLabel('Data Diri'),
                                    const SizedBox(height: 12),

                                    _buildField(
                                      controller: _nameCtrl,
                                      label: 'Nama Lengkap',
                                      icon: Icons.person_outline_rounded,
                                    ),
                                    const SizedBox(height: 12),
                                    _buildField(
                                      controller: _jobCtrl,
                                      label: 'Jabatan',
                                      icon: Icons.badge_outlined,
                                    ),
                                    const SizedBox(height: 12),
                                    _buildField(
                                      controller: _addressCtrl,
                                      label: 'Alamat',
                                      icon: Icons.location_on_outlined,
                                    ),
                                    const SizedBox(height: 12),
                                    _buildField(
                                      controller: _phoneCtrl,
                                      label: 'No. Telepon',
                                      icon: Icons.phone_outlined,
                                      type: TextInputType.phone,
                                    ),

                                    const SizedBox(height: 24),

                                    // Section: Akun
                                    _sectionLabel('Akun & Password'),
                                    const SizedBox(height: 12),

                                    _buildField(
                                      controller: _emailCtrl,
                                      label: 'Email',
                                      icon: Icons.email_outlined,
                                      type: TextInputType.emailAddress,
                                    ),
                                    const SizedBox(height: 12),
                                    _buildField(
                                      controller: _passCtrl,
                                      label: 'Password',
                                      icon: Icons.lock_outline_rounded,
                                      obscure: _obscurePass,
                                      onToggle: () => setState(
                                          () => _obscurePass = !_obscurePass),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildField(
                                      controller: _confirmCtrl,
                                      label: 'Konfirmasi Password',
                                      icon: Icons.lock_reset_rounded,
                                      obscure: _obscureConfirm,
                                      onToggle: () => setState(
                                          () => _obscureConfirm = !_obscureConfirm),
                                    ),

                                    const SizedBox(height: 28),

                                    // Buat Akun button
                                    _buildGradientButton(
                                      label: 'Buat Akun',
                                      isLoading: _isLoading,
                                      onPressed: _isLoading ? null : _register,
                                      icon: Icons.person_add_alt_1_rounded,
                                    ),

                                    const SizedBox(height: 22),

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
                                            'atau daftar dengan',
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
                                        onPressed:
                                            _isLoading ? null : _registerWithGoogle,
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF8FBFF),
                                          side: const BorderSide(
                                              color: _C.inputBorder, width: 1.5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Image.network(
                                              'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Google_%22G%22_Logo.svg/512px-Google_%22G%22_Logo.svg.png',
                                              width: 22,
                                              height: 22,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(Icons.g_mobiledata,
                                                      size: 22,
                                                      color: Colors.blue),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Daftar dengan Google',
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

                                    const SizedBox(height: 20),

                                    // Sudah punya akun
                                    Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Sudah punya akun? ',
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: _C.textSub,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () =>
                                                Navigator.of(context).pop(),
                                            child: Text(
                                              'Masuk di sini',
                                              style: GoogleFonts.poppins(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: _C.blue,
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

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.15),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _C.navy.withValues(alpha: 0.15),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: _C.blue,
                        strokeWidth: 3,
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

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_C.blue, _C.cyan],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: _C.navy,
            letterSpacing: 0.3,
          ),
        ),
      ],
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
