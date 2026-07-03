import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class AddJurnalScreen extends StatefulWidget {
  final String guruId;
  final Map<String, dynamic>? initialSchedule;

  const AddJurnalScreen({
    super.key,
    required this.guruId,
    this.initialSchedule,
  });

  @override
  State<AddJurnalScreen> createState() => _AddJurnalScreenState();
}

class _AddJurnalScreenState extends State<AddJurnalScreen> {
  final _client = Supabase.instance.client;
  final _materiCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  final _namaSakitCtrl = TextEditingController();
  final _namaIzinCtrl = TextEditingController();
  final _namaAlphaCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  // Attendance counters
  int _sakitCount = 0;
  int _izinCount = 0;
  int _alphaCount = 0;

  // Image attachment state
  Uint8List? _attachmentBytes;
  String? _attachmentName;

  // Schedules state for dropdown (if not preselected)
  List<Map<String, dynamic>> _schedules = [];
  Map<String, dynamic>? _selectedSchedule;
  bool _loadingSchedules = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSchedule != null) {
      _selectedSchedule = widget.initialSchedule;
    } else {
      _fetchSchedules();
    }
  }

  @override
  void dispose() {
    _materiCtrl.dispose();
    _catatanCtrl.dispose();
    _namaSakitCtrl.dispose();
    _namaIzinCtrl.dispose();
    _namaAlphaCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchSchedules() async {
    setState(() => _loadingSchedules = true);
    try {
      final res = await _client
          .from('jadwal_mengajar')
          .select('*, kelas(*), pelajaran(*), jam_pelajaran(*)')
          .eq('guru_id', widget.guruId)
          .eq('aktif', true);

      setState(() {
        _schedules = List<Map<String, dynamic>>.from(res);
        if (_schedules.isNotEmpty) {
          _selectedSchedule = _schedules.first;
        }
      });
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
    } finally {
      setState(() => _loadingSchedules = false);
    }
  }

  Future<void> _pickAttachment() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 80,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _attachmentBytes = bytes;
          _attachmentName = image.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memilih lampiran: $e')));
      }
    }
  }

  Future<void> _submitJurnal() async {
    if (_selectedSchedule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih jadwal mengajar')),
      );
      return;
    }

    if (_materiCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Materi ajar wajib diisi')));
      return;
    }

    final totalSiswa = _selectedSchedule?['kelas']?['jumlah_siswa'] as int?;
    final totalAbsen = _sakitCount + _izinCount + _alphaCount;
    
    if (totalSiswa != null && totalAbsen > totalSiswa) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Total absen ($totalAbsen) tidak boleh melebihi jumlah siswa ($totalSiswa)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      String? lampiranUrl;

      // Upload attachment if any
      if (_attachmentBytes != null) {
        try {
          final ext = _attachmentName?.split('.').last ?? 'png';
          final fileName =
              'jurnal/${widget.guruId}/${DateTime.now().millisecondsSinceEpoch}.$ext';

          await _client.storage
              .from('avatars')
              .uploadBinary(
                fileName,
                _attachmentBytes!,
                fileOptions: FileOptions(
                  contentType: 'image/$ext',
                  upsert: true,
                ),
              );
          lampiranUrl = _client.storage.from('avatars').getPublicUrl(fileName);
        } catch (storageError) {
          debugPrint('Gagal mengupload lampiran jurnal: $storageError');
          // Tampilkan snackbar peringatan tetapi tetap lanjutkan penyimpanan jurnal
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Lampiran foto gagal diunggah ($storageError), jurnal disimpan tanpa foto.',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }

      // Insert journal
      await _client.from('jurnal_mengajar').insert({
        'guru_id': widget.guruId,
        'jadwal_id': _selectedSchedule!['id'],
        'tanggal': _selectedDate.toIso8601String().substring(0, 10),
        'materi': _materiCtrl.text.trim(),
        'sakit': _sakitCount,
        'izin': _izinCount,
        'alpha': _alphaCount,
        'nama_sakit': _namaSakitCtrl.text.trim(),
        'nama_izin': _namaIzinCtrl.text.trim(),
        'nama_alpha': _namaAlphaCtrl.text.trim(),
        'catatan': _catatanCtrl.text.trim(),
        'lampiran_url': lampiranUrl,
        'status_verifikasi': 'pending',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jurnal Mengajar berhasil disimpan!')),
        );
        Navigator.of(context).pop(true); // Return true to refresh lists
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan jurnal: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildAbsenceInput(
    String title,
    int count,
    ValueChanged<int> onCountChanged,
    Color color,
    TextEditingController nameController,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.person_off, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade50,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: count > 0 ? () {
                        onCountChanged(count - 1);
                        if (count - 1 == 0) nameController.clear();
                      } : null,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: const EdgeInsets.all(6),
                    ),
                    Container(
                      constraints: const BoxConstraints(minWidth: 24),
                      alignment: Alignment.center,
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: () => onCountChanged(count + 1),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: const EdgeInsets.all(6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (count > 0) ...[
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Masukkan nama siswa yang $title...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPreset = widget.initialSchedule != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text(
          'Isi Jurnal Mengajar',
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Jadwal
                if (isPreset) ...[
                  Card(
                    color: const Color(0xFFE2E8F0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.class_,
                            color: Colors.blue,
                            size: 36,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_selectedSchedule?['kelas']?['nama_kelas'] ?? ''} - ${_selectedSchedule?['pelajaran']?['nama_pelajaran'] ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Jam ke-${_selectedSchedule?['jam_pelajaran']?['jam_ke'] ?? _selectedSchedule?['jam_ke'] ?? ''} (${_selectedSchedule?['jam_pelajaran']?['jam_mulai']?.substring(0, 5) ?? ''} - ${_selectedSchedule?['jam_pelajaran']?['jam_selesai']?.substring(0, 5) ?? ''})',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (_loadingSchedules) ...[
                  const Center(child: CircularProgressIndicator()),
                ] else if (_schedules.isEmpty) ...[
                  const Text('Tidak ada jadwal mengajar aktif ditemukan.'),
                ] else ...[
                  const Text(
                    'Pilih Jadwal Mengajar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    value: _selectedSchedule,
                    isExpanded: true,
                    items: _schedules.map((sch) {
                      final kelas = sch['kelas']?['nama_kelas'] ?? '';
                      final mapel = sch['pelajaran']?['nama_pelajaran'] ?? '';
                      final jam =
                          sch['jam_pelajaran']?['jam_ke'] ??
                          sch['jam_ke'] ??
                          '';
                      return DropdownMenuItem(
                        value: sch,
                        child: Text(
                          '$kelas - $mapel (Jam ke-$jam)',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedSchedule = val),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Pilih Tanggal
                const Text(
                  'Tanggal Mengajar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 30),
                      ),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _selectedDate = date);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const Icon(Icons.calendar_month, color: Colors.blue),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Materi Ajar
                const Text(
                  'Materi Ajar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _materiCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Tuliskan materi pembelajaran hari ini...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),

                const SizedBox(height: 20),

                // Presensi Siswa (Sakit, Izin, Alpha)
                const Text(
                  'Ketidakhadiran Siswa',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _buildAbsenceInput(
                  'Sakit',
                  _sakitCount,
                  (val) => setState(() => _sakitCount = val),
                  Colors.orange,
                  _namaSakitCtrl,
                ),
                _buildAbsenceInput(
                  'Izin',
                  _izinCount,
                  (val) => setState(() => _izinCount = val),
                  Colors.blue,
                  _namaIzinCtrl,
                ),
                _buildAbsenceInput(
                  'Alpha',
                  _alphaCount,
                  (val) => setState(() => _alphaCount = val),
                  Colors.red,
                  _namaAlphaCtrl,
                ),

                const SizedBox(height: 24),

                // Catatan Pembelajaran
                const Text(
                  'Catatan Tambahan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _catatanCtrl,
                  decoration: InputDecoration(
                    hintText:
                        'Catatan kondisi kelas, kendala, dll (opsional)...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),

                const SizedBox(height: 20),

                // Upload Lampiran Foto
                const Text(
                  'Foto Dokumentasi (Opsional)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Column(
                    children: [
                      if (_attachmentBytes != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _attachmentBytes!,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      OutlinedButton.icon(
                        onPressed: _pickAttachment,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(
                          _attachmentBytes == null
                              ? 'Ambil Foto'
                              : 'Ambil Foto Ulang',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitJurnal,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SIMPAN JURNAL',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
