// One sheet for reporting content and blocking its author (App Store 1.2).
// Used from long-press / "more" menus on posts, comments, reels and chat.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/block_controller.dart';
import '../platform_adaptive/platform_dialog.dart';
import 'report_sheet.dart';

class ModerationSheet {
  ModerationSheet._();

  /// Shows Report and Block actions for one piece of content.
  /// [targetType] is a ReportService target type ('post', 'comment',
  /// 'message', 'user'). [authorId] may be null for content without a
  /// known author; then only Report is offered.
  static Future<void> show(
    BuildContext context, {
    required String targetType,
    required String targetId,
    int? authorId,
    String? authorName,
  }) async {
    final me = Get.find<AuthController>().user?.id;
    final canBlock = authorId != null && authorId != me;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: Text('moderation.report'.tr),
            onTap: () async {
              Navigator.pop(sheetCtx);
              await ReportSheet.show(context, targetType: targetType, targetId: targetId);
            },
          ),
          if (canBlock)
            ListTile(
              leading: const Icon(Icons.block, color: Colors.red),
              title: Text(
                'moderation.block'.trParams({'name': authorName ?? 'moderation.thisUser'.tr}),
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(sheetCtx);
                confirmBlock(context, authorId, authorName);
              },
            ),
        ]),
      ),
    );
  }

  /// Asks for confirmation, then blocks [userId] and shows the result.
  static Future<void> confirmBlock(BuildContext context, int userId, String? name) async {
    final ok = await PlatformDialog.show(
      context: context,
      title: 'moderation.blockTitle'.trParams({'name': name ?? 'moderation.thisUser'.tr}),
      content: 'moderation.blockBody'.tr,
      cancelText: 'common.cancel'.tr,
      confirmText: 'moderation.blockConfirm'.tr,
      isDestructive: true,
    );
    if (ok != true) return;
    final error = await BlockController.to.block(userId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'moderation.blocked'.tr)),
    );
  }
}
