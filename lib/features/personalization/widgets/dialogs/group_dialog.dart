import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../api/apis.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../chat/models/user_model.dart';
import '../../../group/models/group_model.dart';
import '../../../group/screens/about_group_screen.dart';
import '../../../group/screens/group_chat_screen.dart';
import '../../../group/screens/group_image_viewer_screen.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import 'light_dialog.dart';

class GroupDialog extends StatelessWidget {
  final GroupModel group;
  final Map<String, UserModel> users;

  const GroupDialog({
    super.key,
    required this.group,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * .6,
        height: MediaQuery.of(context).size.height * .35,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    FutureBuilder<String?>(
                      future: APIs.getMediaUrl(group.groupImage),
                      builder: (context, snapshot) {
                        final imageUrl = snapshot.data;

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: () {
                                final navigator = Navigator.of(context);

                                navigator.pop();
                                navigator.push(createPageRoute(GroupImageViewerScreen(group: group, image: snapshot.hasError ? null : imageUrl)));
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  _buildPlaceholder(),
                                  if (snapshot.connectionState == ConnectionState.done && !snapshot.hasError && imageUrl != null && imageUrl.isNotEmpty)
                                    CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => _buildPlaceholder(),
                                      errorWidget: (context, url, error) => _buildPlaceholder(),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(color: ChatifyColors.black.withAlpha((0.3 * 255).toInt()), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
                        padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.width * .01, horizontal: MediaQuery.of(context).size.width * .05),
                        child: Text(
                          group.groupName,
                          style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: SvgPicture.asset(
                    ChatifyVectors.messageOutline,
                    width: 30,
                    height: 30,
                    colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn),
                  ),
                  onPressed: () {
                    final chatGroup = GroupModel(
                      id: '',
                      ownerId: APIs.user.uid,
                      groupName: group.groupName,
                      groupImage: group.groupImage,
                      groupDescription: '',
                      createdAt: group.createdAt,
                      creatorName: APIs.user.displayName ?? S.of(context).unknownUser,
                      members: group.members,
                      pushToken: '',
                      lastMessageTimestamp: 0,
                    );

                    Navigator.push(context, createPageRoute(GroupChatScreen(group: chatGroup, user: APIs.me, users: users)));
                  },
                ),
                const SizedBox(width: 17),
                IconButton(
                  icon: Icon(Icons.call_outlined, size: 28, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 17),
                IconButton(
                  icon: Icon(Icons.videocam_outlined, size: 33, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 17),
                IconButton(
                  icon: Icon(Icons.info_outline_rounded, size: 28, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context, createPageRoute(AboutGroupScreen(group: group, users: users)));
                  },
                ),
                const SizedBox(width: 17),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: colorsController.getColor(colorsController.selectedColorScheme.value),
      child: const Center(child: Icon(Icons.group, color: ChatifyColors.white, size: 80)),
    );
  }
}

