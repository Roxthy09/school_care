import 'package:flutter/material.dart';
import '/service/inbox_service.dart';

class DetailPesanPage extends StatefulWidget {
  final int pengaduanId;
  final String judul;

  const DetailPesanPage({
    Key? key,
    required this.pengaduanId,
    required this.judul,
  }) : super(key: key);

  @override
  State<DetailPesanPage> createState() => _DetailPesanPageState();
}

class _DetailPesanPageState extends State<DetailPesanPage> {
  final InboxService _service = InboxService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Map<String, dynamic>? _pengaduan;
  List<Map<String, dynamic>> _pesan = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getThread(widget.pengaduanId);
      setState(() {
        _pengaduan = data['pengaduan'];
        _pesan = List<Map<String, dynamic>>.from(data['pesan']);
      });
    } catch (_) {}
    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _kirim() async {
    final teks = _controller.text.trim();
    if (teks.isEmpty) return;

    setState(() => _isSending = true);
    try {
      final result =
          await _service.kirimPesan(widget.pengaduanId, teks);
      _controller.clear();
      setState(() {
        _pesan.add(result['pesan'] as Map<String, dynamic>);
      });
      _scrollToBottom();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengirim pesan')),
      );
    }
    setState(() => _isSending = false);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'selesai':      return const Color(0xFF10B981);
      case 'dalam_proses': return const Color(0xFFF59E0B);
      default:             return const Color(0xFF6B7280);
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'selesai':      return 'Selesai';
      case 'dalam_proses': return 'Diproses';
      default:             return 'Menunggu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_pengaduan != null) _buildInfoCard(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF2D6BE4)))
                  : _pesan.isEmpty
                      ? _buildEmptyChat()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: _pesan.length,
                          itemBuilder: (_, i) => _buildBubble(_pesan[i]),
                        ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final status = _pengaduan?['status'] ?? 'tertunda';

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A3A6B), Color(0xFF2D6BE4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 24, 22),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.judul,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D6BE4).withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: const Color(0xFF2D6BE4).withOpacity(0.15)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 16, color: Color(0xFF2D6BE4)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${_pengaduan!['kategori'] ?? 'Umum'} • Dilaporkan oleh ${_pengaduan!['pelapor'] ?? '-'}',
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF1A3A6B)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(Map<String, dynamic> pesan) {
    final bool dariKu = pesan['dari_ku'] == true;
    final String peran = pesan['pengirim_peran'] ?? '';
    final bool isOfficer =
        peran == 'admin' || peran == 'petugas';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            dariKu ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!dariKu) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: isOfficer
                  ? const Color(0xFF2D6BE4).withOpacity(0.15)
                  : const Color(0xFF7C3AED).withOpacity(0.15),
              child: Icon(
                isOfficer
                    ? Icons.admin_panel_settings_rounded
                    : Icons.person_rounded,
                size: 14,
                color: isOfficer
                    ? const Color(0xFF2D6BE4)
                    : const Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: dariKu
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!dariKu)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, left: 4),
                    child: Text(
                      pesan['pengirim_nama'] ?? '-',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280)),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: dariKu
                        ? const Color(0xFF2D6BE4)
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(dariKu ? 16 : 4),
                      bottomRight: Radius.circular(dariKu ? 4 : 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    pesan['teks'] ?? '',
                    style: TextStyle(
                        fontSize: 13,
                        color: dariKu
                            ? Colors.white
                            : const Color(0xFF111827),
                        height: 1.4),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatWaktu(pesan['waktu']),
                  style: const TextStyle(
                      fontSize: 10, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
          ),
          if (dariKu) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildEmptyChat() {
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
            child: const Icon(Icons.chat_bubble_outline_rounded,
                size: 40, color: Color(0xFF2D6BE4)),
          ),
          const SizedBox(height: 14),
          const Text('Belum ada pesan',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151))),
          const SizedBox(height: 6),
          const Text('Mulai percakapan di bawah',
              style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6FB),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                textInputAction: TextInputAction.newline,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Tulis pesan...',
                  hintStyle:
                      TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _isSending ? null : _kirim,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isSending
                    ? const Color(0xFF9CA3AF)
                    : const Color(0xFF2D6BE4),
                shape: BoxShape.circle,
              ),
              child: _isSending
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  String _formatWaktu(String? waktu) {
    if (waktu == null) return '';
    try {
      final dt = DateTime.parse(waktu).toLocal();
      final now = DateTime.now();
      if (dt.year == now.year &&
          dt.month == now.month &&
          dt.day == now.day) {
        return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      }
      return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return waktu;
    }
  }
}