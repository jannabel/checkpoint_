import 'dart:async';

import 'package:employee_checkpoint/features/employee/presentation/screens/employee_action_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/features/scan/presentation/providers/scan_provider.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with TickerProviderStateMixin {
  bool _isProcessing = false;
  bool _showSuccess = false;
  String _successMessage = '';
  String _successSubtitle = '';
  String _employeeName = '';

  IconData _successIcon = Icons.check_circle;
  Color _successColor = Colors.green;
  late AnimationController _animationController;
  late AnimationController _autoDismissController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  late AnimationController _backgroundController;
  late Animation<double> _backgroundAnimation;
  Timer? _timeUpdateTimer;

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 50), () {
          _focusNode.requestFocus();
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _autoDismissController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _autoDismissController,
      curve: Curves.easeInOut,
    ));
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));

    _backgroundController.forward();

    // Update colors every minute
    _timeUpdateTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    // _controller.dispose();
    _animationController.dispose();
    _autoDismissController.dispose();
    _backgroundController.dispose();
    _timeUpdateTimer?.cancel();
    super.dispose();
  }

  void _handleScan(String code) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _showSuccess = false;
    });

    try {
      final result =
          await ref.read(scanProvider.notifier).handleScan(code, context);
      if (mounted) {
        _showSuccessMessage(result);
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
    _controller.clear();
  }

  void _showSuccessMessage(ScanResult result) {
    setState(() {
      _successMessage = result.message;
      _successSubtitle = result.subtitle;
      _employeeName = result.employeeName;
      _successIcon = result.icon;
      _successColor = result.color;
      _showSuccess = true;
    });
    _animationController.forward();

    // Auto-dismiss after 2 seconds (reduced from 3 seconds)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _showSuccess) {
        _autoDismissController.forward().then((_) {
          if (mounted) {
            setState(() {
              _showSuccess = false;
            });
            _animationController.reset();
            _autoDismissController.reset();
          }
        });
      }
    });
  }

  void _resetScan() {
    setState(() {
      _showSuccess = false;
    });
    _animationController.reset();
    _autoDismissController.reset();
    ref.read(scanProvider.notifier).state = const AsyncValue.data(null);
  }

  void _testPerformance() async {
    final stopwatch = Stopwatch()..start();

    // Test with a sample employee ID
    await ref.read(scanProvider.notifier).handleScan('1', context);

    stopwatch.stop();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scan completed in ${stopwatch.elapsedMilliseconds}ms'),
          backgroundColor: stopwatch.elapsedMilliseconds < 2000
              ? Colors.green
              : Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
          animation: _backgroundAnimation,
          builder: (context, child) {
            final colors = getCurrentTimeColors();
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        color: Colors.white,
                        width: 400,
                        height: 400,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      TimeOfDay.now().format(context),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.get('scan_pass').toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 0,
                    width: 0,
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(),
                      focusNode: _focusNode,
                      keyboardType: TextInputType.none,
                      textInputAction: TextInputAction.done,
                      enableInteractiveSelection: false,
                      autofocus: true,
                      onSubmitted: (value) {
                        _handleScan(value);
                      },
                    ),
                  ),
                  if (scanState.isLoading || _isProcessing)
                    Center(
                      child: Container(
                          padding: const EdgeInsets.all(32),
                          margin: const EdgeInsets.all(32),
                          child: const Text('Cargando...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ))),
                    ),
                  if (scanState.hasError)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.get('error'),
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              scanState.error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _resetScan,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 32, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(l10n.get('try_again')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_showSuccess &&
                      !scanState.isLoading &&
                      !scanState.hasError)
                    Center(
                      child: AnimatedBuilder(
                        animation: Listenable.merge(
                            [_animationController, _autoDismissController]),
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: _animationController,
                                  curve: Curves.easeOutBack,
                                )),
                                child: Container(
                                  padding: const EdgeInsets.all(32),
                                  margin: const EdgeInsets.all(32),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 30,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Success icon with animated background
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: _successColor.withValues(
                                              alpha: 0.1),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: _successColor.withValues(
                                                  alpha: 0.3),
                                              blurRadius: 20,
                                              spreadRadius: 5,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          _successIcon,
                                          color: _successColor,
                                          size: 56,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      // Employee name
                                      Text(
                                        _employeeName,
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      // Success message
                                      Text(
                                        _successMessage,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: _successColor,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      // Subtitle
                                      Text(
                                        _successSubtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.black54,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      // Progress indicator for auto-dismiss
                                      Container(
                                        width: double.infinity,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.grey
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                        child: FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: _slideAnimation.value,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: _successColor,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
    );
  }
}
