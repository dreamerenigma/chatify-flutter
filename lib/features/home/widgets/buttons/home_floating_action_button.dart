import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import 'gradient_ripple_button.dart';

class HomeFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final VoidCallback onAiPressed;
  final bool isEmpty;
  final Color backgroundColor;
  final bool showAiButton;
  final bool hasAiAssistants;

  const HomeFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.onAiPressed,
    required this.isEmpty,
    required this.backgroundColor,
    required this.showAiButton,
    required this.hasAiAssistants,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isEmpty ? 260 : 64,
      height: 120,
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: 5,
            right: 0,
            child: isEmpty && !hasAiAssistants
              ? FloatingActionButton.extended(
                  heroTag: 'home',
                  onPressed: onPressed,
                  elevation: 2,
                  backgroundColor: backgroundColor,
                  foregroundColor: ChatifyColors.white,
                  icon: SvgPicture.asset(ChatifyVectors.chatsAdd, width: 26, height: 26, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                  label: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text('Отправить сообщение', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.black, fontWeight: FontWeight.w400)),
                  ),
                )
                : FloatingActionButton(
                    heroTag: 'home',
                    onPressed: onPressed,
                    elevation: 2,
                    backgroundColor: backgroundColor,
                    foregroundColor: ChatifyColors.white,
                    child: SvgPicture.asset(ChatifyVectors.chatsAdd, width: 26, height: 26, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                  ),
          ),
          if (showAiButton)
            Positioned(
              right: 7,
              bottom: 85,
              child: GradientRippleButton(
                onTap: onAiPressed,
                colors: [ChatifyColors.purple, ChatifyColors.lightBlue, ChatifyColors.primary],
                borderRadius: BorderRadius.circular(12),
                duration: const Duration(milliseconds: 1000),
                iconSize: 28,
                splashColor: ChatifyColors.transparent,
                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                rippleChild: SvgPicture.asset(
                  ChatifyVectors.chatAi,
                  width: 28,
                  height: 28,
                  colorFilter: const ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn),
                ),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.softGrey,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: ChatifyColors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      ChatifyVectors.chatAi,
                      width: 28,
                      height: 28,
                      colorFilter: const ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
