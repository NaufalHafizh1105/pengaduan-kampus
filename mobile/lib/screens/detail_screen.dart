// =========================================================
//  Detail Screen — detail laporan + (admin) ubah status
//  Gaya: Editorial Issue-Tracker (Status Strip)
// =========================================================
import 'package:flutter/material.dart';
import '../config/api.dart';
import '../models/pengaduan.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/pengaduan_service.dart';
import '../utils/theme.dart';

class DetailScreen extends StatefulWidget {
  final int id;
  const DetailScreen({super.key, required this.id});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Pengaduan? _data;
  User? _user;
  bool _loading = true;

  final _statusList = ['Menunggu', 'Diproses', 'Selesai', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _loading = true);
    try {
      _user = await AuthService.getUser();
      final d = await PengaduanService.getDetail(widget.id);
      setState(() => _data = d);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Dialog ubah status (khusus admin)
  Future<void> _ubahStatus() async {
    if (_data == null) return;
    String statusBaru = _data!.status;
    final catatanCtrl = TextEditingController(text: _data!.catatanAdmin ?? '');

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setD) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text(
            'Ubah Status Laporan',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: statusBaru,
                decoration: const InputDecoration(labelText: 'Status'),
                items: _statusList
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setD(() => statusBaru = v!),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: catatanCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan untuk pelapor',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal',
                  style: TextStyle(color: Color(0xFF64748B))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                minimumSize: const Size(100, 42),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                try {
                  await PengaduanService.ubahStatus(
                    id: widget.id,
                    status: statusBaru,
                    catatan: catatanCtrl.text.trim(),
                  );
                  if (context.mounted) Navigator.pop(context);
                  _pesan('Status berhasil diperbarui');
                  _muat();
                } catch (e) {
                  _pesan(e.toString().replaceAll('Exception: ', ''));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _pesan(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final warna =
        _data != null ? AppTheme.statusColor(_data!.status) : AppTheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Detail Laporan',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A)),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _data == null
              ? const Center(
                  child: Text('Data tidak ditemukan',
                      style: TextStyle(color: Color(0xFF64748B))),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Foto
                          if (_data!.foto != null &&
                              _data!.foto!.isNotEmpty) ...[
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: Image.network(
                                  ApiConfig.fotoUrl(_data!.foto!),
                                  height: 240,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 200,
                                    color: Colors.white,
                                    child: const Center(
                                      child: Icon(Icons.broken_image_rounded,
                                          size: 42, color: Color(0xFF94A3B8)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Kartu Utama dengan Status Strip di kiri
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Container(width: 4, color: warna),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  _data!.status.toUpperCase(),
                                                  style: TextStyle(
                                                    color: warna,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.6,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Text('·',
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xFF94A3B8))),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _data!.kategori,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              _data!.judul,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF0F172A),
                                                letterSpacing: -0.3,
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                            const Divider(
                                                height: 1,
                                                color: Color(0xFFE2E8F0)),
                                            const SizedBox(height: 14),
                                            _baris(
                                              Icons.person_outline_rounded,
                                              'Pelapor',
                                              '${_data!.pelapor ?? '-'}${_data!.nim != null ? ' (${_data!.nim})' : ''}',
                                            ),
                                            _baris(Icons.location_on_outlined,
                                                'Lokasi', _data!.lokasi),
                                            _baris(
                                              Icons.calendar_today_outlined,
                                              'Tanggal',
                                              _data!.createdAt.substring(0, 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Kartu Deskripsi
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DESKRIPSI KELUHAN',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    letterSpacing: 0.6,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _data!.deskripsi,
                                  style: const TextStyle(
                                    color: Color(0xFF334155),
                                    fontSize: 13.5,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Catatan admin
                          if (_data!.catatanAdmin != null &&
                              _data!.catatanAdmin!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFBBF7D0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.admin_panel_settings_rounded,
                                          size: 16, color: Color(0xFF15803D)),
                                      SizedBox(width: 6),
                                      Text(
                                        'TANGGAPAN ADMIN',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF15803D),
                                          fontSize: 11,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _data!.catatanAdmin!,
                                    style: const TextStyle(
                                      color: Color(0xFF166534),
                                      fontSize: 13.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Tombol ubah status (admin)
                          if (_user?.isAdmin == true) ...[
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: _ubahStatus,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F172A),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                              label: const Text('Ubah Status Laporan'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _baris(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF64748B)),
          const SizedBox(width: 10),
          SizedBox(
            width: 68,
            child: Text(label,
                style:
                    const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                  fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
