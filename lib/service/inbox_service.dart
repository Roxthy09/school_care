import 'dart:convert';
import 'package:http/http.dart' as http;
import '/service/storage_service.dart';

class InboxService {
  static const String _base = 'http://127.0.0.1:8000/api';

  Future<Map<String, String>> _headers() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Daftar thread inbox
  Future<List<Map<String, dynamic>>> getInbox() async {
    final res = await http.get(
      Uri.parse('$_base/inbox'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception('Gagal memuat inbox');
    final body = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(body['data']);
  }

  /// Detail pesan dalam satu thread
  Future<Map<String, dynamic>> getThread(int pengaduanId) async {
    final res = await http.get(
      Uri.parse('$_base/inbox/$pengaduanId'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception('Gagal memuat pesan');
    return jsonDecode(res.body);
  }

  /// Kirim pesan baru
  Future<Map<String, dynamic>> kirimPesan(int pengaduanId, String teks) async {
    final res = await http.post(
      Uri.parse('$_base/inbox/$pengaduanId/kirim'),
      headers: await _headers(),
      body: jsonEncode({'teks': teks}),
    );
    if (res.statusCode != 201) throw Exception('Gagal mengirim pesan');
    return jsonDecode(res.body);
  }

  /// Hapus pesan (admin/petugas)
  Future<void> hapusPesan(int tanggapanId) async {
    final res = await http.delete(
      Uri.parse('$_base/inbox/pesan/$tanggapanId'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception('Gagal menghapus pesan');
  }
}