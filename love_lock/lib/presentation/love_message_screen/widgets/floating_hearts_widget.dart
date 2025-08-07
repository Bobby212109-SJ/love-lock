import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class FloatingHeartsWidget extends StatefulWidget {
  const FloatingHeartsWidget({Key? key}) : super(key: key);

  @override
  State<FloatingHeartsWidget> createState() => _FloatingHeartsWidgetState();
}

class _FloatingHeartsWidgetState extends State<FloatingHeartsWidget>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late List<Animation<double>> _opacityAnimations;
  final int _heartCount = 6;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controllers = [];
    _animations = [];
    _opacityAnimations = [];

    for (int i = 0; i < _heartCount; i++) {
      final controller = AnimationController(
        duration: Duration(milliseconds: 3000 + _random.nextInt(2000)),
        vsync: this,
      );

      final animation = Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ));

      final opacityAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ));

      _controllers.add(controller);
      _animations.add(animation);
      _opacityAnimations.add(opacityAnimation);

      // Start animations with random delays
      Future.delayed(Duration(milliseconds: i * 500), () {
        if (mounted) {
          controller.repeat();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: List.generate(_heartCount, (index) {
          return AnimatedBuilder(
            animation: _controllers[index],
            builder: (context, child) {
              final progress = _animations[index].value;
              final opacity = _opacityAnimations[index].value;
              final screenHeight = MediaQuery.of(context).size.height;
              final screenWidth = MediaQuery.of(context).size.width;

              // Random horizontal position
              final xPosition = (index * 0.15 + 0.1) * screenWidth +
                  math.sin(_controllers[index].value * 2 * math.pi) * 30;

              // Vertical movement from bottom to top
              final yPosition = screenHeight * progress;

              return Positioned(
                left: xPosition,
                top: yPosition,
                child: Opacity(
                  opacity: opacity * (1 - progress),
                  child: Transform.scale(
                    scale: 0.5 + (1 - progress) * 0.5,
                    child: CustomIconWidget(
                      iconName: 'favorite',
                      color: AppTheme.lightTheme.primaryColor.withValues(
                        alpha: 0.6 + _random.nextDouble() * 0.4,
                      ),
                      size: 4.w + _random.nextDouble() * 2.w,
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
