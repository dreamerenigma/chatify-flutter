import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../models/system_ai_model.dart';
import '../icons/assistant_ai_animated_icon.dart';

class SystemAIAppBar extends StatelessWidget implements PreferredSizeWidget {
  final SystemAIModel assistant;
  final VoidCallback? onInfoTap;
  final VoidCallback? onNewConversation;
  final VoidCallback? onHistoryTap;

  const SystemAIAppBar({
    super.key,
    required this.assistant,
    this.onInfoTap,
    this.onNewConversation,
    this.onHistoryTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.grey))),
      child: AppBar(
        backgroundColor: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.lightGrey,
        surfaceTintColor: ChatifyColors.transparent,
        elevation: 0,
        titleSpacing: -5,
        leadingWidth: 55,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, size: 25), onPressed: () => Navigator.pop(context)),
        title: _buildAssistantInfo(context),
      ),
    );
  }

  Widget _buildAssistantInfo(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(8),
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: onInfoTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.steelGrey,
                child: ClipOval(
                  child: Image.network(
                    assistant.avatar,
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => AssistantAiAnimatedIcon(size: 30),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(assistant.name, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                        ),
                        const SizedBox(width: 5),
                        SvgPicture.asset(ChatifyVectors.starburstCheck, width: 16, height: 16, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                      ],
                    ),
                    Text(
                      'с ${assistant.modelId}', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
