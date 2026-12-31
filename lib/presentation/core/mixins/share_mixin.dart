import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

mixin ShareMixin {

  // Method to share text content
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  // Method to share one or multiple files
  Future<void> shareFiles(List<XFile> files, {required String text, required String subject}) async {
    final result = await SharePlus.instance.share(
      ShareParams(files: files, text: text, subject: subject),
    );
    if (result.status == ShareResultStatus.success) {
      if (kDebugMode) {
        print('Content shared successfully!');
      }
    } else if (result.status == ShareResultStatus.dismissed) {
      if (kDebugMode) {
        print('User dismissed the share sheet.');
      }
    }
  }

}
