// =========================================================
//  Buat Laporan Screen — form + ambil foto (Clean UI)
//  Catatan: memakai XFile + bytes supaya jalan di Web (Chrome)
//  maupun Android/iOS (tidak memakai dart:io File).
// =========================================================
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/pengaduan_service.dart';
import '../utils/theme.dart';

class BuatLaporanScreen extends StatefulWidget {
  const BuatLaporanScreen({super.key});

  @override
  State<BuatLaporanScreen> createState() => _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  final _judulCtrl = TextEditingController();
  final _deskCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _kategori = 'Fasilitas';
  XFile? _foto;
  Uint8List? _fotoBytes;
  bool _loading = false;

  final _kategoris = [
    'Fasilitas',
    'Kebersihan',
    'Keamanan',
    'Akademik',
    'Lainnya'
  ];

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1280,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      setState(() {
        _foto = x;
        _fotoBytes = bytes;
      });
    } catch (e) {
      _pesan('Gagal mengambil foto: $e');
    }
  }

  void _opsiFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded,
                    color: AppTheme.primary),
                title: const Text('Ambil dari Kamera',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context);
                  _ambilFoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded,
                    color: AppTheme.primary),
                title: const Text('Pilih dari Galeri',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context);
                  _ambilFoto(ImageSource.gallery);
                },
              ),
              if (_foto != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626)),
                  title: const Text('Hapus Foto',
                      style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _foto = null;
                      _fotoBytes = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _kirim() async {
    if (_judulCtrl.text.isEmpty ||
        _deskCtrl.text.isEmpty ||
        _lokasiCtrl.text.isEmpty) {
      _pesan('Judul, deskripsi, dan lokasi wajib diisi');
      return;
    }
    setState(() => _loading = true);
    try {
      final msg = await PengaduanService.buat(
        judul: _judulCtrl.text.trim(),
        deskripsi: _deskCtrl.text.trim(),
        kategori: _kategori,
        lokasi: _lokasiCtrl.text.trim(),
        fotoBytes: _fotoBytes,
        fotoName: _foto?.name,
      );
      if (!mounted) return;
      _pesan(msg);
      Navigator.pop(context, true);
    } catch (e) {
      _pesan(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _pesan(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Foto Bukti (Opsional)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Area Upload Foto
                  GestureDetector(
                    onTap: _opsiFoto,
                    child: Container(
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border, width: 1.2),
                      ),
                      child: _fotoBytes == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary
                                        .withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo_rounded,
                                    size: 32,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Ketuk untuk tambah foto',
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Ambil dari kamera atau pilih dari galeri',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.memory(
                                    _fotoBytes!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                                Positioned(
                                  right: 10,
                                  bottom: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit_rounded,
                                            size: 14, color: Colors.white),
                                        SizedBox(width: 4),
                                        Text(
                                          'Ganti Foto',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Judul
                  TextField(
                    controller: _judulCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Judul Laporan',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kategori
                  DropdownButtonFormField<String>(
                    initialValue: _kategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _kategoris
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) => setState(() => _kategori = v!),
                  ),
                  const SizedBox(height: 16),

                  // Lokasi
                  TextField(
                    controller: _lokasiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi (gedung / ruangan)',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Deskripsi
                  TextField(
                    controller: _deskCtrl,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Keluhan',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),

                  ElevatedButton.icon(
                    onPressed: _loading ? null : _kirim,
                    icon: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(_loading ? 'Mengirim...' : 'Kirim Laporan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
