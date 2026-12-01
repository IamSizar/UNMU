// Users the signed-in user has blocked (App Store guideline 1.2).
// Screens hide posts, comments, reels and chat messages whose author is in
// [blockedIds]. The list is stored on the server so it follows the account.
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../services/auth_service.dart';

class BlockController extends GetxController {
  final RxSet<int> blockedIds = <int>{}.obs;

  static BlockController get to => Get.find<BlockController>();

  /// Whether content by [userId] should be hidden.
  bool isBlocked(int? userId) => userId != null && blockedIds.contains(userId);

  Future<Map<String, String>?> _headers() async {
    final token = await AuthService.getToken();
    if (token == null) return null;
    return {'Authorization': 'Bearer $token'};
  }

  /// Loads the block list; call after sign-in. Keeps the old list on error.
  Future<void> load() async {
    final headers = await _headers();
    if (headers == null) return;
    try {
      final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/me/blocks'), headers: headers);
      if (res.statusCode != 200) return;
      final ids = (jsonDecode(res.body)['blockedUserIds'] as List?) ?? const [];
      blockedIds.assignAll(ids.map((e) => (e as num).toInt()));
    } catch (_) {
      // Offline: keep the cached list; the next load refreshes it.
    }
  }

  /// Blocks [userId]. Returns an error message, or null on success.
  Future<String?> block(int userId) => _change(userId, block: true);

  /// Unblocks [userId]. Returns an error message, or null on success.
  Future<String?> unblock(int userId) => _change(userId, block: false);

  Future<String?> _change(int userId, {required bool block}) async {
    final headers = await _headers();
    if (headers == null) return 'block.failed'.tr;
    final uri = Uri.parse('${ApiConfig.baseUrl}/me/blocks/$userId');
    try {
      final res = block ? await http.post(uri, headers: headers) : await http.delete(uri, headers: headers);
      if (res.statusCode != 204) return 'block.failed'.tr;
    } catch (_) {
      return 'block.failed'.tr;
    }
    block ? blockedIds.add(userId) : blockedIds.remove(userId);
    return null;
  }

  /// Clears the list on sign-out.
  void clear() => blockedIds.clear();
}
