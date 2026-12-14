import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class GradientRippleButton extends StatefulWidget {
  final Widget child;
  final Widget rippleChild;
  final VoidCallback? onTap;
  final List<Color> colors;
  final BorderRadius borderRadius;
  final Duration duration;
  final Color? splashColor;
  final Color? highlightColor;
  final Color? hoverColor;
  final double iconSize;

  const GradientRippleButton({
    super.key,
    required this.child,
    required this.rippleChild,
    required this.colors,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.duration = const Duration(milliseconds: 1000),
    this.splashColor,
    this.highlightColor,
    this.hoverColor,
    this.iconSize = 28,
  });

  @override
  State<GradientRippleButton> createState() => _GradientRippleButtonState();
}

class _GradientRippleButtonState extends State<GradientRippleButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Offset _tapPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant GradientRippleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  void _handleTapDown(TapDownDetails details) {
    final iconOffset = (40.0 - widget.iconSize) / 2;

    _tapPosition = Offset(details.localPosition.dx - iconOffset, details.localPosition.dy - iconOffset);
    _controller..stop()..reset()..forward();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: widget.borderRadius,
          splashColor: widget.splashColor,
          highlightColor: widget.highlightColor,
          hoverColor: widget.hoverColor,
          onTapDown: _handleTapDown,
          onTap: widget.onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              widget.child,
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: SizedBox(
                      width: widget.iconSize,
                      height: widget.iconSize,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (bounds) {
                              final corners = [Offset.zero, Offset(bounds.width, 0), Offset(0, bounds.height), Offset(bounds.width, bounds.height)];
                              final maxRadius = corners.map((point) => (point - _tapPosition).distance).reduce(math.max);
                              final progress = Curves.easeOutCubic.transform(_controller.value);
                              final radius = math.max(0.001, maxRadius * progress);
                              final opacity = (1 - _controller.value).clamp(0.0, 1.0);

                              return RadialGradient(
                                center: Alignment((_tapPosition.dx / bounds.width) * 2 - 1, (_tapPosition.dy / bounds.height) * 2 - 1),
                                radius: radius / math.min(bounds.width, bounds.height),
                                colors: [
                                  widget.colors.first.withValues(alpha: opacity),
                                  widget.colors.length > 1 ? widget.colors[1].withValues(alpha: opacity) : widget.colors.first.withValues(alpha: opacity),
                                  widget.colors.last.withValues(alpha: 0),
                                ],
                                stops: const [0.0, 0.72, 1.0],
                              ).createShader(bounds);
                            },
                            child: child,
                          );
                        },
                        child: widget.rippleChild,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
