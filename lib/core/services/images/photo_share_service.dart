import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../generated/l10n/l10n.dart';

class PhotoShareService {
  PhotoShareService._();

  static Future<void> shareImage({required BuildContext context, required String image}) async {
    if (image.isEmpty) return;

    try {
      final uri = Uri.tryParse(image);

      if (uri == null || !uri.hasScheme) {
        log('Invalid image URL: $image');
        return;
      }

      final params = ShareParams(text: S.of(context).herePicture, uri: uri);

      if (kIsWeb) {
        await SharePlus.instance.share(params);
        return;
      }
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        log('Failed to download image: ${response.statusCode}');
        return;
      }

      final documentDirectory = await getApplicationDocumentsDirectory();
      final file = File('${documentDirectory.path}/shared_image.png');

      await file.writeAsBytes(response.bodyBytes);

      if (!context.mounted) return;

      final box = context.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
      final fileParams = ShareParams(text: S.of(context).herePicture, files: [XFile(file.path)], sharePositionOrigin: sharePositionOrigin);

      await SharePlus.instance.share(fileParams);
    } catch (e, stackTrace) {
      log('Error sharing image: $e', stackTrace: stackTrace);
    }
  }
}
