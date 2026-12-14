import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../utils/constants/app_vectors.dart';

class AssistantAiAnimatedIcon extends StatefulWidget {
  final double size;

  const AssistantAiAnimatedIcon({
    super.key,
    this.size = 100,
  });

  @override
  State<AssistantAiAnimatedIcon> createState() => _ChatifyAiAnimatedIconState();
}

class _ChatifyAiAnimatedIconState extends State<AssistantAiAnimatedIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [Color(0xFF00E5FF), Color(0xFF2979FF), Color(0xFF9C27B0), Color(0xFFFF4081), Color(0xFFFFB74D), Color(0xFF00E5FF)],
              transform: GradientRotation(_controller.value * 6.28318),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: SvgPicture.asset(ChatifyVectors.chatAi, width: widget.size, height: widget.size),
    );
  }
}
