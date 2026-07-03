import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  final User user;

  const CompleteProfileScreen({super.key, required this.user});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final String _selectedJob = 'Guru';
  
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  String? _googleAvatarUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Prefill data from Google user metadata
    _nameCtrl.text = widget.user.userMetadata?['full_name'] ?? 
                     widget.user.userMetadata?['name'] ?? '';
    _googleAvatarUrl = widget.user.userMetadata?['avatar_url'] ?? 
                       widget.user.userMetadata?['picture'];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih foto: $e')),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.isEmpty || address.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua field yang kosong')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userId = widget.user.id;
      String? fotoUrl = _googleAvatarUrl;

      // Upload custom photo if selected
      if (_selectedImageBytes != null) {
        try {
          final fileExtension = _selectedImageName?.split('.').last ?? 'png';
          final fileName = '$userId/avatar.$fileExtension';
          
          await Supabase.instance.client.storage.from('avatars').uploadBinary(
            fileName,
            _selectedImageBytes!,
            fileOptions: FileOptions(
              contentType: 'image/$fileExtension',
              upsert: true,
            ),
          );

          fotoUrl = Supabase.instance.client.storage.from('avatars').getPublicUrl(fileName);
        } catch (storageError) {
          debugPrint('Gagal mengupload foto profil: $storageError');
          // Tampilkan snackbar peringatan tetapi tetap lanjutkan penyimpanan profil
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Foto profil gagal diunggah ($storageError), profil disimpan tanpa foto baru.'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }

      // Save to 'guru' table
      await Supabase.instance.client.from('guru').insert({
        'auth_user_id': userId,
        'nama_lengkap': name,
        'jabatan': _selectedJob,
        'alamat': address,
        'no_telp': phone,
        'email': widget.user.email ?? '',
        'foto_url': fotoUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil disimpan!')),
        );

        final isAdmin = _selectedJob == 'Administrator';
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => isAdmin
                ? const AdminDashboardScreen()
                : const DashboardScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan profil: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _fieldDecoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade700),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FC),
      appBar: AppBar(
        title: Text(
          'Lengkapi Profil Anda',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Sedikit lagi! Silakan lengkapi informasi profil Anda untuk melanjutkan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Beautiful Avatar Selection
                Center(
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withAlpha(38),
                              blurRadius: 16,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.blue.shade50,
                          backgroundImage: _selectedImageBytes != null
                              ? MemoryImage(_selectedImageBytes!) as ImageProvider
                              : (_googleAvatarUrl != null
                                  ? NetworkImage(_googleAvatarUrl!) as ImageProvider
                                  : null),
                          child: (_selectedImageBytes == null && _googleAvatarUrl == null)
                              ? Icon(Icons.person, size: 60, color: Colors.blue.shade300)
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 38,
                            width: 38,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Form Fields
                TextField(
                  controller: _nameCtrl,
                  decoration: _fieldDecoration('Nama Lengkap', Icons.person_outline),
                ),
                const SizedBox(height: 16),

                // Email (Read Only representation)
                TextField(
                  controller: TextEditingController(text: widget.user.email),
                  enabled: false,
                  decoration: _fieldDecoration('Email (Akun Google)', Icons.email_outlined).copyWith(
                    fillColor: Colors.grey.shade100,
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _addressCtrl,
                  decoration: _fieldDecoration('Alamat Tinggal', Icons.home_outlined),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _fieldDecoration('Nomor Telepon', Icons.phone_outlined),
                ),
                const SizedBox(height: 32),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      elevation: 2,
                    ),
                    child: Text(
                      'SIMPAN & MASUK',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
