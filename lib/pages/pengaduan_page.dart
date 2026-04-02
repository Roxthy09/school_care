// lib/pages/pengaduan_page.dart

import 'package:flutter/material.dart';
import '../service/auth_service.dart';

class PengaduanPage extends StatefulWidget {
  @override
  _PengaduanPageState createState() => _PengaduanPageState();
}

class _PengaduanPageState extends State<PengaduanPage> {
  final AuthService authService = AuthService();

  List<dynamic> pengaduan = [];
  bool isLoading = true;
  String? errorMessage;

  // Filter aktif: null = semua
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    loadPengaduan();
  }

  Future<void> loadPengaduan() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final data = await authService.getPengaduan();
      setState(() {
        pengaduan = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal memuat data. Periksa koneksi Anda.';
        isLoading = false;
      });
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Map<String, dynamic> _statusMeta(String status) {
    switch (status) {
      case 'selesai':
        return {'label': 'Selesai', 'color': const Color(0xFF10B981), 'icon': Icons.check_circle_rounded};
      case 'dalam_proses':
        return {'label': 'Diproses', 'color': const Color(0xFFF59E0B), 'icon': Icons.hourglass_top_rounded};
      case 'tertunda':
      default:
        return {'label': 'Menunggu', 'color': const Color(0xFF6B7280), 'icon': Icons.schedule_rounded};
    }
  }

  IconData _iconForKategori(String kategori) {
    final k = kategori.toLowerCase();
    if (k.contains('fasilitas') || k.contains('wc') || k.contains('toilet')) return Icons.bathroom_rounded;
    if (k.contains('kekerasan') || k.contains('bully') || k.contains('perundungan')) return Icons.warning_rounded;
    if (k.contains('akademik') || k.contains('nilai') || k.contains('guru')) return Icons.school_rounded;
    if (k.contains('keuangan') || k.contains('biaya') || k.contains('spp')) return Icons.account_balance_wallet_rounded;
    if (k.contains('kebersihan') || k.contains('sampah')) return Icons.cleaning_services_rounded;
    return Icons.report_rounded;
  }

  List<dynamic> get _filteredList {
    if (_filterStatus == null) return pengaduan;
    return pengaduan.where((e) => e['status'] == _filterStatus).toList();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            if (!isLoading && errorMessage == null) _buildFilterChips(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: navigasi ke halaman buat pengaduan
        },
        backgroundColor: const Color(0xFF2D6BE4),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Buat Pengaduan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ── Header (sama gaya dengan dashboard) ───────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A3A6B), Color(0xFF2D6BE4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tombol back + judul
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 16),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Pengaduan Saya',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),
              // Tombol refresh
              GestureDetector(
                onTap: loadPengaduan,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.refresh_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Ringkasan stat kecil
          if (!isLoading && errorMessage == null)
            Row(
              children: [
                _miniStat(
                  '${pengaduan.length}',
                  'Total',
                  Colors.white,
                ),
                _miniDivider(),
                _miniStat(
                  '${pengaduan.where((e) => e['status'] == 'dalam_proses').length}',
                  'Diproses',
                  const Color(0xFFFDE68A),
                ),
                _miniDivider(),
                _miniStat(
                  '${pengaduan.where((e) => e['status'] == 'selesai').length}',
                  'Selesai',
                  const Color(0xFF6EE7B7),
                ),
                _miniDivider(),
                _miniStat(
                  '${pengaduan.where((e) => e['status'] == 'tertunda').length}',
                  'Menunggu',
                  const Color(0xFFD1D5DB),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _miniStat(String count, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(count,
              style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: color.withOpacity(0.8),
                  fontSize: 11)),
        ],
      ),
    );
  }

  Widget _miniDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withOpacity(0.25),
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  // ── Filter chips ───────────────────────────────────────────────────────────
  Widget _buildFilterChips() {
    final filters = [
      {'label': 'Semua', 'value': null},
      {'label': 'Menunggu', 'value': 'tertunda'},
      {'label': 'Diproses', 'value': 'dalam_proses'},
      {'label': 'Selesai', 'value': 'selesai'},
    ];

    return Container(
      height: 48,
      margin: const EdgeInsets.only(top: 16),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = filters[i];
          final isActive = _filterStatus == f['value'];
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = f['value'] as String?),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF2D6BE4) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isActive
                        ? const Color(0xFF2D6BE4).withOpacity(0.25)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                f['label'] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : const Color(0xFF6B7280),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Body ───────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2D6BE4)),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 56, color: Color(0xFF9CA3AF)),
              const SizedBox(height: 16),
              Text(errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loadPengaduan,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D6BE4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final list = _filteredList;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2D6BE4).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.inbox_rounded,
                  size: 48, color: Color(0xFF2D6BE4)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada pengaduan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tekan tombol + untuk membuat\npengaduan baru',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2D6BE4),
      onRefresh: loadPengaduan,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        itemCount: list.length,
        itemBuilder: (context, index) => _pengaduanCard(list[index]),
      ),
    );
  }

  // ── Card item ──────────────────────────────────────────────────────────────
  Widget _pengaduanCard(Map<String, dynamic> item) {
    final status = item['status'] ?? 'tertunda';
    final meta = _statusMeta(status);
    final color = meta['color'] as Color;
    final kategori = item['kategori'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // TODO: navigasi ke detail pengaduan
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ikon kategori
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_iconForKategori(kategori), color: color, size: 22),
                ),
                const SizedBox(width: 12),
                // Konten
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Judul + badge status
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item['judul'] ?? '-',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(meta['icon'] as IconData,
                                    color: color, size: 10),
                                const SizedBox(width: 3),
                                Text(
                                  meta['label'] as String,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Deskripsi
                      Text(
                        item['deskripsi'] ?? '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      // Footer: kategori + tanggal
                      Row(
                        children: [
                          if (kategori.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                kategori,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          const Icon(Icons.calendar_today_rounded,
                              size: 11, color: Color(0xFF9CA3AF)),
                          const SizedBox(width: 4),
                          Text(
                            item['tanggal_dibuat'] ?? '-',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: Color(0xFF9CA3AF)),
                        ],
                      ),
                    ],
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