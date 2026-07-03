import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _client = Supabase.instance.client;

  // Sidebar selected index
  // 0: Dashboard, 1: Jurnal Mengajar, 2: Jadwal Mengajar, 3: Jadwal Mingguan,
  // 4: Pengaturan, 5: Tentang Aplikasi
  // Master Data: 6: Periode, 7: Pelajaran, 8: Jam Pelajaran, 9: Kelas, 10: Guru
  int _selectedIndex = 0;

  bool _isLoading = true;

  // Jurnal detail state
  String? _selectedJournalId;
  bool _showDetailOnMobile = false;

  // --- JADWAL MENGAJAR STATE ---
  DateTime _selectedDateJadwal = DateTime.now();
  String? _selectedJadwalId;
  bool _showDetailJadwalOnMobile = false;
  String? _formJadwalPeriodeId;
  DateTime? _formJadwalTanggal;
  String? _formJadwalJamPelajaranId;
  String? _formJadwalKelasId;
  String? _formJadwalPelajaranId;
  String? _formJadwalGuruId;
  final _formJadwalCatatanCtrl = TextEditingController();
  bool _formJadwalAktif = true;

  // --- JADWAL MINGGUAN STATE ---
  String? _filterMingguanPeriodeId;
  String? _filterMingguanKelasId;
  String? _filterMingguanHari;
  String? _filterMingguanGuruId;
  bool _isFilterMingguanApplied = false;

  String? _selectedMingguanId;
  bool _showDetailMingguanOnMobile = false;
  String? _formMingguanPeriodeId;
  String? _formMingguanHari;
  String? _formMingguanJamPelajaranId;
  String? _formMingguanKelasId;
  String? _formMingguanPelajaranId;
  String? _formMingguanGuruId;
  final _formMingguanCatatanCtrl = TextEditingController();
  bool _formMingguanAktif = true;

  // --- PENGATURAN STATE ---
  String? _formSettingPeriodeId;
  int _formSettingBatasInput = 3;
  String? _buatJadwalPeriodeId;
  int _buatJadwalTahun = DateTime.now().year;
  int _buatJadwalBulan = DateTime.now().month;

  // --- PERIODE STATE ---
  String? _selectedPeriodeId;
  bool _showDetailPeriodeOnMobile = false;
  final _formPeriodeNamaCtrl = TextEditingController();
  bool _formPeriodeAktif = true;
  final _searchPeriodeCtrl = TextEditingController();

  // --- PELAJARAN STATE ---
  String? _selectedPelajaranId;
  bool _showDetailPelajaranOnMobile = false;
  final _formPelajaranNamaCtrl = TextEditingController();
  bool _formPelajaranAktif = true;
  final _searchPelajaranCtrl = TextEditingController();

  // --- JAM PELAJARAN STATE ---
  String? _selectedJamPelajaranId;
  bool _showDetailJamPelajaranOnMobile = false;
  final _formJamPelajaranKeCtrl = TextEditingController();
  final _formJamPelajaranPukulCtrl = TextEditingController();
  final _searchJamPelajaranCtrl = TextEditingController();

  // --- KELAS STATE ---
  String? _selectedKelasId;
  bool _showDetailKelasOnMobile = false;
  String? _formKelasPeriodeId;
  final _formKelasNamaCtrl = TextEditingController();
  final _formKelasJumlahSiswaCtrl = TextEditingController();
  final _searchKelasCtrl = TextEditingController();

  // --- GURU STATE ---
  String? _selectedGuruId;
  bool _showDetailGuruOnMobile = false;
  bool _showEditGuru = false;
  DateTime _selectedDateGuru = DateTime.now();
  final _formGuruNamaCtrl = TextEditingController();
  final _formGuruPanggilanCtrl = TextEditingController();
  final _formGuruJabatanCtrl = TextEditingController();
  final _formGuruAlamatCtrl = TextEditingController();
  final _formGuruTelpCtrl = TextEditingController();
  final _formGuruEmailCtrl = TextEditingController();
  final _formGuruFotoUrlCtrl = TextEditingController();
  final _searchGuruCtrl = TextEditingController();

  // Admin Profile
  Map<String, dynamic>? _adminData;

  // Stats
  int _totalJurnal = 0;
  int _totalJadwal = 0;
  int _totalApproval = 0;
  int _belumInput = 0;

  // Calendar state
  DateTime _selectedDate = DateTime.now();
  late DateTime _currentMonthStart;
  List<DateTime> _weekDays = [];

  // Indonesian day/month names
  final List<String> _monthNamesIndo = [
    '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  // Journals list (for approval view)
  List<Map<String, dynamic>> _journals = [];
  List<Map<String, dynamic>> _allJadwal = [];
  List<Map<String, dynamic>> _guruList = [];
  List<Map<String, dynamic>> _kelasList = [];
  List<Map<String, dynamic>> _pelajaranList = [];
  List<Map<String, dynamic>> _periodeList = [];
  List<Map<String, dynamic>> _jamPelajaranList = [];

  @override
  void initState() {
    super.initState();
    _currentMonthStart = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _generateWeekDays();
    _loadData();
    _loadSettings();
  }

  @override
  void dispose() {
    _formJadwalCatatanCtrl.dispose();
    _formMingguanCatatanCtrl.dispose();
    _formPeriodeNamaCtrl.dispose();
    _searchPeriodeCtrl.dispose();
    _formPelajaranNamaCtrl.dispose();
    _searchPelajaranCtrl.dispose();
    _formJamPelajaranKeCtrl.dispose();
    _formJamPelajaranPukulCtrl.dispose();
    _searchJamPelajaranCtrl.dispose();
    _formKelasNamaCtrl.dispose();
    _formKelasJumlahSiswaCtrl.dispose();
    _searchKelasCtrl.dispose();
    _formGuruNamaCtrl.dispose();
    _formGuruPanggilanCtrl.dispose();
    _formGuruJabatanCtrl.dispose();
    _formGuruAlamatCtrl.dispose();
    _formGuruTelpCtrl.dispose();
    _formGuruEmailCtrl.dispose();
    _formGuruFotoUrlCtrl.dispose();
    _searchGuruCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _formSettingPeriodeId = prefs.getString('active_periode_id');
        _formSettingBatasInput = prefs.getInt('batas_input_jurnal') ?? 3;
        _buatJadwalPeriodeId = _formSettingPeriodeId;
      });
    } catch (_) {}
  }

  void _generateWeekDays() {
    // Generate week starting from Sunday
    final today = _selectedDate;
    // Find the Sunday of this week
    final daysFromSunday = today.weekday % 7; // weekday: Mon=1..Sun=7, Sun=0
    final sunday = today.subtract(Duration(days: daysFromSunday));
    _weekDays = List.generate(7, (i) => sunday.add(Duration(days: i)));
  }

  void _navigateMonth(int direction) {
    setState(() {
      // Pindahkan selectedDate ke bulan yang dituju
      final newDate = DateTime(
        _selectedDate.year,
        _selectedDate.month + direction,
        1, // selalu mulai dari tanggal 1 saat ganti bulan
      );
      _selectedDate = newDate;
      _currentMonthStart = DateTime(newDate.year, newDate.month, 1);
      _generateWeekDays();
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;

      // Fetch admin profile
      final guruRes = await _client
          .from('guru')
          .select()
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (guruRes != null) {
        _adminData = guruRes;
      } else {
        _adminData = {
          'nama_lengkap': user.userMetadata?['full_name'] ?? 'Administrator',
          'jabatan': 'Administrator',
          'email': user.email,
          'foto_url': user.userMetadata?['avatar_url'],
        };
      }
      _adminData ??= {};
      _adminData!['jabatan'] = 'Administrator';

      // Stats dihitung satu kali saat load; untuk filter per tanggal
      // gunakan getter _computedXxx di bawah
      final journals = await _client
          .from('jurnal_mengajar')
          .select('*, jadwal_mengajar(*, kelas(*), pelajaran(*), jam_pelajaran(*), guru(*))')
          .order('tanggal', ascending: false);
      _journals = List<Map<String, dynamic>>.from(journals);

      final jadwal = await _client
          .from('jadwal_mengajar')
          .select('id, hari, tanggal, aktif, periode_id, guru_id, jam_pelajaran_id, kelas_id, pelajaran_id, kelas(*), pelajaran(*), jam_pelajaran(*), guru(*)');
      _allJadwal = List<Map<String, dynamic>>.from(jadwal);

      // Master data
      final guruListRes = await _client.from('guru').select();
      _guruList = List<Map<String, dynamic>>.from(guruListRes);

      dynamic kelasRes;
      try {
        kelasRes = await _client.from('kelas').select('*, periode(*)');
      } catch (_) {
        kelasRes = await _client.from('kelas').select();
      }
      _kelasList = List<Map<String, dynamic>>.from(kelasRes);

      final pelajaranRes = await _client.from('pelajaran').select();
      _pelajaranList = List<Map<String, dynamic>>.from(pelajaranRes);

      try {
        final periodeRes = await _client.from('periode').select();
        _periodeList = List<Map<String, dynamic>>.from(periodeRes);
      } catch (_) {}

      try {
        final jamRes = await _client.from('jam_pelajaran').select();
        _jamPelajaranList = List<Map<String, dynamic>>.from(jamRes);
      } catch (_) {}

      // Initialize default values for dropdowns
      if (_periodeList.isNotEmpty) {
        _formJadwalPeriodeId ??= _periodeList.first['id']?.toString();
        _formMingguanPeriodeId ??= _periodeList.first['id']?.toString();
        _buatJadwalPeriodeId ??= _periodeList.first['id']?.toString();
        _formSettingPeriodeId ??= _periodeList.first['id']?.toString();
      }
      if (_jamPelajaranList.isNotEmpty) {
        _formJadwalJamPelajaranId ??= _jamPelajaranList.first['id']?.toString();
        _formMingguanJamPelajaranId ??= _jamPelajaranList.first['id']?.toString();
      }
      if (_kelasList.isNotEmpty) {
        _formJadwalKelasId ??= _kelasList.first['id']?.toString();
        _formMingguanKelasId ??= _kelasList.first['id']?.toString();
      }
      if (_pelajaranList.isNotEmpty) {
        _formJadwalPelajaranId ??= _pelajaranList.first['id']?.toString();
        _formMingguanPelajaranId ??= _pelajaranList.first['id']?.toString();
      }
      if (_guruList.isNotEmpty) {
        _formJadwalGuruId ??= _guruList.first['id']?.toString();
        _formMingguanGuruId ??= _guruList.first['id']?.toString();
      }
    } catch (e) {
      debugPrint('Error loading admin data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _getDayNameIndo(int weekday) {
    const days = {
      1: 'Senin', 2: 'Selasa', 3: 'Rabu', 4: 'Kamis',
      5: 'Jumat', 6: 'Sabtu', 7: 'Minggu',
    };
    return days[weekday] ?? '';
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Aplikasi'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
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
          (r) => false,
        );
      }
    }
  }

  // ──────────────────────────────────────────────
  //  SIDEBAR
  // ──────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 240,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          // Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Image.asset(
              'assets/images/logo.png',
              height: 48,
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(indent: 16, endIndent: 16),
          const SizedBox(height: 8),

          // Main navigation + Master Data (scrollable agar tidak overflow)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sidebarItem(0, Icons.dashboard_rounded, 'Dashboard'),
                  _sidebarItem(1, Icons.check_circle_outline_rounded, 'Jurnal Mengajar'),
                  _sidebarItem(2, Icons.calendar_month_rounded, 'Jadwal Mengajar'),
                  _sidebarItem(3, Icons.view_week_rounded, 'Jadwal Mingguan'),
                  _sidebarItem(4, Icons.settings_rounded, 'Pengaturan'),
                  _sidebarItem(5, Icons.info_rounded, 'Tentang Aplikasi'),

                  const SizedBox(height: 8),
                  const Divider(indent: 16, endIndent: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text('Master Data',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                          letterSpacing: 0.5,
                        )),
                  ),
                  _sidebarItem(6, Icons.access_time_filled_rounded, 'Periode'),
                  _sidebarItem(7, Icons.book_rounded, 'Pelajaran'),
                  _sidebarItem(8, Icons.schedule_rounded, 'Jam Pelajaran'),
                  _sidebarItem(9, Icons.class_rounded, 'Kelas'),
                  _sidebarItem(10, Icons.school_rounded, 'Guru'),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          const Divider(indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
            title: Text('Keluar',
                style: GoogleFonts.poppins(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                )),
            onTap: _logout,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8EFF8) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 20,
                color: isSelected ? const Color(0xFF244178) : Colors.grey.shade500),
            const SizedBox(width: 12),
            Text(title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? const Color(0xFF244178) : Colors.grey.shade700,
                )),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  HEADER
  // ──────────────────────────────────────────────
  Widget _buildHeader(bool isDesktop) {
    final name = _adminData?['nama_lengkap'] ?? 'Administrator';
    final avatarUrl = _adminData?['foto_url'];

    final headerContent = Row(
      children: [
        if (!isDesktop)
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  )),
              Text('Administrator',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  )),
            ],
          ),
        ),
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white30,
          backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
          child: avatarUrl == null
              ? const Icon(Icons.person, color: Colors.white, size: 22)
              : null,
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 24 : 16,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF244178),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: isDesktop ? headerContent : SafeArea(bottom: false, child: headerContent),
    );
  }

  // ──────────────────────────────────────────────
  //  CALENDAR WIDGET
  // ──────────────────────────────────────────────
  Widget _buildCalendar() {
    final monthLabel =
        '${_monthNamesIndo[_currentMonthStart.month]} ${_currentMonthStart.year}';

    // Days in current week starting from Sunday
    final weekHeaders = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Color(0xFF244178)),
                onPressed: () => _navigateMonth(-1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Text(monthLabel,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xFF244178),
                  )),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Color(0xFF244178)),
                onPressed: () => _navigateMonth(1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Day headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekHeaders
                .map((d) => SizedBox(
                      width: 36,
                      child: Center(
                        child: Text(d,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            )),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 6),
          // Week days
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weekDays.map((day) {
              final isSelected = day.day == _selectedDate.day &&
                  day.month == _selectedDate.month &&
                  day.year == _selectedDate.year;
              final isToday = day.day == DateTime.now().day &&
                  day.month == DateTime.now().month &&
                  day.year == DateTime.now().year;

              return GestureDetector(
                onTap: () => setState(() {
                  _selectedDate = day;
                  _currentMonthStart = DateTime(day.year, day.month, 1);
                  _generateWeekDays();
                }),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF244178)
                        : isToday
                            ? const Color(0xFFBFD4F0)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text('${day.day}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.grey.shade800,
                        )),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── Computed stats berdasarkan _selectedDate ──────────────
  // Jurnal: jumlah jurnal pada tanggal yang dipilih
  int get _statJurnal {
    final dateStr = _selectedDate.toIso8601String().substring(0, 10);
    return _journals.where((j) => j['tanggal'] == dateStr).length;
  }

  // Jadwal: jumlah jadwal aktif pada hari yang dipilih
  int get _statJadwal {
    final dayName = _getDayNameIndo(_selectedDate.weekday);
    return _allJadwal.where((j) => j['hari'] == dayName && j['aktif'] == true).length;
  }

  // Approval: jurnal pending pada tanggal yang dipilih
  int get _statApproval {
    final dateStr = _selectedDate.toIso8601String().substring(0, 10);
    return _journals
        .where((j) => j['tanggal'] == dateStr && j['status_verifikasi'] == 'pending')
        .length;
  }

  // Belum Input: jadwal aktif hari itu yang belum ada jurnalnya
  int get _statBelumInput {
    final dateStr = _selectedDate.toIso8601String().substring(0, 10);
    final dayName = _getDayNameIndo(_selectedDate.weekday);
    final filledIds = _journals
        .where((j) => j['tanggal'] == dateStr)
        .map((j) => j['jadwal_id'])
        .toSet();
    final activeJadwal = _allJadwal
        .where((j) => j['hari'] == dayName && j['aktif'] == true)
        .toList();
    return activeJadwal.where((j) => !filledIds.contains(j['id'])).length;
  }

  // ──────────────────────────────────────────────
  //  STAT CARD
  // ──────────────────────────────────────────────
  Widget _buildStatCard(String number, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(number,
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                )),
            const SizedBox(height: 4),
            Text(label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: DASHBOARD
  // ──────────────────────────────────────────────
  Widget _buildDashboardView(bool isDesktop) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildCalendar(),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _buildStatCard('$_statJurnal', 'Jurnal'),
                _buildStatCard('$_statJadwal', 'Jadwal'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _buildStatCard('$_statApproval', 'Approval'),
                _buildStatCard('$_statBelumInput', 'Belum Input'),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: JURNAL MENGAJAR (Admin: approval) — Two-Panel Layout
  // ──────────────────────────────────────────────
  Widget _buildJurnalApprovalView() {
    final pending = _journals.where((j) => j['status_verifikasi'] == 'pending').toList();
    final verified = _journals.where((j) => j['status_verifikasi'] == 'verified').toList();
    final rejected = _journals.where((j) => j['status_verifikasi'] == 'rejected').toList();

    // Find selected journal
    Map<String, dynamic>? selectedJournal;
    if (_selectedJournalId != null) {
      try {
        selectedJournal = _journals.firstWhere((j) => j['id'] == _selectedJournalId);
      } catch (_) {}
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    // Mobile: show detail or list based on state
    if (!isWide && _showDetailOnMobile && selectedJournal != null) {
      return _buildJournalDetailPanel(selectedJournal, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jurnal Mengajar',
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF244178))),
                const SizedBox(height: 4),
                Text('Kelola dan validasi jurnal guru',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: Colors.grey.shade500)),
                const SizedBox(height: 14),
                // Stat chips
                Row(
                  children: [
                    _statChip('${_journals.length}', 'Total', const Color(0xFF244178)),
                    const SizedBox(width: 8),
                    _statChip('${pending.length}', 'Pending', Colors.orange.shade700),
                    const SizedBox(width: 8),
                    _statChip('${verified.length}', 'Valid', Colors.green.shade700),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          // Journal list
          Expanded(
            child: _journals.isEmpty
                ? _emptyState('Belum ada jurnal', Icons.book_outlined)
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (pending.isNotEmpty) ...[
                        _listSectionHeader('Menunggu Validasi', Colors.orange.shade700, Icons.pending_actions_rounded),
                        ...pending.map((j) => _journalListItem(j)),
                        const SizedBox(height: 8),
                      ],
                      if (verified.isNotEmpty) ...[
                        _listSectionHeader('Sudah Divalidasi', Colors.green.shade700, Icons.check_circle_rounded),
                        ...verified.map((j) => _journalListItem(j)),
                        const SizedBox(height: 8),
                      ],
                      if (rejected.isNotEmpty) ...[
                        _listSectionHeader('Ditolak', Colors.red.shade700, Icons.cancel_rounded),
                        ...rejected.map((j) => _journalListItem(j)),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: list panel
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          // Right: detail panel
          Expanded(
            child: selectedJournal == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.touch_app_rounded,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text('Pilih jurnal untuk melihat detail',
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: Colors.grey.shade400)),
                      ],
                    ),
                  )
                : _buildJournalDetailPanel(selectedJournal, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  Widget _statChip(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(count,
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(fontSize: 11, color: color)),
        ],
      ),
    );
  }

  Widget _listSectionHeader(String title, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                  letterSpacing: 0.3)),
        ],
      ),
    );
  }

  Widget _journalListItem(Map<String, dynamic> j) {
    final isSelected = j['id'] == _selectedJournalId;
    final status = j['status_verifikasi'] ?? 'pending';
    final jadwal = j['jadwal_mengajar'];
    final guru = jadwal?['guru'];
    final kelas = jadwal?['kelas']?['nama_kelas'] ?? '-';
    final mapel = jadwal?['pelajaran']?['nama_pelajaran'] ?? '-';
    final namaGuru = guru?['nama_lengkap'] ?? 'Guru';
    final fotoUrl = guru?['foto_url'];
    final sakit = j['sakit'] ?? 0;
    final izin = j['izin'] ?? 0;
    final alpha = j['alpha'] ?? 0;
    final tanggal = j['tanggal'] ?? '';

    Color statusColor;
    IconData statusIcon;
    if (status == 'verified') {
      statusColor = Colors.green.shade600;
      statusIcon = Icons.check_circle_rounded;
    } else if (status == 'rejected') {
      statusColor = Colors.red.shade600;
      statusIcon = Icons.cancel_rounded;
    } else {
      statusColor = Colors.orange.shade600;
      statusIcon = Icons.schedule_rounded;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedJournalId = j['id'];
          _showDetailOnMobile = true;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF244178) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: isSelected
                    ? const Color(0xFF244178).withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : const Color(0xFFD4E4F7),
                backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl) : null,
                child: fotoUrl == null
                    ? Icon(Icons.person_rounded,
                        color: isSelected ? Colors.white : const Color(0xFF244178),
                        size: 22)
                    : null,
              ),
              const SizedBox(width: 10),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(namaGuru,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text('$kelas  •  $mapel',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.75)
                              : Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        _absenChipSmall('S', '$sakit', isSelected),
                        const SizedBox(width: 4),
                        _absenChipSmall('I', '$izin', isSelected),
                        const SizedBox(width: 4),
                        _absenChipSmall('A', '$alpha', isSelected),
                        const Spacer(),
                        Text(tanggal,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.6)
                                  : Colors.grey.shade400,
                            )),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status icon
              Icon(statusIcon, color: isSelected ? Colors.white : statusColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _absenChipSmall(String label, String value, bool inverted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: inverted
            ? Colors.white.withValues(alpha: 0.15)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('$label:$value',
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: inverted ? Colors.white : Colors.grey.shade700,
          )),
    );
  }

  Widget _buildJournalDetailPanel(Map<String, dynamic> j, {required bool fullScreen}) {
    final status = j['status_verifikasi'] ?? 'pending';
    final isPending = status == 'pending';
    final isVerified = status == 'verified';
    final jadwal = j['jadwal_mengajar'];
    final guru = jadwal?['guru'];
    final kelas = jadwal?['kelas']?['nama_kelas'] ?? '-';
    final mapel = jadwal?['pelajaran']?['nama_pelajaran'] ?? '-';
    final namaGuru = guru?['nama_lengkap'] ?? 'Guru';
    final fotoUrl = guru?['foto_url'];
    final jamMulai = jadwal?['jam_pelajaran']?['jam_mulai']?.toString().substring(0, 5) ?? '';
    final jamSelesai = jadwal?['jam_pelajaran']?['jam_selesai']?.toString().substring(0, 5) ?? '';
    final tanggal = j['tanggal'] ?? '';
    final materi = j['materi'] ?? '-';
    final catatan = j['catatan'];
    final lampiranUrl = j['lampiran_url'];
    final sakit = j['sakit'] ?? 0;
    final izin = j['izin'] ?? 0;
    final alpha = j['alpha'] ?? 0;

    return Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          // Back button (mobile only)
          if (fullScreen)
            Container(
              color: const Color(0xFF244178),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        onPressed: () =>
                            setState(() => _showDetailOnMobile = false),
                      ),
                      Text('Detail Jurnal',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text('Tervalidasi',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero photo or gradient banner
                  Stack(
                    children: [
                      if (lampiranUrl != null)
                        Image.network(
                          lampiranUrl,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _detailBanner(),
                        )
                      else
                        _detailBanner(),
                      // Verified badge overlay (non-mobile)
                      if (!fullScreen && isVerified)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.green.shade600,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text('Tervalidasi',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      if (!fullScreen && status == 'rejected')
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.close_rounded,
                                    color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text('Ditolak',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Card body
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Guru info header
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: const Color(0xFFD4E4F7),
                              backgroundImage:
                                  fotoUrl != null ? NetworkImage(fotoUrl) : null,
                              child: fotoUrl == null
                                  ? const Icon(Icons.person_rounded,
                                      color: Color(0xFF244178), size: 26)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(namaGuru,
                                      style: GoogleFonts.poppins(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1E293B))),
                                  Text(kelas,
                                      style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF2563EB))),
                                  Text(mapel,
                                      style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(height: 1),
                        const SizedBox(height: 14),

                        // Date & Time row
                        Row(
                          children: [
                            Icon(Icons.calendar_today_rounded,
                                size: 15, color: Colors.grey.shade500),
                            const SizedBox(width: 6),
                            Text(tanggal,
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: Colors.grey.shade700)),
                            const SizedBox(width: 20),
                            if (jamMulai.isNotEmpty) ...[
                              Icon(Icons.access_time_rounded,
                                  size: 15, color: Colors.grey.shade500),
                              const SizedBox(width: 6),
                              Text('$jamMulai – $jamSelesai',
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, color: Colors.grey.shade700)),
                            ],
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Materi
                        Text('Materi Ajar',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500,
                                letterSpacing: 0.5)),
                        const SizedBox(height: 4),
                        Text(materi,
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: const Color(0xFF1E293B))),

                        if (catatan != null && catatan.toString().isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text('Catatan Kelas',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade500,
                                  letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text(catatan.toString(),
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  height: 1.5)),
                        ],

                        const SizedBox(height: 20),
                        const Divider(height: 1),
                        const SizedBox(height: 16),

                        // Attendance boxes
                        Row(
                          children: [
                            _absenBox('Sakit', '$sakit'),
                            const SizedBox(width: 10),
                            _absenBox('Izin', '$izin'),
                            const SizedBox(width: 10),
                            _absenBox('Alpha', '$alpha'),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Action buttons
                  if (isPending)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => _approveJurnal(j['id']),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF244178),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                elevation: 2,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Validasi',
                                      style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () => _rejectJurnal(j['id']),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.red.shade400),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cancel_outlined,
                                      color: Colors.red.shade500, size: 18),
                                  const SizedBox(width: 8),
                                  Text('Tolak',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.red.shade500)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: isVerified
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: isVerified
                                  ? Colors.green.shade200
                                  : Colors.red.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isVerified
                                  ? Icons.verified_rounded
                                  : Icons.cancel_rounded,
                              color: isVerified
                                  ? Colors.green.shade600
                                  : Colors.red.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isVerified ? 'Jurnal Sudah Divalidasi' : 'Jurnal Ditolak',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: isVerified
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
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
        ],
      ),
    );
  }

  Widget _detailBanner() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E40AF), Color(0xFF3B82F6), Color(0xFF60A5FA)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.library_books_rounded,
            size: 72, color: Colors.white30),
      ),
    );
  }

  Widget _absenBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8F0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFE4B5)),
        ),
        child: Column(
          children: [
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF92400E))),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFD97706))),
          ],
        ),
      ),
    );
  }

  Future<void> _approveJurnal(String? id) async {
    if (id == null) return;
    try {
      await _client
          .from('jurnal_mengajar')
          .update({'status_verifikasi': 'verified'}).eq('id', id);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('✅ Jurnal berhasil divalidasi!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error approving: $e');
    }
  }

  Future<void> _rejectJurnal(String? id) async {
    if (id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tolak Jurnal',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Yakin ingin menolak jurnal ini?',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            child: const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _client
            .from('jurnal_mengajar')
            .update({'status_verifikasi': 'rejected'}).eq('id', id);
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: const Text('Jurnal ditolak.'),
                backgroundColor: Colors.red.shade600),
          );
        }
      } catch (e) {
        debugPrint('Error rejecting: $e');
      }
    }
  }

  // ──────────────────────────────────────────────
  //  DATABASE CRUD METHODS
  // ──────────────────────────────────────────────

  /// Shows a user-friendly error dialog for Supabase errors.
  void _showDbError(String operation, Object error) {
    final errStr = error.toString();
    String message;
    String? hint;

    if (errStr.contains('42501') || errStr.contains('permission denied')) {
      message = 'Akses ditolak oleh database!';
      hint = 'RLS policy belum diatur. Jalankan SQL script dari file "fix_all_tables_rls.sql" yang ada di folder projek di Supabase → SQL Editor untuk mengaktifkan RLS dan hak akses pada semua tabel (periode, pelajaran, jam_pelajaran, kelas, guru, dll).';
    } else if (errStr.contains('23502') || errStr.contains('not null')) {
      message = 'Data tidak lengkap – ada kolom wajib yang kosong.';
      hint = errStr;
    } else if (errStr.contains('23503') || errStr.contains('foreign key')) {
      message = 'Referensi tidak valid – periksa Periode yang dipilih.';
      hint = errStr;
    } else if (errStr.contains('23505') || errStr.contains('unique')) {
      message = 'Data sudah ada – nomor/nama yang sama sudah terdaftar.';
      hint = errStr;
    } else {
      message = 'Gagal $operation ke database.';
      hint = errStr;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Error $operation',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              if (hint != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(hint,
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade700)),
                ),
              ]
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF244178), foregroundColor: Colors.white),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // --- PERIODE CRUD ---
  Future<void> _savePeriode() async {
    final name = _formPeriodeNamaCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      if (_selectedPeriodeId == null) {
        try {
          await _client.from('periode').insert({'nama_periode': name, 'aktif': _formPeriodeAktif});
        } catch (_) {
          await _client.from('periode').insert({'nama': name, 'aktif': _formPeriodeAktif});
        }
      } else {
        try {
          await _client.from('periode').update({'nama_periode': name, 'aktif': _formPeriodeAktif}).eq('id', _selectedPeriodeId!);
        } catch (_) {
          await _client.from('periode').update({'nama': name, 'aktif': _formPeriodeAktif}).eq('id', _selectedPeriodeId!);
        }
      }
      await _loadData();
      setState(() {
        _selectedPeriodeId = null;
        _showDetailPeriodeOnMobile = false;
        _formPeriodeNamaCtrl.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Periode berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving periode: $e');
      if (mounted) _showDbError('Simpan Periode', e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePeriode(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Periode', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus periode ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('periode').delete().eq('id', id);
        await _loadData();
        setState(() {
          _selectedPeriodeId = null;
          _showDetailPeriodeOnMobile = false;
          _formPeriodeNamaCtrl.clear();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Periode berhasil dihapus.'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        debugPrint('Error deleting: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- PELAJARAN CRUD ---
  Future<void> _savePelajaran() async {
    final name = _formPelajaranNamaCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      if (_selectedPelajaranId == null) {
        try {
          await _client.from('pelajaran').insert({'nama_pelajaran': name, 'aktif': _formPelajaranAktif});
        } catch (_) {
          await _client.from('pelajaran').insert({'nama': name, 'aktif': _formPelajaranAktif});
        }
      } else {
        try {
          await _client.from('pelajaran').update({'nama_pelajaran': name, 'aktif': _formPelajaranAktif}).eq('id', _selectedPelajaranId!);
        } catch (_) {
          await _client.from('pelajaran').update({'nama': name, 'aktif': _formPelajaranAktif}).eq('id', _selectedPelajaranId!);
        }
      }
      await _loadData();
      setState(() {
        _selectedPelajaranId = null;
        _showDetailPelajaranOnMobile = false;
        _formPelajaranNamaCtrl.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Pelajaran berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving pelajaran: $e');
      if (mounted) _showDbError('Simpan Pelajaran', e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePelajaran(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Pelajaran', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus pelajaran ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('pelajaran').delete().eq('id', id);
        await _loadData();
        setState(() {
          _selectedPelajaranId = null;
          _showDetailPelajaranOnMobile = false;
          _formPelajaranNamaCtrl.clear();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Pelajaran berhasil dihapus.'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        debugPrint('Error deleting: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- JAM PELAJARAN CRUD ---
  Future<void> _saveJamPelajaran() async {
    final jamKeStr = _formJamPelajaranKeCtrl.text.trim();
    final pukul = _formJamPelajaranPukulCtrl.text.trim();

    if (jamKeStr.isEmpty || pukul.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Jam Ke dan Pukul harus diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final jamKe = int.tryParse(jamKeStr);
    if (jamKe == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Jam Ke harus berupa angka!'), backgroundColor: Colors.orange),
      );
      return;
    }

    // Accept formats: HH.MM - HH.MM  or  HH:MM - HH:MM  or  HH.MM-HH.MM
    final parts = pukul.split(RegExp(r'\s*-\s*'));
    if (parts.length != 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Format Pukul salah! Gunakan: 07.00 - 07.45'), backgroundColor: Colors.orange),
      );
      return;
    }

    String formatTime(String timeStr) {
      // Normalize separator to colon
      final normalized = timeStr.trim().replaceAll('.', ':');
      final colonCount = ':'.allMatches(normalized).length;
      if (colonCount == 0) return '$normalized:00:00';
      if (colonCount == 1) return '$normalized:00';
      return normalized;
    }

    final jamMulai = formatTime(parts[0]);
    final jamSelesai = formatTime(parts[1]);

    setState(() => _isLoading = true);
    try {
      final data = {
        'jam_ke': jamKe,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
      };

      if (_selectedJamPelajaranId == null) {
        await _client.from('jam_pelajaran').insert(data);
      } else {
        await _client.from('jam_pelajaran').update(data).eq('id', _selectedJamPelajaranId!);
      }

      await _loadData();
      if (mounted) {
        setState(() {
          _selectedJamPelajaranId = null;
          _showDetailJamPelajaranOnMobile = false;
          _formJamPelajaranKeCtrl.clear();
          _formJamPelajaranPukulCtrl.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Jam Pelajaran berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving jam pelajaran: $e');
      if (mounted) _showDbError('Simpan Jam Pelajaran', e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteJamPelajaran(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Jam Pelajaran', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus jam pelajaran ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('jam_pelajaran').delete().eq('id', id);
        await _loadData();
        setState(() {
          _selectedJamPelajaranId = null;
          _showDetailJamPelajaranOnMobile = false;
          _formJamPelajaranKeCtrl.clear();
          _formJamPelajaranPukulCtrl.clear();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Jam Pelajaran berhasil dihapus!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        debugPrint('Error deleting jam pelajaran: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Gagal menghapus: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- KELAS CRUD ---
  Future<void> _saveKelas() async {
    final nama = _formKelasNamaCtrl.text.trim();
    final jmlSiswaStr = _formKelasJumlahSiswaCtrl.text.trim();
    final periodeId = _formKelasPeriodeId;

    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Nama kelas harus diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (periodeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Pilih periode terlebih dahulu!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final jmlSiswa = int.tryParse(jmlSiswaStr) ?? 0;

    setState(() => _isLoading = true);
    try {
      // Try with jumlah_siswa first; fall back without it if column doesn't exist
      final data = <String, dynamic>{
        'nama_kelas': nama,
        'periode_id': periodeId,
      };
      if (jmlSiswaStr.isNotEmpty) data['jumlah_siswa'] = jmlSiswa;

      if (_selectedKelasId == null) {
        await _client.from('kelas').insert(data);
      } else {
        await _client.from('kelas').update(data).eq('id', _selectedKelasId!);
      }

      await _loadData();
      if (mounted) {
        setState(() {
          _selectedKelasId = null;
          _showDetailKelasOnMobile = false;
          _formKelasNamaCtrl.clear();
          _formKelasJumlahSiswaCtrl.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Kelas berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving kelas: $e');
      if (mounted) _showDbError('Simpan Kelas', e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteKelas(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Kelas', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus kelas ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('kelas').delete().eq('id', id);
        await _loadData();
        if (mounted) {
          setState(() {
            _selectedKelasId = null;
            _showDetailKelasOnMobile = false;
            _formKelasNamaCtrl.clear();
            _formKelasJumlahSiswaCtrl.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Kelas berhasil dihapus!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        debugPrint('Error deleting kelas: $e');
        if (mounted) _showDbError('Hapus Kelas', e);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // --- GURU CRUD ---
  Future<void> _saveGuru() async {
    final nama = _formGuruNamaCtrl.text.trim();
    final panggilan = _formGuruPanggilanCtrl.text.trim();
    final jabatan = _formGuruJabatanCtrl.text.trim();
    final telp = _formGuruTelpCtrl.text.trim();
    final email = _formGuruEmailCtrl.text.trim();
    final alamat = _formGuruAlamatCtrl.text.trim();
    final foto = _formGuruFotoUrlCtrl.text.trim();

    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Nama Lengkap harus diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (jabatan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Jabatan harus diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Email harus diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final data = <String, dynamic>{
        'nama_lengkap': nama,
        'jabatan': jabatan,
        'email': email,
      };
      if (panggilan.isNotEmpty) data['nama_panggilan'] = panggilan;
      if (telp.isNotEmpty) data['no_telp'] = telp;
      if (alamat.isNotEmpty) data['alamat'] = alamat;
      if (foto.isNotEmpty) data['foto_url'] = foto;

      if (_selectedGuruId == null) {
        // Insert new guru – note: auth_user_id is required in schema for some setups
        // We do not set it here since admin is creating a profile entry without auth
        await _client.from('guru').insert(data);
      } else {
        await _client.from('guru').update(data).eq('id', _selectedGuruId!);
      }

      await _loadData();
      if (mounted) {
        setState(() {
          _showEditGuru = false;
          if (_selectedGuruId == null) _showDetailGuruOnMobile = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Data Guru berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving guru: $e');
      if (mounted) _showDbError('Simpan Guru', e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteGuru(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Data Guru', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus data guru ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('guru').delete().eq('id', id);
        await _loadData();
        if (mounted) {
          setState(() {
            _selectedGuruId = null;
            _showDetailGuruOnMobile = false;
            _showEditGuru = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Data Guru berhasil dihapus!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        debugPrint('Error deleting guru: $e');
        if (mounted) _showDbError('Hapus Guru', e);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // --- JADWAL MENGAJAR CRUD ---
  Future<void> _saveJadwalMengajar() async {
    if (_formJadwalPeriodeId == null ||
        _formJadwalJamPelajaranId == null ||
        _formJadwalKelasId == null ||
        _formJadwalPelajaranId == null ||
        _formJadwalGuruId == null) return;

    final date = _formJadwalTanggal ?? _selectedDateJadwal;
    final dayName = _getDayNameIndo(date.weekday);

    final data = {
      'periode_id': _formJadwalPeriodeId,
      'jam_pelajaran_id': _formJadwalJamPelajaranId,
      'kelas_id': _formJadwalKelasId,
      'pelajaran_id': _formJadwalPelajaranId,
      'guru_id': _formJadwalGuruId,
      'catatan': _formJadwalCatatanCtrl.text.trim(),
      'aktif': _formJadwalAktif,
      'hari': dayName,
      'tanggal': date.toIso8601String().substring(0, 10),
    };

    setState(() => _isLoading = true);
    try {
      if (_selectedJadwalId == null) {
        try {
          await _client.from('jadwal_mengajar').insert(data);
        } catch (_) {
          data.remove('tanggal');
          await _client.from('jadwal_mengajar').insert(data);
        }
      } else {
        try {
          await _client.from('jadwal_mengajar').update(data).eq('id', _selectedJadwalId!);
        } catch (_) {
          data.remove('tanggal');
          await _client.from('jadwal_mengajar').update(data).eq('id', _selectedJadwalId!);
        }
      }
      await _loadData();
      setState(() {
        _selectedJadwalId = null;
        _showDetailJadwalOnMobile = false;
        _formJadwalCatatanCtrl.clear();
        // Navigate calendar to the saved date so the entry is visible immediately
        _selectedDateJadwal = date;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Jadwal berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving jadwal: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteJadwal(String id, bool isJadwalMengajar) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Jadwal', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _client.from('jadwal_mengajar').delete().eq('id', id);
        await _loadData();
        setState(() {
          if (isJadwalMengajar) {
            _selectedJadwalId = null;
            _showDetailJadwalOnMobile = false;
            _formJadwalCatatanCtrl.clear();
          } else {
            _selectedMingguanId = null;
            _showDetailMingguanOnMobile = false;
            _formMingguanCatatanCtrl.clear();
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🗑️ Jadwal berhasil dihapus.'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        debugPrint('Error deleting: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- JADWAL MINGGUAN CRUD ---
  Future<void> _saveJadwalMingguan() async {
    if (_formMingguanPeriodeId == null ||
        _formMingguanHari == null ||
        _formMingguanJamPelajaranId == null ||
        _formMingguanKelasId == null ||
        _formMingguanPelajaranId == null ||
        _formMingguanGuruId == null) return;

    final data = {
      'periode_id': _formMingguanPeriodeId,
      'hari': _formMingguanHari,
      'jam_pelajaran_id': _formMingguanJamPelajaranId,
      'kelas_id': _formMingguanKelasId,
      'pelajaran_id': _formMingguanPelajaranId,
      'guru_id': _formMingguanGuruId,
      'catatan': _formMingguanCatatanCtrl.text.trim(),
      'aktif': _formMingguanAktif,
      'tanggal': null,
    };

    setState(() => _isLoading = true);
    try {
      if (_selectedMingguanId == null) {
        try {
          await _client.from('jadwal_mengajar').insert(data);
        } catch (_) {
          data.remove('tanggal');
          await _client.from('jadwal_mengajar').insert(data);
        }
      } else {
        try {
          await _client.from('jadwal_mengajar').update(data).eq('id', _selectedMingguanId!);
        } catch (_) {
          data.remove('tanggal');
          await _client.from('jadwal_mengajar').update(data).eq('id', _selectedMingguanId!);
        }
      }
      await _loadData();
      setState(() {
        _selectedMingguanId = null;
        _showDetailMingguanOnMobile = false;
        _formMingguanCatatanCtrl.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Jadwal Mingguan berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving jadwal mingguan: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- PENGATURAN CRUD ---
  Future<void> _savePengaturanSettings() async {
    if (_formSettingPeriodeId == null) return;
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('active_periode_id', _formSettingPeriodeId!);
      await prefs.setInt('batas_input_jurnal', _formSettingBatasInput);
      
      setState(() {
        _buatJadwalPeriodeId = _formSettingPeriodeId;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Pengaturan berhasil disimpan!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Error saving settings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generateJadwalBulk() async {
    if (_buatJadwalPeriodeId == null) return;
    setState(() => _isLoading = true);
    try {
      final daysInMonth = DateTime(_buatJadwalTahun, _buatJadwalBulan + 1, 0).day;
      final List<Map<String, dynamic>> newSchedules = [];

      final templates = _allJadwal.where((j) => j['aktif'] == true && j['tanggal'] == null).toList();

      for (int day = 1; day <= daysInMonth; day++) {
        final date = DateTime(_buatJadwalTahun, _buatJadwalBulan, day);
        final dayName = _getDayNameIndo(date.weekday);

        final matching = templates.where((t) => t['hari'] == dayName).toList();
        for (final t in matching) {
          newSchedules.add({
            'periode_id': _buatJadwalPeriodeId,
            'hari': dayName,
            'jam_pelajaran_id': t['jam_pelajaran_id'] ?? t['jam_pelajaran']?['id'],
            'kelas_id': t['kelas_id'] ?? t['kelas']?['id'],
            'pelajaran_id': t['pelajaran_id'] ?? t['pelajaran']?['id'],
            'guru_id': t['guru_id'] ?? t['guru']?['id'],
            'catatan': t['catatan'] ?? '',
            'aktif': true,
            'tanggal': '${_buatJadwalTahun}-${_buatJadwalBulan.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
          });
        }
      }

      if (newSchedules.isNotEmpty) {
        try {
          await _client.from('jadwal_mengajar').insert(newSchedules);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gagal: Kolom tanggal tidak didukung di tabel jadwal_mengajar.'), backgroundColor: Colors.red),
            );
          }
          return;
        }
      }

      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Berhasil membuat ${newSchedules.length} jadwal untuk bulan ${_monthNamesIndo[_buatJadwalBulan]} $_buatJadwalTahun'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error generating jadwal: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildJadwalMengajarView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    // Filter schedules by the specific selected date
    final selectedDateStr = _selectedDateJadwal.toIso8601String().substring(0, 10);
    final schedulesForDay = _allJadwal.where((j) => j['tanggal'] != null && j['tanggal'].toString().substring(0, 10) == selectedDateStr).toList();

    // Find selected item
    Map<String, dynamic>? selectedItem;
    if (_selectedJadwalId != null) {
      try {
        selectedItem = _allJadwal.firstWhere((j) => j['id']?.toString() == _selectedJadwalId);
      } catch (_) {}
    }

    if (!isWide && _showDetailJadwalOnMobile) {
      return _buildJadwalFormPanel(selectedItem, isJadwalMengajar: true, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          // Header with Title and Add Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Jadwal Mengajar',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedJadwalId = null;
                          _formJadwalTanggal = _selectedDateJadwal;
                          if (_periodeList.isNotEmpty) _formJadwalPeriodeId = _periodeList.first['id']?.toString();
                          if (_jamPelajaranList.isNotEmpty) _formJadwalJamPelajaranId = _jamPelajaranList.first['id']?.toString();
                          if (_kelasList.isNotEmpty) _formJadwalKelasId = _kelasList.first['id']?.toString();
                          if (_pelajaranList.isNotEmpty) _formJadwalPelajaranId = _pelajaranList.first['id']?.toString();
                          if (_guruList.isNotEmpty) _formJadwalGuruId = _guruList.first['id']?.toString();
                          _formJadwalCatatanCtrl.clear();
                          _formJadwalAktif = true;
                          _showDetailJadwalOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Calendar view strip
                _buildJadwalCalendarStrip(),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          // Schedule list
          Expanded(
            child: schedulesForDay.isEmpty
                ? _emptyState('Tidak ada jadwal untuk hari ini', Icons.calendar_today_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    itemCount: schedulesForDay.length,
                    itemBuilder: (ctx, idx) {
                      final j = schedulesForDay[idx];
                      final isSelected = j['id']?.toString() == _selectedJadwalId;
                      final kelas = j['kelas']?['nama_kelas'] ?? '-';
                      final mapel = j['pelajaran']?['nama_pelajaran'] ?? '-';
                      final jam = j['jam_pelajaran'];
                      final jamMulai = jam?['jam_mulai']?.toString().substring(0, 5) ?? '';
                      final jamSelesai = jam?['jam_selesai']?.toString().substring(0, 5) ?? '';
                      final guruName = j['guru']?['nama_lengkap'] ?? j['guru_id'] ?? '-';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedJadwalId = j['id']?.toString();
                            _formJadwalPeriodeId = j['periode_id']?.toString() ?? (j['periode']?['id']?.toString());
                            _formJadwalTanggal = j['tanggal'] != null ? DateTime.tryParse(j['tanggal']) : _selectedDateJadwal;
                            _formJadwalJamPelajaranId = j['jam_pelajaran_id']?.toString() ?? (j['jam_pelajaran']?['id']?.toString());
                            _formJadwalKelasId = j['kelas_id']?.toString() ?? (j['kelas']?['id']?.toString());
                            _formJadwalPelajaranId = j['pelajaran_id']?.toString() ?? (j['pelajaran']?['id']?.toString());
                            _formJadwalGuruId = j['guru_id']?.toString() ?? (j['guru']?['id']?.toString());
                            _formJadwalCatatanCtrl.text = j['catatan'] ?? '';
                            _formJadwalAktif = j['aktif'] ?? true;
                            _showDetailJadwalOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF244178) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Icon(Icons.school, color: isSelected ? Colors.white : const Color(0xFF244178)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$kelas - $mapel',
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                                    const SizedBox(height: 3),
                                    Text(guruName,
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: isSelected ? Colors.white70 : Colors.grey.shade600)),
                                    const SizedBox(height: 2),
                                    Text('$jamMulai - $jamSelesai',
                                        style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected ? Colors.white60 : const Color(0xFF2563EB))),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildJadwalFormPanel(selectedItem, isJadwalMengajar: true, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  // ──────────────────────────────────────────────
  //  VIEW: JADWAL MINGGUAN
  // ──────────────────────────────────────────────
  Widget _buildJadwalMingguan() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    // Filter schedules
    List<Map<String, dynamic>> filteredList = _allJadwal.where((j) => j['tanggal'] == null).toList();
    if (_isFilterMingguanApplied) {
      if (_filterMingguanPeriodeId != null) {
        filteredList = filteredList.where((j) => (j['periode_id']?.toString() == _filterMingguanPeriodeId || j['periode']?['id']?.toString() == _filterMingguanPeriodeId)).toList();
      }
      if (_filterMingguanKelasId != null) {
        filteredList = filteredList.where((j) => (j['kelas_id']?.toString() == _filterMingguanKelasId || j['kelas']?['id']?.toString() == _filterMingguanKelasId)).toList();
      }
      if (_filterMingguanHari != null) {
        filteredList = filteredList.where((j) => j['hari'] == _filterMingguanHari).toList();
      }
      if (_filterMingguanGuruId != null) {
        filteredList = filteredList.where((j) => (j['guru_id']?.toString() == _filterMingguanGuruId || j['guru']?['id']?.toString() == _filterMingguanGuruId)).toList();
      }
    }

    // Find selected item
    Map<String, dynamic>? selectedItem;
    if (_selectedMingguanId != null) {
      try {
        selectedItem = _allJadwal.firstWhere((j) => j['id']?.toString() == _selectedMingguanId);
      } catch (_) {}
    }

    if (!isWide && _showDetailMingguanOnMobile) {
      return _buildJadwalFormPanel(selectedItem, isJadwalMengajar: false, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          // Header with Title and Add Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Jadwal Mingguan',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedMingguanId = null;
                          _formMingguanHari = 'Senin';
                          if (_periodeList.isNotEmpty) _formMingguanPeriodeId = _periodeList.first['id']?.toString();
                          if (_jamPelajaranList.isNotEmpty) _formMingguanJamPelajaranId = _jamPelajaranList.first['id']?.toString();
                          if (_kelasList.isNotEmpty) _formMingguanKelasId = _kelasList.first['id']?.toString();
                          if (_pelajaranList.isNotEmpty) _formMingguanPelajaranId = _pelajaranList.first['id']?.toString();
                          if (_guruList.isNotEmpty) _formMingguanGuruId = _guruList.first['id']?.toString();
                          _formMingguanCatatanCtrl.clear();
                          _formMingguanAktif = true;
                          _showDetailMingguanOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Collapsible Filter Panel
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: Text('Filter :', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    children: [
                      // Periode Dropdown
                      _dropdownField(
                        label: 'Periode',
                        value: _filterMingguanPeriodeId,
                        items: _periodeList.map((p) => DropdownMenuItem(
                          value: p['id']?.toString(),
                          child: Text(p['nama_periode'] ?? p['nama'] ?? p['id'] ?? '-'),
                        )).toList(),
                        onChanged: (val) => setState(() => _filterMingguanPeriodeId = val),
                      ),
                      const SizedBox(height: 8),
                      // Kelas Dropdown
                      _dropdownField(
                        label: 'Kelas',
                        value: _filterMingguanKelasId,
                        items: _kelasList.map((k) => DropdownMenuItem(
                          value: k['id']?.toString(),
                          child: Text(k['nama_kelas'] ?? '-'),
                        )).toList(),
                        onChanged: (val) => setState(() => _filterMingguanKelasId = val),
                      ),
                      const SizedBox(height: 8),
                      // Hari Dropdown
                      _dropdownField(
                        label: 'Hari',
                        value: _filterMingguanHari,
                        items: const [
                          DropdownMenuItem(value: 'Senin', child: Text('Senin')),
                          DropdownMenuItem(value: 'Selasa', child: Text('Selasa')),
                          DropdownMenuItem(value: 'Rabu', child: Text('Rabu')),
                          DropdownMenuItem(value: 'Kamis', child: Text('Kamis')),
                          DropdownMenuItem(value: 'Jumat', child: Text('Jumat')),
                          DropdownMenuItem(value: 'Sabtu', child: Text('Sabtu')),
                        ],
                        onChanged: (val) => setState(() => _filterMingguanHari = val),
                      ),
                      const SizedBox(height: 8),
                      // Guru Dropdown
                      _dropdownField(
                        label: 'Guru',
                        value: _filterMingguanGuruId,
                        items: _guruList.map((g) => DropdownMenuItem(
                          value: g['id']?.toString(),
                          child: Text(g['nama_lengkap'] ?? '-'),
                        )).toList(),
                        onChanged: (val) => setState(() => _filterMingguanGuruId = val),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isFilterMingguanApplied = true;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF244178),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('Tampilkan Data', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          // Schedule list
          Expanded(
            child: filteredList.isEmpty
                ? _emptyState('Tidak ada jadwal mingguan', Icons.calendar_view_week_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    itemCount: filteredList.length,
                    itemBuilder: (ctx, idx) {
                      final j = filteredList[idx];
                      final isSelected = j['id']?.toString() == _selectedMingguanId;
                      final kelas = j['kelas']?['nama_kelas'] ?? '-';
                      final mapel = j['pelajaran']?['nama_pelajaran'] ?? '-';
                      final jam = j['jam_pelajaran'];
                      final jamMulai = jam?['jam_mulai']?.toString().substring(0, 5) ?? '';
                      final jamSelesai = jam?['jam_selesai']?.toString().substring(0, 5) ?? '';
                      final guruName = j['guru']?['nama_lengkap'] ?? j['guru_id'] ?? '-';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedMingguanId = j['id']?.toString();
                            _formMingguanPeriodeId = j['periode_id']?.toString() ?? (j['periode']?['id']?.toString());
                            _formMingguanHari = j['hari'] ?? 'Senin';
                            _formMingguanJamPelajaranId = j['jam_pelajaran_id']?.toString() ?? (j['jam_pelajaran']?['id']?.toString());
                            _formMingguanKelasId = j['kelas_id']?.toString() ?? (j['kelas']?['id']?.toString());
                            _formMingguanPelajaranId = j['pelajaran_id']?.toString() ?? (j['pelajaran']?['id']?.toString());
                            _formMingguanGuruId = j['guru_id']?.toString() ?? (j['guru']?['id']?.toString());
                            _formMingguanCatatanCtrl.text = j['catatan'] ?? '';
                            _formMingguanAktif = j['aktif'] ?? true;
                            _showDetailMingguanOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF244178) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Icon(Icons.calendar_month, color: isSelected ? Colors.white : const Color(0xFF244178)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$kelas - $mapel',
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                                    const SizedBox(height: 3),
                                    Text('${j['hari']}  •  $guruName',
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: isSelected ? Colors.white70 : Colors.grey.shade600)),
                                    const SizedBox(height: 2),
                                    Text('$jamMulai - $jamSelesai',
                                        style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected ? Colors.white60 : const Color(0xFF2563EB))),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildJadwalFormPanel(selectedItem, isJadwalMengajar: false, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  // ──────────────────────────────────────────────
  //  VIEW: GURU (Master Data)
  // ──────────────────────────────────────────────
  Widget _buildGuruView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    final query = _searchGuruCtrl.text.toLowerCase();
    final filtered = _guruList.where((g) {
      final name = (g['nama_lengkap'] ?? '').toString().toLowerCase();
      final callName = (g['nama_panggilan'] ?? '').toString().toLowerCase();
      final job = (g['jabatan'] ?? '').toString().toLowerCase();
      return name.contains(query) || callName.contains(query) || job.contains(query);
    }).toList();

    Map<String, dynamic>? selectedItem;
    if (_selectedGuruId != null) {
      try {
        selectedItem = _guruList.firstWhere((g) => g['id']?.toString() == _selectedGuruId);
      } catch (_) {}
    }

    if (!isWide && _showDetailGuruOnMobile) {
      if (_showEditGuru || selectedItem == null) {
        return _buildGuruFormPanel(selectedItem, fullScreen: true);
      } else {
        return _buildGuruDetailPanel(selectedItem, fullScreen: true);
      }
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data Guru',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedGuruId = null;
                          _showEditGuru = true;
                          _formGuruNamaCtrl.clear();
                          _formGuruPanggilanCtrl.clear();
                          _formGuruJabatanCtrl.clear();
                          _formGuruAlamatCtrl.clear();
                          _formGuruTelpCtrl.clear();
                          _formGuruEmailCtrl.clear();
                          _formGuruFotoUrlCtrl.clear();
                          _showDetailGuruOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchGuruCtrl,
                  decoration: InputDecoration(
                    hintText: 'Pencarian',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: filtered.isEmpty
                ? _emptyState('Guru tidak ditemukan', Icons.school_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final g = filtered[idx];
                      final isSelected = g['id']?.toString() == _selectedGuruId;
                      final name = g['nama_lengkap'] ?? '-';
                      final job = g['jabatan'] ?? 'Guru';
                      final foto = g['foto_url'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGuruId = g['id']?.toString();
                            _showEditGuru = false;
                            
                            _formGuruNamaCtrl.text = name.toString();
                            _formGuruPanggilanCtrl.text = (g['nama_panggilan'] ?? '').toString();
                            _formGuruJabatanCtrl.text = job.toString();
                            _formGuruAlamatCtrl.text = (g['alamat'] ?? '').toString();
                            _formGuruTelpCtrl.text = (g['no_telp'] ?? '').toString();
                            _formGuruEmailCtrl.text = (g['email'] ?? '').toString();
                            _formGuruFotoUrlCtrl.text = (foto ?? '').toString();
                            
                            _showDetailGuruOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                backgroundImage: foto != null && foto.toString().trim().isNotEmpty ? NetworkImage(foto) : null,
                                child: (foto == null || foto.toString().trim().isEmpty) ? const Icon(Icons.person, color: Color(0xFF244178)) : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name.toString(),
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                                    const SizedBox(height: 2),
                                    Text(job.toString(),
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: isSelected ? Colors.white70 : Colors.grey.shade500)),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      Widget rightPanel;
      if (_showEditGuru || selectedItem == null) {
        rightPanel = _buildGuruFormPanel(selectedItem, fullScreen: false);
      } else {
        rightPanel = _buildGuruDetailPanel(selectedItem, fullScreen: false);
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: rightPanel),
        ],
      );
    }

    return listPanel;
  }

  Widget _buildGuruDetailPanel(Map<String, dynamic> guru, {required bool fullScreen}) {
    final name = guru['nama_lengkap'] ?? '-';
    final job = guru['jabatan'] ?? 'Guru';
    final callName = guru['nama_panggilan'];
    final phone = guru['no_telp'] ?? '-';
    final email = guru['email'] ?? '-';
    final address = guru['alamat'] ?? '-';
    final foto = guru['foto_url'];

    // 1. Calendar strip for Guru Detail View
    final monthLabel = '${_monthNamesIndo[_selectedDateGuru.month]} ${_selectedDateGuru.year}';
    final weekHeaders = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    final daysFromSunday = _selectedDateGuru.weekday % 7;
    final sunday = _selectedDateGuru.subtract(Duration(days: daysFromSunday));
    final weekDays = List.generate(7, (i) => sunday.add(Duration(days: i)));

    // 2. Filter Teacher schedules for the selected day
    final dayName = _getDayNameIndo(_selectedDateGuru.weekday);
    final teacherSchedules = _allJadwal.where((j) {
      final matchesGuru = j['guru_id']?.toString() == guru['id']?.toString();
      final matchesDay = j['hari']?.toString() == dayName;
      return matchesGuru && matchesDay;
    }).toList();

    // 3. Filter Teacher journals
    final teacherJournals = _journals.where((j) {
      final schedule = j['jadwal_mengajar'];
      final matchesGuru = j['guru_id']?.toString() == guru['id']?.toString() ||
          schedule?['guru_id']?.toString() == guru['id']?.toString();
      return matchesGuru;
    }).toList();

    Widget detailContent = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFD4E4F7),
                  backgroundImage: foto != null && foto.toString().trim().isNotEmpty ? NetworkImage(foto) : null,
                  child: (foto == null || foto.toString().trim().isEmpty)
                      ? const Icon(Icons.person, size: 50, color: Color(0xFF244178))
                      : null,
                ),
                const SizedBox(height: 14),
                Text(name.toString(),
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(job.toString(),
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                if (callName != null && callName.toString().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(callName.toString(),
                      style: GoogleFonts.poppins(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey.shade500)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Contact Details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.phone_iphone_rounded, color: Color(0xFF244178), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(phone.toString(),
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.email_outlined, color: Color(0xFF244178), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(email.toString(),
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFF244178), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(address.toString(),
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(thickness: 1),
          const SizedBox(height: 14),

          // Horizontal Calendar Strip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Color(0xFF244178)),
                onPressed: () => setState(() {
                  _selectedDateGuru = DateTime(_selectedDateGuru.year, _selectedDateGuru.month - 1, _selectedDateGuru.day);
                }),
              ),
              Text(monthLabel,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF244178))),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Color(0xFF244178)),
                onPressed: () => setState(() {
                  _selectedDateGuru = DateTime(_selectedDateGuru.year, _selectedDateGuru.month + 1, _selectedDateGuru.day);
                }),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekHeaders.map((d) => SizedBox(
              width: 32,
              child: Center(
                child: Text(d, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDays.map((day) {
              final isSelected = day.day == _selectedDateGuru.day &&
                  day.month == _selectedDateGuru.month &&
                  day.year == _selectedDateGuru.year;
              final isToday = day.day == DateTime.now().day &&
                  day.month == DateTime.now().month &&
                  day.year == DateTime.now().year;

              return GestureDetector(
                onTap: () => setState(() {
                  _selectedDateGuru = day;
                }),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF244178)
                        : isToday
                            ? const Color(0xFFBFD4F0)
                            : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('${day.day}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.grey.shade800,
                        )),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Jadwal Mengajar Section
          Text('Jadwal Mengajar',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF244178))),
          const SizedBox(height: 12),
          if (teacherSchedules.isEmpty)
            Text('Tidak ada jadwal mengajar pada hari ini.',
                style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500, fontStyle: FontStyle.italic))
          else
            ...teacherSchedules.map((sch) {
              final jp = sch['jam_pelajaran'];
              final jamMulai = jp?['jam_mulai']?.toString().substring(0, 5) ?? '-';
              final jamSelesai = jp?['jam_selesai']?.toString().substring(0, 5) ?? '-';
              final kelasName = sch['kelas']?['nama_kelas'] ?? '-';
              final pelajaranName = sch['pelajaran']?['nama_pelajaran'] ?? '-';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$jamMulai - $jamSelesai   |   $kelasName',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF244178))),
                          const SizedBox(height: 2),
                          Text(pelajaranName,
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF244178)),
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),

          // Jurnal Mengajar Section
          Text('Jurnal Mengajar',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF244178))),
          const SizedBox(height: 12),
          if (teacherJournals.isEmpty)
            Text('Belum ada riwayat jurnal mengajar.',
                style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500, fontStyle: FontStyle.italic))
          else
            ...teacherJournals.map((jr) {
              final schedule = jr['jadwal_mengajar'];
              final kelasName = schedule?['kelas']?['nama_kelas'] ?? '-';
              final pelajaranName = schedule?['pelajaran']?['nama_pelajaran'] ?? '-';
              final s = jr['sakit'] ?? 0;
              final i = jr['izin'] ?? 0;
              final a = jr['alpha'] ?? 0;
              final isVerified = jr['status_verifikasi'] == 'verified';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kelasName,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF244178))),
                          const SizedBox(height: 2),
                          Text(pelajaranName,
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)),
                          const SizedBox(height: 4),
                          Text('S:$s   I:$i   A:$a',
                              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                    if (isVerified)
                      const Icon(Icons.check_circle_rounded, color: Colors.green, size: 22)
                    else
                      const Icon(Icons.pending_actions_rounded, color: Colors.orange, size: 22),
                  ],
                ),
              );
            }),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() => _showDetailGuruOnMobile = false),
                  ),
                Expanded(
                  child: Text('Detail Guru',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  onPressed: () => setState(() => _showEditGuru = true),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever_rounded, color: Colors.white),
                  onPressed: () => _deleteGuru(guru['id']?.toString() ?? ''),
                ),
              ],
            ),
          ),
          Expanded(child: detailContent),
        ],
      ),
    );
  }

  Widget _buildGuruFormPanel(Map<String, dynamic>? selectedItem, {required bool fullScreen}) {
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _textFormField(
            label: 'Nama Lengkap',
            controller: _formGuruNamaCtrl,
            hint: 'Masukkan nama lengkap',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Nama Panggilan / Alias',
            controller: _formGuruPanggilanCtrl,
            hint: 'Masukkan nama panggilan',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Jabatan',
            controller: _formGuruJabatanCtrl,
            hint: 'Masukkan jabatan (contoh: Guru Pemrograman)',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Nomor WhatsApp',
            controller: _formGuruTelpCtrl,
            hint: 'Masukkan nomor WhatsApp',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Email',
            controller: _formGuruEmailCtrl,
            hint: 'Masukkan email',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Alamat Lengkap',
            controller: _formGuruAlamatCtrl,
            hint: 'Masukkan alamat lengkap',
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'URL Foto Profil',
            controller: _formGuruFotoUrlCtrl,
            hint: 'Masukkan URL foto profil (opsional)',
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saveGuru,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => setState(() {
                    if (hasItem) {
                      _showEditGuru = false;
                    } else {
                      _showDetailGuruOnMobile = false;
                    }
                  }),
                ),
                Expanded(
                  child: Text(hasItem ? 'Edit Guru' : 'Tambah Guru',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: KELAS (Master Data)
  // ──────────────────────────────────────────────
  Widget _buildKelasView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    final query = _searchKelasCtrl.text.toLowerCase();
    final filtered = _kelasList.where((k) {
      final name = (k['nama_kelas'] ?? '').toString().toLowerCase();
      final periodName = (k['periode']?['nama_periode'] ?? k['periode']?['nama'] ?? '').toString().toLowerCase();
      return name.contains(query) || periodName.contains(query);
    }).toList();

    Map<String, dynamic>? selectedItem;
    if (_selectedKelasId != null) {
      try {
        selectedItem = _kelasList.firstWhere((k) => k['id']?.toString() == _selectedKelasId);
      } catch (_) {}
    }

    if (!isWide && _showDetailKelasOnMobile) {
      return _buildKelasFormPanel(selectedItem, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data Kelas',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedKelasId = null;
                          _formKelasNamaCtrl.clear();
                          _formKelasJumlahSiswaCtrl.clear();
                          _formKelasPeriodeId = _periodeList.isNotEmpty ? _periodeList.first['id']?.toString() : null;
                          _showDetailKelasOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchKelasCtrl,
                  decoration: InputDecoration(
                    hintText: 'Pencarian',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: filtered.isEmpty
                ? _emptyState('Kelas tidak ditemukan', Icons.class_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final k = filtered[idx];
                      final isSelected = k['id']?.toString() == _selectedKelasId;
                      final name = k['nama_kelas'] ?? '-';
                      final periodName = k['periode']?['nama_periode'] ?? k['periode']?['nama'] ?? k['periode_id'] ?? '-';
                      final jmlSiswa = k['jumlah_siswa']?.toString() ?? '0';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedKelasId = k['id']?.toString();
                            _formKelasNamaCtrl.text = name.toString();
                            _formKelasJumlahSiswaCtrl.text = jmlSiswa;
                            _formKelasPeriodeId = k['periode_id']?.toString() ?? k['periode']?['id']?.toString();
                            _showDetailKelasOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Icon(Icons.class_rounded, color: isSelected ? Colors.white : const Color(0xFF244178)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name.toString(),
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                                    const SizedBox(height: 2),
                                    Text(periodName.toString(),
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: isSelected ? Colors.white70 : Colors.grey.shade500)),
                                  ],
                                ),
                              ),
                              Text(jmlSiswa,
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: isSelected ? Colors.white70 : Colors.grey.shade600)),
                              const SizedBox(width: 8),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildKelasFormPanel(selectedItem, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  Widget _buildKelasFormPanel(Map<String, dynamic>? selectedItem, {required bool fullScreen}) {
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dropdownField(
            label: 'Periode',
            value: _formKelasPeriodeId,
            items: _periodeList.map((p) => DropdownMenuItem(
              value: p['id']?.toString(),
              child: Text(p['nama_periode'] ?? p['nama'] ?? p['id'] ?? '-'),
            )).toList(),
            onChanged: (val) => setState(() => _formKelasPeriodeId = val),
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Nama Kelas',
            controller: _formKelasNamaCtrl,
            hint: 'Masukkan nama kelas (contoh: XII RPL 1)',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Jumlah Siswa',
            controller: _formKelasJumlahSiswaCtrl,
            hint: 'Masukkan jumlah siswa',
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _isLoading ? null : _saveKelas,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() => _showDetailKelasOnMobile = false),
                  ),
                Expanded(
                  child: Text(hasItem ? 'Edit Kelas' : 'Tambah Kelas',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (hasItem)
                  IconButton(
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 26),
                    onPressed: () => _deleteKelas(selectedItem['id']?.toString() ?? ''),
                  ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: PELAJARAN (Master Data)
  // ──────────────────────────────────────────────
  // ──────────────────────────────────────────────
  //  VIEW: PELAJARAN (Master Data)
  // ──────────────────────────────────────────────
  Widget _buildPelajaranView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    final query = _searchPelajaranCtrl.text.toLowerCase();
    final filtered = _pelajaranList.where((p) {
      final name = (p['nama_pelajaran'] ?? p['nama'] ?? '').toString().toLowerCase();
      return name.contains(query);
    }).toList();

    Map<String, dynamic>? selectedItem;
    if (_selectedPelajaranId != null) {
      try {
        selectedItem = _pelajaranList.firstWhere((p) => p['id']?.toString() == _selectedPelajaranId);
      } catch (_) {}
    }

    if (!isWide && _showDetailPelajaranOnMobile) {
      return _buildPelajaranFormPanel(selectedItem, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data Pelajaran',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedPelajaranId = null;
                          _formPelajaranNamaCtrl.clear();
                          _formPelajaranAktif = true;
                          _showDetailPelajaranOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Search bar
                TextField(
                  controller: _searchPelajaranCtrl,
                  decoration: InputDecoration(
                    hintText: 'Pencarian',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: filtered.isEmpty
                ? _emptyState('Pelajaran tidak ditemukan', Icons.menu_book_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final p = filtered[idx];
                      final isSelected = p['id']?.toString() == _selectedPelajaranId;
                      final name = p['nama_pelajaran'] ?? p['nama'] ?? '-';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPelajaranId = p['id']?.toString();
                            _formPelajaranNamaCtrl.text = name.toString();
                            _formPelajaranAktif = p['aktif'] ?? true;
                            _showDetailPelajaranOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF244178) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Icon(Icons.book, color: isSelected ? Colors.white : const Color(0xFF244178)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(name.toString(),
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildPelajaranFormPanel(selectedItem, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  // ──────────────────────────────────────────────
  //  VIEW: PERIODE (Master Data)
  // ──────────────────────────────────────────────
  Widget _buildPeriodeView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    final query = _searchPeriodeCtrl.text.toLowerCase();
    final filtered = _periodeList.where((p) {
      final name = (p['nama_periode'] ?? p['nama'] ?? '').toString().toLowerCase();
      return name.contains(query);
    }).toList();

    Map<String, dynamic>? selectedItem;
    if (_selectedPeriodeId != null) {
      try {
        selectedItem = _periodeList.firstWhere((p) => p['id']?.toString() == _selectedPeriodeId);
      } catch (_) {}
    }

    if (!isWide && _showDetailPeriodeOnMobile) {
      return _buildPeriodeFormPanel(selectedItem, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Data Periode',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedPeriodeId = null;
                          _formPeriodeNamaCtrl.clear();
                          _formPeriodeAktif = true;
                          _showDetailPeriodeOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Search bar
                TextField(
                  controller: _searchPeriodeCtrl,
                  decoration: InputDecoration(
                    hintText: 'Pencarian',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: filtered.isEmpty
                ? _emptyState('Periode tidak ditemukan', Icons.access_time_filled_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final p = filtered[idx];
                      final isSelected = p['id']?.toString() == _selectedPeriodeId;
                      final name = p['nama_periode'] ?? p['nama'] ?? '-';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPeriodeId = p['id']?.toString();
                            _formPeriodeNamaCtrl.text = name.toString();
                            _formPeriodeAktif = p['aktif'] ?? true;
                            _showDetailPeriodeOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF244178) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Icon(Icons.access_time_filled, color: isSelected ? Colors.white : const Color(0xFF244178)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(name.toString(),
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildPeriodeFormPanel(selectedItem, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  // ──────────────────────────────────────────────
  //  VIEW: JAM PELAJARAN (Master Data)
  // ──────────────────────────────────────────────
  Widget _buildJamPelajaranView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    final query = _searchJamPelajaranCtrl.text.toLowerCase();
    final filtered = _jamPelajaranList.where((j) {
      final jamKe = (j['jam_ke'] ?? '').toString().toLowerCase();
      final mulai = (j['jam_mulai'] ?? '').toString().toLowerCase();
      final selesai = (j['jam_selesai'] ?? '').toString().toLowerCase();
      return jamKe.contains(query) || mulai.contains(query) || selesai.contains(query);
    }).toList();

    // Sort by jam_ke ascending
    filtered.sort((a, b) {
      final aKe = int.tryParse(a['jam_ke']?.toString() ?? '') ?? 0;
      final bKe = int.tryParse(b['jam_ke']?.toString() ?? '') ?? 0;
      return aKe.compareTo(bKe);
    });

    Map<String, dynamic>? selectedItem;
    if (_selectedJamPelajaranId != null) {
      try {
        selectedItem = _jamPelajaranList.firstWhere((j) => j['id']?.toString() == _selectedJamPelajaranId);
      } catch (_) {}
    }

    if (!isWide && _showDetailJamPelajaranOnMobile) {
      return _buildJamPelajaranFormPanel(selectedItem, fullScreen: true);
    }

    Widget listPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Jam Pelajaran',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF244178))),
                    IconButton(
                      icon: const Icon(Icons.add_box_rounded, color: Color(0xFF244178), size: 28),
                      onPressed: () {
                        setState(() {
                          _selectedJamPelajaranId = null;
                          _formJamPelajaranKeCtrl.clear();
                          _formJamPelajaranPukulCtrl.clear();
                          _showDetailJamPelajaranOnMobile = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchJamPelajaranCtrl,
                  decoration: InputDecoration(
                    hintText: 'Pencarian',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: filtered.isEmpty
                ? _emptyState('Jam pelajaran tidak ditemukan', Icons.schedule_rounded)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final j = filtered[idx];
                      final isSelected = j['id']?.toString() == _selectedJamPelajaranId;
                      final mulai = j['jam_mulai']?.toString().substring(0, 5) ?? '-';
                      final selesai = j['jam_selesai']?.toString().substring(0, 5) ?? '-';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedJamPelajaranId = j['id']?.toString();
                            _formJamPelajaranKeCtrl.text = (j['jam_ke'] ?? '').toString();
                            _formJamPelajaranPukulCtrl.text = '$mulai - $selesai';
                            _showDetailJamPelajaranOnMobile = true;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isSelected ? Colors.white24 : const Color(0xFFD4E4F7),
                                child: Text(
                                  (j['jam_ke'] ?? '').toString(),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : const Color(0xFF244178),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text('$mulai - $selesai',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isSelected ? Colors.white : const Color(0xFF1E293B))),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: isSelected ? Colors.white70 : Colors.grey.shade400),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 340, child: listPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: _buildJamPelajaranFormPanel(selectedItem, fullScreen: false),
          ),
        ],
      );
    }

    return listPanel;
  }

  Widget _buildJamPelajaranFormPanel(Map<String, dynamic>? selectedItem, {required bool fullScreen}) {
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _textFormField(
            label: 'Jam Ke',
            controller: _formJamPelajaranKeCtrl,
            hint: 'Masukkan nomor jam pelajaran (contoh: 1)',
          ),
          const SizedBox(height: 14),
          _textFormField(
            label: 'Pukul',
            controller: _formJamPelajaranPukulCtrl,
            hint: 'Format: 07.00 - 07.45',
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _isLoading ? null : _saveJamPelajaran,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() => _showDetailJamPelajaranOnMobile = false),
                  ),
                Expanded(
                  child: Text(hasItem ? 'Edit Jam Pelajaran' : 'Tambah Jam Pelajaran',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (hasItem)
                  IconButton(
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 26),
                    onPressed: () => _deleteJamPelajaran(selectedItem['id']?.toString() ?? ''),
                  ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: PENGATURAN
  // ──────────────────────────────────────────────
  Widget _buildPengaturanView() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    Widget leftPanel = Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaturan Jurnal',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF244178))),
            const SizedBox(height: 20),
            // Periode Dropdown
            _dropdownField(
              label: 'Periode',
              value: _formSettingPeriodeId,
              items: _periodeList.map((p) => DropdownMenuItem(
                value: p['id']?.toString(),
                child: Text(p['nama_periode'] ?? p['nama'] ?? p['id'] ?? '-'),
              )).toList(),
              onChanged: (val) => setState(() => _formSettingPeriodeId = val),
            ),
            const SizedBox(height: 16),
            // Batas Input Dropdown
            _dropdownField(
              label: 'Batas Input Jurnal',
              value: _formSettingBatasInput.toString(),
              items: const [
                DropdownMenuItem(value: '1', child: Text('1 Hari')),
                DropdownMenuItem(value: '2', child: Text('2 Hari')),
                DropdownMenuItem(value: '3', child: Text('3 Hari')),
                DropdownMenuItem(value: '4', child: Text('4 Hari')),
                DropdownMenuItem(value: '5', child: Text('5 Hari')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _formSettingBatasInput = int.parse(val));
                }
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _savePengaturanSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );

    Widget rightPanel = Container(
      color: const Color(0xFFF5F8FC),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Buat Jadwal',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF244178))),
            const SizedBox(height: 20),
            // Periode Dropdown
            _dropdownField(
              label: 'Periode',
              value: _buatJadwalPeriodeId,
              items: _periodeList.map((p) => DropdownMenuItem(
                value: p['id']?.toString(),
                child: Text(p['nama_periode'] ?? p['nama'] ?? p['id'] ?? '-'),
              )).toList(),
              onChanged: (val) => setState(() => _buatJadwalPeriodeId = val),
            ),
            const SizedBox(height: 16),
            // Tahun Dropdown
            _dropdownField(
              label: 'Tahun',
              value: _buatJadwalTahun.toString(),
              items: List.generate(5, (idx) {
                final year = DateTime.now().year - 2 + idx;
                return DropdownMenuItem(
                  value: year.toString(),
                  child: Text(year.toString()),
                );
              }),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _buatJadwalTahun = int.parse(val));
                }
              },
            ),
            const SizedBox(height: 16),
            // Bulan Dropdown
            _dropdownField(
              label: 'Bulan',
              value: _buatJadwalBulan.toString(),
              items: List.generate(12, (idx) {
                final month = idx + 1;
                return DropdownMenuItem(
                  value: month.toString(),
                  child: Text(_monthNamesIndo[month]),
                );
              }),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _buatJadwalBulan = int.parse(val));
                }
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _generateJadwalBulk,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF244178),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Buat Jadwal', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );

    if (isWide) {
      return Row(
        children: [
          Expanded(child: leftPanel),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: rightPanel),
        ],
      );
    }

    return Column(
      children: [
        Expanded(child: leftPanel),
        const Divider(height: 1),
        Expanded(child: rightPanel),
      ],
    );
  }

  // ──────────────────────────────────────────────
  //  VIEW: TENTANG APLIKASI
  // ──────────────────────────────────────────────
  Widget _buildTentangView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 100,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.school,
                size: 100,
                color: Color(0xFF244178),
              ),
            ),
            const SizedBox(height: 12),
            Text('Versi 1.0.0 • Admin Panel',
                style: GoogleFonts.poppins(color: Colors.grey.shade500)),
            const SizedBox(height: 24),
            Container(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                'Panel administrasi Jurnal Mengajar memungkinkan admin untuk mengelola seluruh data guru, kelas, pelajaran, jadwal, dan melakukan verifikasi jurnal mengajar secara terpusat.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 14, color: Colors.grey.shade700, height: 1.6),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Text('© 2026 Jurnal Mengajar. All rights reserved.',
                style: GoogleFonts.poppins(color: Colors.grey.shade400, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  UI FORM PANELS & FIELD HELPERS
  // ──────────────────────────────────────────────

  Widget _buildJadwalCalendarStrip() {
    final monthLabel = '${_monthNamesIndo[_selectedDateJadwal.month]} ${_selectedDateJadwal.year}';
    final weekHeaders = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    // Generate week days for _selectedDateJadwal
    final daysFromSunday = _selectedDateJadwal.weekday % 7;
    final sunday = _selectedDateJadwal.subtract(Duration(days: daysFromSunday));
    final weekDays = List.generate(7, (i) => sunday.add(Duration(days: i)));

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Color(0xFF244178)),
              onPressed: () => setState(() {
                _selectedDateJadwal = DateTime(_selectedDateJadwal.year, _selectedDateJadwal.month - 1, _selectedDateJadwal.day);
              }),
            ),
            Text(monthLabel,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: const Color(0xFF244178),
                )),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Color(0xFF244178)),
              onPressed: () => setState(() {
                _selectedDateJadwal = DateTime(_selectedDateJadwal.year, _selectedDateJadwal.month + 1, _selectedDateJadwal.day);
              }),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekHeaders.map((d) => SizedBox(
            width: 32,
            child: Center(
              child: Text(d, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
            ),
          )).toList(),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekDays.map((day) {
            final isSelected = day.day == _selectedDateJadwal.day &&
                day.month == _selectedDateJadwal.month &&
                day.year == _selectedDateJadwal.year;
            final isToday = day.day == DateTime.now().day &&
                day.month == DateTime.now().month &&
                day.year == DateTime.now().year;

            return GestureDetector(
              onTap: () => setState(() {
                _selectedDateJadwal = day;
                _formJadwalTanggal = day;
              }),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF244178)
                      : isToday
                          ? const Color(0xFFBFD4F0)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text('${day.day}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.grey.shade800,
                      )),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildJadwalFormPanel(Map<String, dynamic>? selectedItem, {required bool isJadwalMengajar, required bool fullScreen}) {
    final title = isJadwalMengajar ? 'Jadwal Mengajar' : 'Jadwal Mingguan';
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Periode Dropdown
          _dropdownField(
            label: 'Periode',
            value: isJadwalMengajar ? _formJadwalPeriodeId : _formMingguanPeriodeId,
            items: _periodeList.map((p) => DropdownMenuItem(
              value: p['id']?.toString(),
              child: Text(p['nama_periode'] ?? p['nama'] ?? p['id'] ?? '-'),
            )).toList(),
            onChanged: (val) => setState(() {
              if (isJadwalMengajar) {
                _formJadwalPeriodeId = val;
              } else {
                _formMingguanPeriodeId = val;
              }
            }),
          ),
          const SizedBox(height: 14),

          // Date/Day Field
          if (isJadwalMengajar) ...[
            Text('Tanggal', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _formJadwalTanggal ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() {
                    _formJadwalTanggal = date;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey.shade100,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formJadwalTanggal != null ? _formatDateIndo(_formJadwalTanggal!) : 'Pilih Tanggal',
                        style: GoogleFonts.poppins(fontSize: 14)),
                    const Icon(Icons.calendar_month, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ] else ...[
            _dropdownField(
              label: 'Hari',
              value: _formMingguanHari,
              items: const [
                DropdownMenuItem(value: 'Senin', child: Text('Senin')),
                DropdownMenuItem(value: 'Selasa', child: Text('Selasa')),
                DropdownMenuItem(value: 'Rabu', child: Text('Rabu')),
                DropdownMenuItem(value: 'Kamis', child: Text('Kamis')),
                DropdownMenuItem(value: 'Jumat', child: Text('Jumat')),
                DropdownMenuItem(value: 'Sabtu', child: Text('Sabtu')),
              ],
              onChanged: (val) => setState(() => _formMingguanHari = val),
            ),
          ],
          const SizedBox(height: 14),

          // Jam Ke and Kelas row
          Row(
            children: [
              Expanded(
                child: _dropdownField(
                  label: 'Jam Ke',
                  value: isJadwalMengajar ? _formJadwalJamPelajaranId : _formMingguanJamPelajaranId,
                  items: _jamPelajaranList.map((j) => DropdownMenuItem(
                    value: j['id']?.toString(),
                    child: Text('Jam ke-${j['jam_ke'] ?? '-'}'),
                  )).toList(),
                  onChanged: (val) => setState(() {
                    if (isJadwalMengajar) {
                      _formJadwalJamPelajaranId = val;
                    } else {
                      _formMingguanJamPelajaranId = val;
                    }
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _dropdownField(
                  label: 'Kelas',
                  value: isJadwalMengajar ? _formJadwalKelasId : _formMingguanKelasId,
                  items: _kelasList.map((k) => DropdownMenuItem(
                    value: k['id']?.toString(),
                    child: Text(k['nama_kelas'] ?? '-'),
                  )).toList(),
                  onChanged: (val) => setState(() {
                    if (isJadwalMengajar) {
                      _formJadwalKelasId = val;
                    } else {
                      _formMingguanKelasId = val;
                    }
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Pelajaran Dropdown
          _dropdownField(
            label: 'Pelajaran',
            value: isJadwalMengajar ? _formJadwalPelajaranId : _formMingguanPelajaranId,
            items: _pelajaranList.map((p) => DropdownMenuItem(
              value: p['id']?.toString(),
              child: Text(p['nama_pelajaran'] ?? p['nama'] ?? '-'),
            )).toList(),
            onChanged: (val) => setState(() {
              if (isJadwalMengajar) {
                _formJadwalPelajaranId = val;
              } else {
                _formMingguanPelajaranId = val;
              }
            }),
          ),
          const SizedBox(height: 14),

          // Guru Dropdown
          _dropdownField(
            label: 'Guru',
            value: isJadwalMengajar ? _formJadwalGuruId : _formMingguanGuruId,
            items: _guruList.map((g) => DropdownMenuItem(
              value: g['id']?.toString(),
              child: Text(g['nama_lengkap'] ?? '-'),
            )).toList(),
            onChanged: (val) => setState(() {
              if (isJadwalMengajar) {
                _formJadwalGuruId = val;
              } else {
                _formMingguanGuruId = val;
              }
            }),
          ),
          const SizedBox(height: 14),

          // Catatan Field
          _textFormField(
            label: 'Catatan',
            controller: isJadwalMengajar ? _formJadwalCatatanCtrl : _formMingguanCatatanCtrl,
            maxLines: 3,
            hint: 'Tambahkan catatan jika ada',
          ),
          const SizedBox(height: 14),

          // Aktif Checkbox
          Row(
            children: [
              Checkbox(
                value: isJadwalMengajar ? _formJadwalAktif : _formMingguanAktif,
                activeColor: const Color(0xFF244178),
                onChanged: (val) => setState(() {
                  if (isJadwalMengajar) {
                    _formJadwalAktif = val ?? true;
                  } else {
                    _formMingguanAktif = val ?? true;
                  }
                }),
              ),
              Text('Aktif', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 24),

          // Save Button
          ElevatedButton(
            onPressed: isJadwalMengajar ? _saveJadwalMengajar : _saveJadwalMingguan,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Form Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() {
                      if (isJadwalMengajar) {
                        _showDetailJadwalOnMobile = false;
                      } else {
                        _showDetailMingguanOnMobile = false;
                      }
                    }),
                  ),
                Expanded(
                  child: Text(hasItem ? 'Edit $title' : 'Tambah $title',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (hasItem)
                  IconButton(
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 26),
                    onPressed: () => _deleteJadwal(selectedItem['id']?.toString() ?? '', isJadwalMengajar),
                  ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  Widget _buildPelajaranFormPanel(Map<String, dynamic>? selectedItem, {required bool fullScreen}) {
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _textFormField(
            label: 'Pelajaran',
            controller: _formPelajaranNamaCtrl,
            hint: 'Masukkan nama pelajaran',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Checkbox(
                value: _formPelajaranAktif,
                activeColor: const Color(0xFF244178),
                onChanged: (val) => setState(() => _formPelajaranAktif = val ?? true),
              ),
              Text('Aktif', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _savePelajaran,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() => _showDetailPelajaranOnMobile = false),
                  ),
                Expanded(
                  child: Text(hasItem ? 'Edit Pelajaran' : 'Tambah Pelajaran',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (hasItem)
                  IconButton(
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 26),
                    onPressed: () => _deletePelajaran(selectedItem['id']?.toString() ?? ''),
                  ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  Widget _buildPeriodeFormPanel(Map<String, dynamic>? selectedItem, {required bool fullScreen}) {
    final hasItem = selectedItem != null;

    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _textFormField(
            label: 'Nama',
            controller: _formPeriodeNamaCtrl,
            hint: 'Masukkan nama periode (misal: 2024/2025 Genap)',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Checkbox(
                value: _formPeriodeAktif,
                activeColor: const Color(0xFF244178),
                onChanged: (val) => setState(() => _formPeriodeAktif = val ?? true),
              ),
              Text('Aktif', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _savePeriode,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF244178),
            child: Row(
              children: [
                if (fullScreen)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => setState(() => _showDetailPeriodeOnMobile = false),
                  ),
                Expanded(
                  child: Text(hasItem ? 'Edit Periode' : 'Tambah Periode',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (hasItem)
                  IconButton(
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 26),
                    onPressed: () => _deletePeriode(selectedItem['id']?.toString() ?? ''),
                  ),
              ],
            ),
          ),
          Expanded(child: formContent),
        ],
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade100,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items,
              onChanged: onChanged,
              isExpanded: true,
              hint: Text('Pilih $label', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500)),
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            ),
          ),
        ),
      ],
    );
  }

  Widget _textFormField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade400),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: Colors.grey.shade100,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFF244178), width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }

  String _formatDateIndo(DateTime date) {
    final months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  // ──────────────────────────────────────────────
  //  HELPERS
  // ──────────────────────────────────────────────
  Widget _emptyState(String msg, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(msg,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade500),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  BUILD
  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 760;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F8FC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF244178))),
      );
    }

    Widget bodyContent;
    switch (_selectedIndex) {
      case 0:
        bodyContent = _buildDashboardView(isDesktop);
        break;
      case 1:
        bodyContent = _buildJurnalApprovalView();
        break;
      case 2:
        bodyContent = _buildJadwalMengajarView();
        break;
      case 3:
        bodyContent = _buildJadwalMingguan();
        break;
      case 4:
        bodyContent = _buildPengaturanView();
        break;
      case 5:
        bodyContent = _buildTentangView();
        break;
      case 6:
        bodyContent = _buildPeriodeView();
        break;
      case 7:
        bodyContent = _buildPelajaranView();
        break;
      case 8:
        bodyContent = _buildJamPelajaranView();
        break;
      case 9:
        bodyContent = _buildKelasView();
        break;
      case 10:
        bodyContent = _buildGuruView();
        break;
      default:
        bodyContent = _buildDashboardView(isDesktop);
    }

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        body: Row(
          children: [
            _buildSidebar(),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: Column(
                children: [
                  _buildHeader(true),
                  Expanded(child: bodyContent),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile: drawer
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      drawer: Drawer(child: _buildSidebar()),
      body: Column(
        children: [
          _buildHeader(false),
          Expanded(child: bodyContent),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  Logo Painters
// ──────────────────────────────────────────────
class _AdminLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF1E40AF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.2),
      size.width * 0.15,
      paint,
    );

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.35);
    path.cubicTo(size.width * 0.15, size.height * 0.4,
        size.width * 0.1, size.height * 0.55, size.width * 0.15, size.height * 0.75);
    path.cubicTo(size.width * 0.25, size.height * 0.95,
        size.width * 0.75, size.height * 0.95, size.width * 0.85, size.height * 0.75);
    path.cubicTo(size.width * 0.9, size.height * 0.55,
        size.width * 0.85, size.height * 0.4, size.width * 0.8, size.height * 0.35);
    path.cubicTo(size.width * 0.75, size.height * 0.45,
        size.width * 0.25, size.height * 0.45, size.width * 0.2, size.height * 0.35);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _AdminLogoPainterLarge extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF1E40AF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.2),
      size.width * 0.15,
      paint,
    );

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.35);
    path.cubicTo(size.width * 0.15, size.height * 0.4,
        size.width * 0.1, size.height * 0.55, size.width * 0.15, size.height * 0.75);
    path.cubicTo(size.width * 0.25, size.height * 0.95,
        size.width * 0.75, size.height * 0.95, size.width * 0.85, size.height * 0.75);
    path.cubicTo(size.width * 0.9, size.height * 0.55,
        size.width * 0.85, size.height * 0.4, size.width * 0.8, size.height * 0.35);
    path.cubicTo(size.width * 0.75, size.height * 0.45,
        size.width * 0.25, size.height * 0.45, size.width * 0.2, size.height * 0.35);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
