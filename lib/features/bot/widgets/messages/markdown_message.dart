import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:getxify/getxify.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utils/constants/app_colors.dart';

class MarkdownMessage extends StatelessWidget {
  final String text;

  const MarkdownMessage({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: text,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
        a: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, decoration: TextDecoration.none, height: 1.4),
        strong: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
        code: TextStyle(color: ChatifyColors.info, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, fontFamily: 'monospace', height: 1.4),
      ),
      onTapLink: (text, href, title) async {
        if (href == null) return;

        final uri = Uri.tryParse(href);

        if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }
}

