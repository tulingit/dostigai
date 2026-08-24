import 'package:flutter/material.dart';
import 'package:dostigai_flutter/core/theme_provider.dart';

/// Фоновый градиент, который двигается за касанием пальца.
/// Оборачивает весь экран, создавая эффект живого фона.
/// Использует акцентные цвета из ThemeProvider (те, что выбраны в оформлении).
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const AnimatedGradientBackground({super.key, required this.child});

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState
    extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  Alignment _touchAlignment = Alignment.center;
  Alignment _targetAlignment = Alignment.center;

  late AnimationController _controller;
  late Animation<Alignment> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = AlignmentTween(
      begin: Alignment.center,
      end: Alignment.center,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateTouchAlignment(Offset localPosition, Size size) {
    final alignX = ((localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final alignY = ((localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);

    setState(() {
      _targetAlignment = Alignment(alignX * 0.3, alignY * 0.3);

      _animation = AlignmentTween(
        begin: _touchAlignment,
        end: _targetAlignment,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );

      _controller.reset();
      _controller.forward();
    });
  }

  void _onPointerUp() {
    setState(() {
      _targetAlignment = Alignment.center;

      _animation = AlignmentTween(
        begin: _touchAlignment,
        end: _targetAlignment,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );

      _controller.reset();
      _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeProvider.of(context)?.accentColors ?? AccentColors.orange;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Color> gradientColors;
    if (isDark) {
      // Тёмная тема: базовый чёрный + акцентный цвет в 2 оттенках (приглушённый)
      gradientColors = [
        const Color(0xFF0A0A0A),
        accent.primary.withValues(alpha: 0.25),
        accent.primary.withValues(alpha: 0.08),
        const Color(0xFF0A0A0A),
      ];
    } else {
      // Светлая тема: белый + акцентный цвет в бледных оттенках
      gradientColors = [
        const Color(0xFFF8F8FF),
        accent.primary.withValues(alpha: 0.10),
        accent.secondary.withValues(alpha: 0.06),
        const Color(0xFFF8F8FF),
      ];
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return Listener(
          onPointerDown: (event) {
            _updateTouchAlignment(event.localPosition, size);
          },
          onPointerMove: (event) {
            _updateTouchAlignment(event.localPosition, size);
          },
          onPointerUp: (_) => _onPointerUp(),
          onPointerCancel: (_) => _onPointerUp(),
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              _touchAlignment = _animation.value;

              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: gradientColors,
                    center: Alignment(
                      _animation.value.x * 0.5 + 0.5,
                      _animation.value.y * 0.5 + 0.5,
                    ),
                    radius: 0.8,
                    stops: const [0.0, 0.3, 0.7, 1.0],
                  ),
                ),
                child: child,
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }

}
