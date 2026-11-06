import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';

import '../../../../core/enums/message_status_type.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/helper/date_util.dart';
import '../../models/bot_message_model.dart';

class BotMessageMeta extends StatelessWidget {
  final BotMessageModel message;
  final bool isWebOrWindows;

  const BotMessageMeta({
    super.key,
    required this.message,
    this.isWebOrWindows = false,
  });

  @override
  Widget build(BuildContext context) {
    final timestamp = Timestamp.fromDate(message.createdAt);
    final formattedTime = DateUtil.getFormattedTime(context: context, time: timestamp);
    final formattedDate = DateUtil.getFormattedDateLabel(context: context, timestamp: timestamp);

    final defaultColor = context.isDarkMode ? ChatifyColors.buttonDisabled : ChatifyColors.darkGrey;
    final Color iconColor;
    final String iconPath;

    switch (message.status) {
      case MessageStatus.sending:
        iconColor = defaultColor;
        iconPath = ChatifyVectors.timeRound;
      case MessageStatus.sent:
        iconColor = defaultColor;
        iconPath = ChatifyVectors.checkRounded;
      case MessageStatus.delivered:
        iconColor = ChatifyColors.buttonDisabled;
        iconPath = ChatifyVectors.doubleCheck;
      case MessageStatus.read:
        iconColor = ChatifyColors.lightBlueLink;
        iconPath = ChatifyVectors.doubleCheck;
      case MessageStatus.failed:
        iconColor = ChatifyColors.red;
        iconPath = ChatifyVectors.warningOutline;
    }

    final iconSize = isWebOrWindows ? 13.0 : 18.0;

    return Align(
      alignment: Alignment.centerRight,
      widthFactor: 1,
      child: Tooltip(
        verticalOffset: -50,
        waitDuration: const Duration(milliseconds: 800),
        exitDuration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        message: '$formattedDate, $formattedTime',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(formattedTime, style: TextStyle(color: defaultColor, fontSize: isWebOrWindows ? 10 : ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400, height: 1.2)),
            const SizedBox(width: 4),
            SvgPicture.asset(iconPath, width: iconSize, height: iconSize, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn)),
          ],
        ),
      ),
    );
  }
}
