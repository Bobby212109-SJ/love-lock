import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PasswordInputWidget extends StatefulWidget {
  final String password;
  final bool hasError;
  final String errorMessage;

  const PasswordInputWidget({
    Key? key,
    required this.password,
    this.hasError = false,
    this.errorMessage = '',
  }) : super(key: key);

  @override
  State<PasswordInputWidget> createState() => _PasswordInputWidgetState();
}

class _PasswordInputWidgetState extends State<PasswordInputWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: 0,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void didUpdateWidget(PasswordInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) {
      _triggerShakeAnimation();
    }
  }

  void _triggerShakeAnimation() {
    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value * (widget.hasError ? 1 : 0), 0),
          child: Column(
            children: [
              Container(
                width: 80.w,
                padding: EdgeInsets.symmetric(
                  horizontal: 6.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.hasError
                        ? AppTheme.lightTheme.colorScheme.error
                        : AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.3),
                    width: widget.hasError ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.hasError
                          ? AppTheme.lightTheme.colorScheme.error
                              .withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPasswordDot(0),
                    SizedBox(width: 4.w),
                    _buildPasswordDot(1),
                    SizedBox(width: 4.w),
                    _buildPasswordDot(2),
                  ],
                ),
              ),
              if (widget.hasError) ...[
                SizedBox(height: 1.h),
                Text(
                  widget.errorMessage,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.error,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPasswordDot(int index) {
    bool isFilled = index < widget.password.length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 4.w,
      height: 4.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled
            ? (widget.hasError
                ? AppTheme.lightTheme.colorScheme.error
                : AppTheme.lightTheme.colorScheme.primary)
            : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        border: !isFilled
            ? Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.5),
                width: 1,
              )
            : null,
      ),
    );
  }
}
