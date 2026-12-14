import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../api/apis.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../../utils/helper/date_util.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../chat/models/user_model.dart';
import '../../../group/models/group_model.dart';
import '../../../group/screens/group_chat_screen.dart';
import '../../../home/widgets/dialogs/edit_settings_chat_dialog.dart';
import '../dialogs/group_dialog.dart';
import '../dialogs/light_dialog.dart';

class GroupCard extends StatefulWidget {
  final GroupModel group;
  final bool showMembers;
  final bool showDate;
  final bool isSelected;
  final bool showBackground;
  final String currentUser;
  final Map<String, UserModel> users;
  final ValueChanged<GroupModel> onGroupSelected;

  const GroupCard({
    super.key,
    required this.group,
    required this.users,
    required this.currentUser,
    required this.onGroupSelected,
    required this.isSelected,
    this.showMembers = false,
    this.showBackground = true,
    this.showDate = true,
  });

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  bool isLongPressed = false;

  String _buildMembersText() {
    final members = widget.group.members.map((id) => widget.users[id]).whereType<UserModel>().toList();

    return members.take(3).map((user) => user.name.trim()).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final bool isCreatedByCurrentUser = widget.group.creatorName == widget.currentUser;
    final bool isHighlighted = widget.isSelected;

    return Card(
      margin: EdgeInsets.only(
        left: widget.showBackground ? (Platform.isWindows ? 16 : 8) : 0,
        right: widget.showBackground ? (Platform.isWindows ? 15 : 8) : 0,
        bottom: widget.showBackground ? 6 : 0,
      ),
      elevation: isHighlighted ? 4 : 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.showBackground ? 15 : 0)),
      color: widget.showBackground
        ? (isHighlighted ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()) : null)
        : (context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.white),
      child: GestureDetector(
        onLongPress: () {
          widget.onGroupSelected(widget.group);
        },
        onSecondaryTapDown: (details) {
          if (Platform.isWindows) {
            Future.delayed(Duration(milliseconds: 100), () {
              showEditSettingsChatDialog(context, details.localPosition);
            });
          }
        },
        onLongPressUp: () {
          if (isWindows) {
            setState(() {
              isLongPressed = false;
            });
          }
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.showBackground ? 15 : 0),
            color: widget.showBackground
              ? (isHighlighted ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()) : context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground)
              : (context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.white),
          ),
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            borderRadius: BorderRadius.circular(widget.showBackground ? 15 : 0),
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              final group = GroupModel(
                id: widget.group.id,
                ownerId: APIs.user.uid,
                groupName: widget.group.groupName,
                groupImage: widget.group.groupImage,
                groupDescription: '',
                createdAt: widget.group.createdAt,
                creatorName: widget.group.creatorName,
                members: widget.group.members,
                pushToken: '',
                lastMessageTimestamp: 0,
              );

              if (Platform.isWindows) {
                widget.onGroupSelected(group);
              } else {
                Navigator.push(context, createPageRoute(GroupChatScreen(group: group, user: APIs.me, users: widget.users)));
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.centerRight,
                    clipBehavior: Clip.none,
                    children: [
                      FutureBuilder<String?>(
                        future: APIs.getMediaUrl(widget.group.groupImage),
                        builder: (context, snapshot) {
                          final imageUrl = snapshot.data;

                          return GestureDetector(
                            onTap: () {
                              showDialog(context: context, builder: (_) => GroupDialog(group: widget.group, users: widget.users));
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(23),
                              child: CachedNetworkImage(
                                width: widget.showBackground ? (Platform.isWindows ? 46 : DeviceUtils.getScreenHeight(context) * .055) : 40,
                                height: widget.showBackground ? (Platform.isWindows ? 46 : DeviceUtils.getScreenHeight(context) * .055) : 40,
                                imageUrl: imageUrl ?? '',
                                fit: BoxFit.cover,
                                imageBuilder: (context, imageProvider) => CircleAvatar(backgroundImage: imageProvider),
                                placeholder: (context, url) => CircleAvatar(
                                  backgroundColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey,
                                  foregroundColor:  context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey,
                                  child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))),
                                ),
                                errorWidget: (context, url, error) => CircleAvatar(
                                  backgroundColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey,
                                  foregroundColor:  context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey,
                                  child: SvgPicture.asset(ChatifyVectors.groups, width: 26, height: 26, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.iconGrey, BlendMode.srcIn)),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      if (widget.isSelected)
                        Positioned(
                          bottom: -3,
                          right: -2,
                          child: Container(
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorsController.getColor(colorsController.selectedColorScheme.value),
                              border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                            ),
                            child: const Icon(Icons.check_rounded, size: 16, color: ChatifyColors.black),
                          ),
                        ),
                      Positioned(
                        right: -3,
                        bottom: -2,
                        child: Container(
                          width: 25,
                          height: 25,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: ChatifyColors.nightGrey, border: Border.all(color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white, width: 2)),
                          child: SvgPicture.asset(ChatifyVectors.timerOutline, width: 15, height: 15, colorFilter: const ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                widget.group.groupName,
                                style: TextStyle(fontSize: Platform.isWindows ? ChatifySizes.fontSizeSm : ChatifySizes.fontSizeMd, fontWeight: Platform.isWindows ? FontWeight.w400 : FontWeight.bold, fontFamily: 'Helvetica'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.showDate) ...[
                              SizedBox(width: 10),
                              Text(
                                DateUtil.formatDateTime(widget.group.createdAt),
                                style: TextStyle( color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 2),
                        if (widget.showMembers)
                          Text(
                            _buildMembersText(),
                            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          Text(
                            isCreatedByCurrentUser ? S.of(context).youCreatedGroup : '${S.of(context).groupHasBeenCreated} ${widget.group.creatorName}',
                            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

