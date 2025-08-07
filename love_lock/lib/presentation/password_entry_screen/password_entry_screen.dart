import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/numeric_keypad_widget.dart';
import './widgets/password_input_widget.dart';
import './widgets/welcome_header_widget.dart';

class PasswordEntryScreen extends StatefulWidget {
  const PasswordEntryScreen({Key? key}) : super(key: key);

  @override
  State<PasswordEntryScreen> createState() => _PasswordEntryScreenState();
}

class _PasswordEntryScreenState extends State<PasswordEntryScreen>
    with TickerProviderStateMixin {
  String _password = '';
  bool _hasError = false;
  String _errorMessage = '';
  int _failedAttempts = 0;
  bool _isTimeoutActive = false;
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;

  final String _correctPassword = '143';
  final int _maxFailedAttempts = 3;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _celebrationAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String key) {
    if (_isTimeoutActive) return;

    if (_password.length < 3) {
      setState(() {
        _password += key;
        _hasError = false;
        _errorMessage = '';
      });

      HapticFeedback.selectionClick();
    }
  }

  void _onEnterPressed() {
    if (_password.length != 3 || _isTimeoutActive) return;

    if (_password == _correctPassword) {
      _onPasswordSuccess();
    } else {
      _onPasswordError();
    }
  }

  void _onPasswordSuccess() {
    HapticFeedback.heavyImpact();
    _celebrationController.forward();

    // Navigate to love message screen after celebration
    Future.delayed(const Duration(milliseconds: 800), () {
      Navigator.pushReplacementNamed(context, '/love-message-screen');
    });
  }

  void _onPasswordError() {
    setState(() {
      _failedAttempts++;
      _hasError = true;
      _password = '';

      if (_failedAttempts >= _maxFailedAttempts) {
        _errorMessage = 'Too many attempts. Please wait a moment, love.';
        _isTimeoutActive = true;

        // Reset timeout after 30 seconds
        Future.delayed(const Duration(seconds: 30), () {
          if (mounted) {
            setState(() {
              _isTimeoutActive = false;
              _failedAttempts = 0;
              _hasError = false;
              _errorMessage = '';
            });
          }
        });
      } else {
        _errorMessage = 'Try again, love ❤️';
      }
    });

    HapticFeedback.heavyImpact();
  }

  void _onBackPressed() {
    // Exit app when back is pressed
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _onBackPressed();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _celebrationAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _celebrationAnimation.value,
                child: SingleChildScrollView(
                  child: Container(
                    width: 100.w,
                    constraints: BoxConstraints(
                      minHeight: 100.h -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 8.h),

                        // Welcome header with heart icon
                        const WelcomeHeaderWidget(),

                        SizedBox(height: 6.h),

                        // Password input dots
                        PasswordInputWidget(
                          password: _password,
                          hasError: _hasError,
                          errorMessage: _errorMessage,
                        ),

                        SizedBox(height: 4.h),

                        // Timeout message
                        if (_isTimeoutActive) ...[
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 6.w),
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.lightTheme.colorScheme.primary
                                    .withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'access_time',
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Text(
                                    'Please wait a moment before trying again. Your love is worth the patience! 💕',
                                    style: AppTheme
                                        .lightTheme.textTheme.bodyMedium
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 4.h),
                        ],

                        // Numeric keypad
                        Expanded(
                          child: NumericKeypadWidget(
                            onKeyPressed: _onKeyPressed,
                            onEnterPressed: _onEnterPressed,
                            isEnterEnabled:
                                _password.length == 3 && !_isTimeoutActive,
                          ),
                        ),

                        SizedBox(height: 2.h),

                        // Hint text
                        if (!_isTimeoutActive && _failedAttempts == 0) ...[
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            child: Text(
                              'Hint: Think of the three little words that mean everything 💝',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],

                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
