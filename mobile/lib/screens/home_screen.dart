// =========================================================
//  Home Screen — daftar laporan + filter status
//  Gaya: Editorial Issue-Tracker (Thumbnail + Status Strip)
// =========================================================
import 'package:flutter/material.dart';
import '../config/api.dart';
import '../models/user.dart';
import '../models/pengaduan.dart';
import '../services/auth_service.dart';
import '../services/pengaduan_service.dart';
import '../utils/theme.dart';
import 'buat_laporan_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _user;
  List<Pengaduan> _list = [];
  bool _loading = true;
  String _filter = ''; // '' = semua

  final _filters = ['', 'Menunggu', 'Diproses', 'Selesai', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _user = await AuthService.getUser();
    await _muat();
  }

  Future<void> _muat() async {
    setState(() => _loading = true);
    try {
      final data = await PengaduanService.getDaftar(status: _filter);
      setState(() => _list = data);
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

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  int _hitungStatus(String status) {
    return _list.where((e) => e.status == status).length;
  }

  String _formatTanggal(String iso) {
    if (iso.length < 10) return iso;
    const bulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    final parts = iso.substring(0, 10).split('-');
    if (parts.length != 3) return iso.substring(0, 10);
    final b = int.tryParse(parts[1]) ?? 0;
    if (b < 1 || b > 12) return iso.substring(0, 10);
    return '${parts[2]} ${bulan[b]} ${parts[0]}';
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Fasilitas':
        return Icons.chair_alt_outlined;
      case 'Kebersihan':
        return Icons.cleaning_services_outlined;
      case 'Keamanan':
        return Icons.shield_outlined;
      case 'Akademik':
        return Icons.school_outlined;
      default:
        return Icons.report_problem_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _user?.isAdmin == true;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        centerTitle: false,
        title: Row(
          children: [
            Image.asset(
              'assets/logo_umb.png',
              height: 26,
              width: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              'Pengaduan Kampus',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  isAdmin ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isAdmin ? 'ADMIN' : 'MAHASISWA',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: isAdmin ? Colors.white : AppTheme.primary,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded,
                size: 20, color: Color(0xFF475569)),
            tooltip: 'Keluar',
            onPressed: _logout,
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Editorial Gelap + Ringkasan Cepat
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${_user?.nama ?? 'Pengguna'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isAdmin
                                      ? 'Pantau & tindak lanjuti tiket laporan masuk.'
                                      : 'Lacak status pengaduan fasilitas kampusmu.',
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${_list.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFF1E293B)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statMini('Menunggu', _hitungStatus('Menunggu'),
                              const Color(0xFFF59E0B)),
                          const SizedBox(width: 16),
                          _statMini('Diproses', _hitungStatus('Diproses'),
                              const Color(0xFF3B82F6)),
                          const SizedBox(width: 16),
                          _statMini('Selesai', _hitungStatus('Selesai'),
                              const Color(0xFF10B981)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Filter Status Ramping
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _filters.map((f) {
                    final label = f.isEmpty ? 'Semua' : f;
                    final aktif = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() => _filter = f);
                          _muat();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                aktif ? const Color(0xFF0F172A) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: aktif
                                  ? const Color(0xFF0F172A)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: aktif
                                  ? Colors.white
                                  : const Color(0xFF475569),
                              fontSize: 12.5,
                              fontWeight:
                                  aktif ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 8),

              // Daftar Tiket Laporan
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _list.isEmpty
                        ? _kosong(isAdmin)
                        : RefreshIndicator(
                            onRefresh: _muat,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                              itemCount: _list.length,
                              itemBuilder: (_, i) => _kartu(_list[i]),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: isAdmin
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BuatLaporanScreen()),
                );
                _muat();
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Buat Laporan',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
    );
  }

  Widget _statMini(String label, int jumlah, Color dotColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$jumlah ',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        ),
      ],
    );
  }

  Widget _kosong(bool isAdmin) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.inbox_outlined,
                size: 36,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Belum ada laporan',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _filter.isEmpty
                  ? (isAdmin
                      ? 'Belum ada laporan yang masuk dari mahasiswa.'
                      : 'Tekan "Buat Laporan" untuk mengirim pengaduan baru.')
                  : 'Tidak ada tiket dengan status "$_filter".',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartu(Pengaduan p) {
    final warna = AppTheme.statusColor(p.status);
    final adaFoto = p.foto != null && p.foto!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailScreen(id: p.id)),
            );
            _muat();
          },
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Strip di sisi kiri
                Container(width: 4, color: warna),

                // Isi Kartu
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail foto atau ikon kategori
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: adaFoto
                                ? Image.network(
                                    ApiConfig.fotoUrl(p.foto!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      _ikonKategori(p.kategori),
                                      color: const Color(0xFF64748B),
                                      size: 26,
                                    ),
                                  )
                                : Icon(
                                    _ikonKategori(p.kategori),
                                    color: const Color(0xFF64748B),
                                    size: 26,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Detail Teks
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.judul,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                        letterSpacing: -0.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    p.status.toUpperCase(),
                                    style: TextStyle(
                                      color: warna,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.deskripsi,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 13,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      '${p.kategori} · ${p.lokasi}',
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatTanggal(p.createdAt),
                                    style: const TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
      ),
    );
  }
}
