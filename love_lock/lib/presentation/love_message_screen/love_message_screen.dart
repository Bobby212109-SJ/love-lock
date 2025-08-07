import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/animated_heart_widget.dart';
import './widgets/floating_hearts_widget.dart';
import './widgets/gradient_background_widget.dart';
import './widgets/love_message_text_widget.dart';
import './widgets/start_over_button_widget.dart';

class LoveMessageScreen extends StatefulWidget {
  const LoveMessageScreen({Key? key}) : super(key: key);

  @override
  State<LoveMessageScreen> createState() => _LoveMessageScreenState();
}

class _LoveMessageScreenState extends State<LoveMessageScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimationController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _preventScreenshots();
    _triggerHapticFeedback();
  }

  void _setupAnimations() {
    _mainAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainAnimationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));

    _mainAnimationController.forward();
  }

  void _preventScreenshots() {
    // Prevent screenshots on both platforms
    try {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
        overlays: [],
      );
    } catch (e) {
      // Handle gracefully if not supported
    }
  }

  void _triggerHapticFeedback() {
    // Heart rhythm haptic pattern
    Future.delayed(const Duration(milliseconds: 500), () {
      HapticFeedback.mediumImpact();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      HapticFeedback.lightImpact();
    });
  }

  void _handleStartOver() {
    HapticFeedback.mediumImpact();
    Navigator.pushReplacementNamed(context, '/password-entry-screen');
  }

  void _handleHeartLongPress() {
    HapticFeedback.heavyImpact();
    // Trigger special heart rhythm pattern
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.lightImpact();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      HapticFeedback.lightImpact();
    });
  }

  void _handleBackNavigation() {
    Navigator.pushReplacementNamed(context, '/password-entry-screen');
  }

  @override
  void dispose() {
    _mainAnimationController.dispose();
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
      child: Scaffold(
        body: GradientBackgroundWidget(
          child: SafeArea(
            child: AnimatedBuilder(
              animation: _fadeInAnimation,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Stack(
                    children: [
                      // Floating hearts background
                      const Positioned.fill(
                        child: FloatingHeartsWidget(),
                      ),

                      // Main content
                      Positioned.fill(
                        child: Column(
                          children: [
                            // Top spacing
                            SizedBox(height: 8.h),

                            // Animated heart
                            AnimatedHeartWidget(
                              onLongPress: _handleHeartLongPress,
                            ),

                            // Spacing between heart and message
                            SizedBox(height: 6.h),

                            // Love message text
                            const Expanded(
                              child: Center(
                                child: LoveMessageTextWidget(),
                              ),
                            ),

                            // Start over button
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              child: StartOverButtonWidget(
                                onPressed: _handleStartOver,
                              ),
                            ),

                            // Bottom spacing and attribution
                            SizedBox(height: 4.h),

                            Text(
                              'Made with ♥',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 10.sp,
                                letterSpacing: 1.0,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: 2.h),
                          ],
                        ),
                      ),

                      // Pull-down gesture detector
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 10.h,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            if (details.delta.dy > 5) {
                              _handleBackNavigation();
                            }
                          },
                          child: Container(
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
