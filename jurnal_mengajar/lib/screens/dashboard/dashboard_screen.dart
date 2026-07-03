import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/login_screen.dart';
import 'add_jurnal_screen.dart';
import 'edit_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _client = Supabase.instance.client;
  int _selectedIndex = 0;
  bool _isLoading = true;

  // Database Data
  Map<String, dynamic>? _guruData;
  List<Map<String, dynamic>> _schedules = [];
  List<Map<String, dynamic>> _journals = [];
  
  // Date Filtering (for Dashboard view)
  DateTime _selectedDate = DateTime.now();
  List<DateTime> _weekDays = [];

  // Translation mapping for DB 'hari' matching
  final Map<int, String> _dayOfWeekIndo = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  final Map<int, String> _dayOfWeekShort = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  @override
  void initState() {
    super.initState();
    _generateWeekDays();
    _loadAllData();
  }

  void _generateWeekDays() {
    // Generate days of the current week (Mon to Sat)
    final today = DateTime.now();
    final firstDayOfWeek = today.subtract(Duration(days: today.weekday - 1));
    _weekDays = List.generate(6, (index) => firstDayOfWeek.add(Duration(days: index)));
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;

      // 1. Fetch Guru Profile
      final guruRes = await _client
          .from('guru')
          .select()
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (guruRes == null) {
        // If profile was not found (rare, fallback)
        setState(() {
          _guruData = {
            'nama_lengkap': user.userMetadata?['full_name'] ?? 'Guru',
            'jabatan': 'Guru Pengajar',
            'email': user.email,
          };
        });
      } else {
        setState(() {
          _guruData = guruRes;
        });
      }

      final String? guruId = _guruData?['id'];
      if (guruId != null) {
        // 2. Fetch Schedules
        final schedRes = await _client
            .from('jadwal_mengajar')
            .select('*, kelas(*), pelajaran(*), jam_pelajaran(*)')
            .eq('guru_id', guruId)
            .eq('aktif', true);
        
        // 3. Fetch Journals
        final journRes = await _client
            .from('jurnal_mengajar')
            .select('*, jadwal_mengajar(*, kelas(*), pelajaran(*))')
            .eq('guru_id', guruId)
            .order('tanggal', ascending: false);

        setState(() {
          _schedules = List<Map<String, dynamic>>.from(schedRes);
          _journals = List<Map<String, dynamic>>.from(journRes);
        });
      }
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Aplikasi'),
        content: const Text('Apakah Anda yakin ingin keluar dari Jurnal Mengajar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _client.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  // Filter schedules by selected date's day of week
  List<Map<String, dynamic>> _filteredSchedules(DateTime date) {
    final dayNameIndo = _dayOfWeekIndo[date.weekday];
    return _schedules.where((sch) => sch['hari'] == dayNameIndo).toList();
  }

  // Check if a journal has been filled for a schedule on a specific date
  bool _isJournalFilled(String scheduleId, DateTime date) {
    final dateStr = date.toIso8601String().substring(0, 10);
    return _journals.any(
      (j) => j['jadwal_id'] == scheduleId && j['tanggal'] == dateStr
    );
  }

  // Sidebar item list
  Widget _buildSidebarItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFE2E8F0) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF244178) : Colors.grey.shade600,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFF244178) : Colors.grey.shade800,
          ),
        ),
        onTap: () {
          setState(() => _selectedIndex = index);
          // Close drawer if open (on mobile)
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  Widget _buildSidebarPanel() {
    return Container(
      width: 280,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 40),
          // Logo Jurnal Mengajar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Image.asset(
              'assets/images/logo.png',
              height: 52,
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
            ),
          ),
          const Divider(height: 1, thickness: 1, indent: 24, endIndent: 24),
          const SizedBox(height: 24),

          // Items
          _buildSidebarItem(0, Icons.dashboard, 'Dashboard'),
          _buildSidebarItem(1, Icons.calendar_today, 'Jadwal Mengajar'),
          _buildSidebarItem(2, Icons.library_books, 'Jurnal Mengajar'),
          _buildSidebarItem(3, Icons.info_outline, 'Tentang Aplikasi'),

          const Spacer(),

          // Logout
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Keluar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: _logout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final String name = _guruData?['nama_lengkap'] ?? 'Nama Guru';
    final String role = _guruData?['jabatan'] ?? 'Guru Pengajar';
    final String? avatarUrl = _guruData?['foto_url'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF244178),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: () async {
                if (_guruData != null && _guruData!['id'] != null) {
                  final refresh = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(guruData: _guruData!),
                    ),
                  );
                  if (refresh == true) {
                    _loadAllData();
                  }
                }
              },
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white24,
                backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null
                    ? const Icon(Icons.person, color: Colors.white, size: 30)
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VIEW 1: Dashboard View
  Widget _buildDashboardView() {
    final dailyScheds = _filteredSchedules(_selectedDate);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),

          // Calendar Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Juli 2026', // Dynamic month title can be added
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _weekDays.map((day) {
                    final isSelected = day.day == _selectedDate.day &&
                        day.month == _selectedDate.month &&
                        day.year == _selectedDate.year;
                    final dayName = _dayOfWeekShort[day.weekday] ?? '';

                    return InkWell(
                      onTap: () => setState(() => _selectedDate = day),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF244178) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              dayName,
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white70 : Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Jadwal Hari Ini
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Mengajar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF244178)),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  child: const Text('Semua'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          if (dailyScheds.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Tidak ada jadwal mengajar pada hari ${_dayOfWeekIndo[_selectedDate.weekday]}.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dailyScheds.length,
              itemBuilder: (context, index) {
                final sch = dailyScheds[index];
                final kelas = sch['kelas']?['nama_kelas'] ?? '';
                final mapel = sch['pelajaran']?['nama_pelajaran'] ?? '';
                final jamMulai = sch['jam_pelajaran']?['jam_mulai']?.substring(0, 5) ?? '';
                final jamSelesai = sch['jam_pelajaran']?['jam_selesai']?.substring(0, 5) ?? '';
                final isFilled = _isJournalFilled(sch['id'], _selectedDate);

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: isFilled ? const Color(0xFFF1F5F9) : const Color(0xFFD4E4F7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isFilled ? Colors.grey.shade300 : const Color(0xFF93C5FD),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    title: Text(
                      '$jamMulai - $jamSelesai   $kelas',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isFilled ? Colors.grey.shade600 : const Color(0xFF1E40AF),
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        mapel,
                        style: TextStyle(
                          color: isFilled ? Colors.grey.shade500 : const Color(0xFF1E3A8A),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    trailing: isFilled
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Sudah Diisi', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                              const SizedBox(width: 6),
                              const Icon(Icons.check_circle, color: Colors.green),
                            ],
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF244178),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () async {
                              final refresh = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => AddJurnalScreen(
                                    guruId: _guruData!['id'],
                                    initialSchedule: sch,
                                  ),
                                ),
                              );
                              if (refresh == true) {
                                _loadAllData();
                              }
                            },
                            child: const Text('Isi Jurnal', style: TextStyle(color: Colors.white)),
                          ),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),

          // Jurnal Mengajar Terbaru
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jurnal Mengajar Terakhir',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF244178)),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedIndex = 2),
                  child: const Text('Semua'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          if (_journals.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Belum ada jurnal yang diisi.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _journals.length > 3 ? 3 : _journals.length,
              itemBuilder: (context, index) {
                final jr = _journals[index];
                final kelas = jr['jadwal_mengajar']?['kelas']?['nama_kelas'] ?? '';
                final mapel = jr['jadwal_mengajar']?['pelajaran']?['nama_pelajaran'] ?? '';
                final isVerif = jr['status_verifikasi'] == 'verified';

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    title: Text(
                      '$kelas - $mapel',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'S: ${jr['sakit']} | I: ${jr['izin']} | A: ${jr['alpha']}   Tanggal: ${jr['tanggal']}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    trailing: Icon(
                      isVerif ? Icons.check_circle : Icons.pending,
                      color: isVerif ? Colors.green : Colors.orange,
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // VIEW 2: Jadwal Mengajar View
  Widget _buildJadwalView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jadwal Mengajar Saya',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF244178)),
          ),
          const SizedBox(height: 20),

          if (_schedules.isEmpty)
            Center(
              child: Text(
                'Tidak ada jadwal mengajar.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          else
            ..._dayOfWeekIndo.values.where((day) => day != 'Minggu').map((dayName) {
              final schedsForDay = _schedules.where((sch) => sch['hari'] == dayName).toList();

              if (schedsForDay.isEmpty) return const SizedBox();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      dayName,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                  ),
                  ...schedsForDay.map((sch) {
                    final kelas = sch['kelas']?['nama_kelas'] ?? '';
                    final mapel = sch['pelajaran']?['nama_pelajaran'] ?? '';
                    final jamMulai = sch['jam_pelajaran']?['jam_mulai']?.substring(0, 5) ?? '';
                    final jamSelesai = sch['jam_pelajaran']?['jam_selesai']?.substring(0, 5) ?? '';

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFD4E4F7),
                          child: Icon(Icons.school, color: Color(0xFF244178)),
                        ),
                        title: Text('$kelas - $mapel', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Jam Ke-${sch['jam_pelajaran']?['jam_ke'] ?? sch['jam_ke'] ?? ''} ($jamMulai - $jamSelesai)'),
                      ),
                    );
                  }).toList(),
                  const Divider(),
                ],
              );
            }).toList(),
        ],
      ),
    );
  }

  // VIEW 3: Jurnal Mengajar View
  Widget _buildJurnalView() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Jurnal',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF244178)),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (_guruData?['id'] == null) return;
                    final refresh = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => AddJurnalScreen(guruId: _guruData!['id']),
                      ),
                    );
                    if (refresh == true) {
                      _loadAllData();
                    }
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text('Buat Jurnal', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF244178)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_journals.isEmpty)
              Center(
                child: Text(
                  'Belum ada jurnal pengajaran.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _journals.length,
                itemBuilder: (context, index) {
                  final jr = _journals[index];
                  final kelas = jr['jadwal_mengajar']?['kelas']?['nama_kelas'] ?? '';
                  final mapel = jr['jadwal_mengajar']?['pelajaran']?['nama_pelajaran'] ?? '';
                  final isVerif = jr['status_verifikasi'] == 'verified';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ExpansionTile(
                      leading: Icon(
                        isVerif ? Icons.check_circle : Icons.pending_actions,
                        color: isVerif ? Colors.green : Colors.orange,
                        size: 32,
                      ),
                      title: Text(
                        '$kelas - $mapel',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Tanggal: ${jr['tanggal']}  (${isVerif ? "Terverifikasi" : "Menunggu"})'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(),
                              const Text('Materi Ajar:', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(jr['materi'] ?? '-'),
                              const SizedBox(height: 12),
                              const Text('Presensi Absensi Siswa:', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('Sakit: ${jr['sakit']} | Izin: ${jr['izin']} | Alpha: ${jr['alpha']}'),
                              if (jr['catatan'] != null && jr['catatan'].toString().isNotEmpty) ...[
                                const SizedBox(height: 12),
                                const Text('Catatan Kelas:', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(jr['catatan']),
                              ],
                              if (jr['lampiran_url'] != null) ...[
                                const SizedBox(height: 12),
                                const Text('Foto Dokumentasi:', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    jr['lampiran_url'],
                                    height: 200,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Text('[Gagal memuat foto dokumentasi]'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // VIEW 4: Tentang Aplikasi View
  Widget _buildTentangView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.school,
                size: 120,
                color: Color(0xFF244178),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Versi 1.0.0',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            const SizedBox(height: 24),
            Container(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Text(
                'Aplikasi Jurnal Mengajar mempermudah bapak/ibu guru dalam mencatat kehadiran siswa, materi pembelajaran yang diajarkan, serta mendokumentasikan kegiatan belajar-mengajar secara digital dan terintegrasi langsung dengan Supabase.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            const Text('Dikembangkan oleh Developer Jurnal Mengajar © 2026', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen size for responsiveness
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 800;

    Widget currentBody;
    switch (_selectedIndex) {
      case 0:
        currentBody = _buildDashboardView();
        break;
      case 1:
        currentBody = _buildJadwalView();
        break;
      case 2:
        currentBody = _buildJurnalView();
        break;
      case 3:
        currentBody = _buildTentangView();
        break;
      default:
        currentBody = _buildDashboardView();
    }

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Jurnal Mengajar', style: TextStyle(color: Colors.black87)),
              backgroundColor: Colors.white,
              elevation: 1,
              iconTheme: const IconThemeData(color: Colors.black87),
            ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebarPanel()),
      body: Row(
        children: [
          if (isDesktop) _buildSidebarPanel(),
          Expanded(
            child: Container(
              color: const Color(0xFFF5F8FC),
              child: currentBody,
            ),
          ),
        ],
      ),
    );
  }
}

// Mini Logo Painter for Sidebar
class _LogoPainterMini extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF1E40AF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.2),
      size.width * 0.15,
      gradient,
    );

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.35);
    path.cubicTo(
      size.width * 0.15, size.height * 0.4,
      size.width * 0.1, size.height * 0.55,
      size.width * 0.15, size.height * 0.75,
    );
    path.cubicTo(
      size.width * 0.25, size.height * 0.95,
      size.width * 0.75, size.height * 0.95,
      size.width * 0.85, size.height * 0.75,
    );
    path.cubicTo(
      size.width * 0.9, size.height * 0.55,
      size.width * 0.85, size.height * 0.4,
      size.width * 0.8, size.height * 0.35,
    );
    path.cubicTo(
      size.width * 0.75, size.height * 0.45,
      size.width * 0.25, size.height * 0.45,
      size.width * 0.2, size.height * 0.35,
    );
    path.close();

    canvas.drawPath(path, gradient);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Large Logo Painter for About Screen
class _LogoPainterLarge extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF1E40AF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.2),
      size.width * 0.15,
      gradient,
    );

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.35);
    path.cubicTo(
      size.width * 0.15, size.height * 0.4,
      size.width * 0.1, size.height * 0.55,
      size.width * 0.15, size.height * 0.75,
    );
    path.cubicTo(
      size.width * 0.25, size.height * 0.95,
      size.width * 0.75, size.height * 0.95,
      size.width * 0.85, size.height * 0.75,
    );
    path.cubicTo(
      size.width * 0.9, size.height * 0.55,
      size.width * 0.85, size.height * 0.4,
      size.width * 0.8, size.height * 0.35,
    );
    path.cubicTo(
      size.width * 0.75, size.height * 0.45,
      size.width * 0.25, size.height * 0.45,
      size.width * 0.2, size.height * 0.35,
    );
    path.close();

    canvas.drawPath(path, gradient);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}