import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:intl/intl.dart';
import 'package:open_filex_plus/open_filex_plus.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../models/recent_file_model.dart';
import '../icons/file_type_icon.dart';

class RecentFileTile extends StatelessWidget {
  final RecentFileModel file;
  final VoidCallback? onTap;

  const RecentFileTile({
    super.key,
    required this.file,
    this.onTap,
  });

  String get formattedSize {
    final size = file.size;

    if (size < 1024) {
      return '$size Б';
    }

    if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} КБ';
    }

    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} МБ';
    }

    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} ГБ';
  }

  String get formattedDate {
    final date = file.modifiedAt;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final fileDate = DateTime(date.year, date.month, date.day);
    final time = DateFormat('HH:mm').format(date);

    if (fileDate == today) {
      return 'Сегодня, $time';
    }

    if (fileDate == yesterday) {
      return 'Вчера, $time';
    }

    if (date.year == now.year) {
      return '${DateFormat('d MMM', 'ru').format(date)}, $time';
    }

    return DateFormat('dd.MM.yyyy').format(date);
  }

  Future<void> _openFile() async {
    if (onTap != null) {
      onTap!();
      return;
    }

    if (await file.file.exists()) {
      await OpenFilex.open(file.file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        splashFactory: InkRipple.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey.withAlpha(38),
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(25) : ChatifyColors.grey.withAlpha(25),
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(25) : ChatifyColors.grey.withAlpha(25),
        onTap: _openFile,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: Center(child: FileTypeIcon(extension: file.extension, size: 28)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 4),
                    Text(formattedSize, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formattedDate,
                textAlign: TextAlign.end,
                style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
