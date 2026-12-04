import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/colors/app_colors.dart';

/// Helper to trigger native sharing with a clean clipboard fallback.
class ShareHelper {
  ShareHelper._();

  static const MethodChannel _shareChannel = MethodChannel(
    'com.docconnect.pro/share',
  );

  /// Shares post content using the native Android/iOS share sheet.
  ///
  /// If the platform channel is unavailable (e.g. Flutter Web, Desktop or
  /// unsupported platform), gracefully falls back to copying the text to the
  /// clipboard and displaying a confirmation SnackBar.
  static Future<void> sharePost({
    required BuildContext context,
    required String postId,
    required String author,
    required String content,
  }) async {
    final shareText = '$author on DocConnect Pro:\n\n$content';

    try {
      final success = await _shareChannel.invokeMethod<bool>('share', {
        'text': shareText,
        'title': 'Share Post via',
      });
      if (success == true) return;
    } catch (_) {
      // Platform channel not available or threw on non-Android platform.
    }

    // Fallback: Copy to clipboard
    await Clipboard.setData(ClipboardData(text: shareText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post content copied to clipboard'),
          backgroundColor: AppColors.textPrimary,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
