import 'package:material_ui/material_ui.dart';

class ChannelInfoItem {
  final IconData? icon;
  final String? svgAsset;
  final String title;
  final String description;
  final InlineSpan? richDescription;
  final VoidCallback? onTap;

  const ChannelInfoItem({
    this.icon,
    this.svgAsset,
    required this.title,
    required this.description,
    this.richDescription,
    this.onTap,
  });
}
