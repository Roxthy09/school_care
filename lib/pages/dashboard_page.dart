// lib/pages/dashboard_page.dart

import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'pengaduan_page.dart';
import 'inbox_page.dart';
import '/service/auth_service.dart';

class DashboardPage extends StatefulWidget {
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService authService = AuthService();

  int _currentIndex = 0;

  bool _isLoading = true;
  String? _errorMessage;

  String _nama = '';
  String _peran = '';

  int _totalPengaduan = 0;
  int _pengaduanProses = 0;
  int _pengaduanSelesai = 0;
  int _pengaduanTertunda = 0;

  List<Map<String, dynamic>> _pengaduanTerbaru = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await authService.getDashboardData();
      final user = data['user'] as Map<String, dynamic>;
      final stats = data['stats'] as Map<String, dynamic>;
      final terbaru = data['pengaduan_terbaru'] as List<dynamic>? ?? [];

      setState(() {
        _nama = user['name'] ?? '';
        _peran = user['peran'] ?? '';
        _totalPengaduan = stats['total'] ?? 0;
        _pengaduanProses = stats['dalam_proses'] ?? 0;
        _pengaduanSelesai = stats['selesai'] ?? 0;
        _pengaduanTertunda = stats['tertunda'] ?? 0;
        _pengaduanTerbaru =
            terbaru.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat data. Periksa koneksi Anda.';
        _isLoading = false;
      });
    }
  }

  // ── Pages untuk masing-masing tab ──────────────────────────────────────────
  List<Widget> get _pages => [
        _homeContent(),
        PengaduanPage(),
        const SizedBox(), // placeholder — FAB handle navigation
        InboxPage(),
        ProfilePage(),
      ];

  String _labelPeran(String peran) {
    switch (peran) {
      case 'admin':
        return 'Administrator';
      case 'petugas':
        return 'Petugas';
      case 'orangtua':
        return 'Orang Tua / Wali';
      default:
        return peran;
    }
  }

  Map<String, dynamic> _statusMeta(String status) {
    switch (status) {
      case 'selesai':
        return {'label': 'Selesai', 'color': const Color(0xFF10B981)};
      case 'dalam_proses':
        return {'label': 'Diproses', 'color': const Color(0xFFF59E0B)};
      default:
        return {'label': 'Menunggu', 'color': const Color(0xFF6B7280)};
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F6FB),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF2D6BE4)),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6FB),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 56, color: Color(0xFF9CA3AF)),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadDashboard,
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

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      // ── BODY ────────────────────────────────────────────────────────────────
      body: IndexedStack(
        index: _currentIndex == 2 ? 0 : _currentIndex,
        children: _pages,
      ),

      // ── FAB TENGAH ──────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PengaduanPage()),
          );
        },
        backgroundColor: const Color(0xFF2D6BE4),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // ── BOTTOM NAV ──────────────────────────────────────────────────────────
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 8,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Beranda'),
              _navItem(1, Icons.list_alt_rounded, Icons.list_alt_outlined,
                  'Pengaduan'),
              const Expanded(child: SizedBox()), // space for FAB
              _navItemBadge(
                  3, Icons.inbox_rounded, Icons.inbox_outlined, 'Inbox',
                  showBadge: true),
              _navItem(
                  4, Icons.person_rounded, Icons.person_outlined, 'Profil'),
            ],
          ),
        ),
      ),
    );
  }

  // ── NAV ITEM ────────────────────────────────────────────────────────────────
  Widget _navItem(
      int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final bool isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : inactiveIcon,
              color:
                  isActive ? const Color(0xFF2D6BE4) : const Color(0xFF9CA3AF),
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? const Color(0xFF2D6BE4)
                    : const Color(0xFF9CA3AF),
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Color(0xFF2D6BE4),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _navItemBadge(
      int index, IconData activeIcon, IconData inactiveIcon, String label,
      {bool showBadge = false}) {
    final bool isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? activeIcon : inactiveIcon,
                  color: isActive
                      ? const Color(0xFF2D6BE4)
                      : const Color(0xFF9CA3AF),
                  size: 24,
                ),
                if (showBadge)
                  Positioned(
                    top: -3,
                    right: -4,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? const Color(0xFF2D6BE4)
                    : const Color(0xFF9CA3AF),
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Color(0xFF2D6BE4),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── HOME CONTENT ────────────────────────────────────────────────────────────
  Widget _homeContent() {
    return SafeArea(
      child: RefreshIndicator(
        color: const Color(0xFF2D6BE4),
        onRefresh: _loadDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildStatSection(),
              const SizedBox(height: 28),
              _buildMenuSection(context),
              const SizedBox(height: 28),
              _buildRecentActivity(),
              const SizedBox(height: 80), // padding bawah untuk FAB
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────────────────────────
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
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/logo_schoolcare1.png',
                    height: 36,
                    errorBuilder: (_, __, ___) => Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.school,
                          color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'SchoolCare',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => setState(() => _currentIndex = 4),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF90B8F8),
                    child: Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Selamat Datang 👋',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            _nama,
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _labelPeran(_peran),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── STAT SECTION (tidak berubah dari kode asli) ──────────────────────────
  Widget _buildStatSection() {
    if (_peran == 'admin') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Row(children: [
              _statCard('$_totalPengaduan', 'Total\nPengaduan',
                  const Color(0xFF2D6BE4), Icons.report_rounded),
              const SizedBox(width: 12),
              _statCard('$_pengaduanProses', 'Sedang\nDiproses',
                  const Color(0xFFF59E0B), Icons.hourglass_top_rounded),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              _statCard('$_pengaduanSelesai', 'Selesai\nDitangani',
                  const Color(0xFF10B981), Icons.check_circle_rounded),
              const SizedBox(width: 12),
              _statCard('$_pengaduanTertunda', 'Pengaduan\nTertunda',
                  const Color(0xFFEF4444), Icons.pending_rounded),
            ]),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _statCard('$_totalPengaduan', 'Total\nPengaduan',
            const Color(0xFF2D6BE4), Icons.report_rounded),
        const SizedBox(width: 12),
        _statCard('$_pengaduanProses', 'Sedang\nDiproses',
            const Color(0xFFF59E0B), Icons.hourglass_top_rounded),
        const SizedBox(width: 12),
        _statCard('$_pengaduanSelesai', 'Selesai\nDitangani',
            const Color(0xFF10B981), Icons.check_circle_rounded),
      ]),
    );
  }

  Widget _statCard(String count, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 10),
            Text(count,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: Colors.black45, height: 1.3)),
          ],
        ),
      ),
    );
  }

  // ── MENU SECTION ────────────────────────────────────────────────────────────
  Widget _buildMenuSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Menu Utama',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A3A6B))),
          const SizedBox(height: 14),
          Row(children: [
            _menuCard(context,
                icon: Icons.add_circle_rounded,
                label: 'Buat\nPengaduan',
                color: const Color(0xFF2D6BE4),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PengaduanPage()))),
            const SizedBox(width: 12),
            _menuCard(context,
                icon: Icons.list_alt_rounded,
                label: 'Pengaduan\nSaya',
                color: const Color(0xFF7C3AED),
                onTap: () => setState(() => _currentIndex = 1)),
            const SizedBox(width: 12),
            _menuCard(context,
                icon: Icons.person_rounded,
                label: 'Profil\nSaya',
                color: const Color(0xFF059669),
                onTap: () => setState(() => _currentIndex = 4)),
            const SizedBox(width: 12),
            _menuCard(context,
                icon: Icons.notifications_rounded,
                label: 'Notifi-\nkasi',
                color: const Color(0xFFD97706),
                onTap: () => setState(() => _currentIndex = 3)),
          ]),
        ],
      ),
    );
  }

  Widget _menuCard(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.10),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                      height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }

  // ── RECENT ACTIVITY (tidak berubah dari kode asli) ───────────────────────
  Widget _buildRecentActivity() {
    final bool showList = _peran == 'orangtua' || _peran == 'siswa';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pengaduan Terbaru',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A3A6B))),
              TextButton(
                onPressed: () => setState(() => _currentIndex = 1),
                style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                child: const Text('Lihat Semua',
                    style: TextStyle(
                        color: Color(0xFF2D6BE4),
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!showList)
            _emptyCard(
                icon: Icons.admin_panel_settings_rounded,
                message: 'Kelola semua pengaduan masuk melalui menu Pengaduan.')
          else if (_pengaduanTerbaru.isEmpty)
            _emptyCard(
                icon: Icons.inbox_rounded,
                message: 'Belum ada pengaduan yang dibuat.')
          else
            ..._pengaduanTerbaru.map((a) => _activityItem(a)).toList(),
        ],
      ),
    );
  }

  Widget _emptyCard({required IconData icon, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 10),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
        ],
      ),
    );
  }

  Widget _activityItem(Map<String, dynamic> a) {
    final String status = a['status'] ?? 'tertunda';
    final meta = _statusMeta(status);
    final IconData icon = _iconForKategori(a['kategori'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (meta['color'] as Color).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: meta['color'] as Color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a['judul'] ?? '-',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(a['tanggal_dibuat'] ?? '',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.black45)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (meta['color'] as Color).withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              meta['label'] as String,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: meta['color'] as Color),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForKategori(String kategori) {
    final k = kategori.toLowerCase();
    if (k.contains('fasilitas') || k.contains('toilet'))
      return Icons.bathroom_rounded;
    if (k.contains('bully') || k.contains('perundungan'))
      return Icons.warning_rounded;
    if (k.contains('akademik') || k.contains('nilai'))
      return Icons.school_rounded;
    if (k.contains('keuangan') || k.contains('spp'))
      return Icons.account_balance_wallet_rounded;
    if (k.contains('kebersihan')) return Icons.cleaning_services_rounded;
    return Icons.report_rounded;
  }
}
