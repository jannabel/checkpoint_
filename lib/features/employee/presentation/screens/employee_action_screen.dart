import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';

String getCurrentTimeImage() {
  final now = DateTime.now();
  final hour = now.hour ~/ 8; // 0 for 0-7, 1 for 8-15, 2 for 16-23

  if (hour > 0 && hour < 12) {
    return timedbasedImages[0]!; // Default to morning image
  } else if (hour > 12 && hour < 18) {
    return timedbasedImages[1]!; // Default to afternoon image
  } else if (hour > 18 && hour < 24) {
    return timedbasedImages[2]!; // Default to night image
  }

  return timedbasedImages[0]!;
}

var timedbasedImages = {
  0: 'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images/background/morning.png',
  1: 'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images/background/afternoon.png',
  2: 'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images/background/night.png',
};

class EmployeeActionScreen extends ConsumerStatefulWidget {
  const EmployeeActionScreen({
    super.key,
    required this.employeeName,
    required this.l10n,
  });
  final String employeeName;
  final AppLocalizations l10n;
  @override
  ConsumerState<EmployeeActionScreen> createState() =>
      _EmployeeActionScreenState();
}

class _EmployeeActionScreenState extends ConsumerState<EmployeeActionScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late Animation<double> _backgroundAnimation;
  Timer? _timeUpdateTimer;

  @override
  void initState() {
    super.initState();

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
    _backgroundController.dispose();
    _timeUpdateTimer?.cancel();
    super.dispose();
  }

  void _handleBreakCompleted() {
    Navigator.of(context).pop(true);
  }

  void _handleCheckoutCompleted() {
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var image = getCurrentTimeImage();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: const SizedBox(),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'Cerrar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
        title: Image.network(
          'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images//logo.PNG',
          color: Colors.white,
          width: 200,
          height: 200,
        ),
      ),
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.1),
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  child: SafeArea(
                    child: Column(
                      children: [
                        // Header
                        const SizedBox(height: 50),

                        const SizedBox(height: 40),
                        Text(
                          widget.employeeName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Main content
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 50),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Time display

                              const SizedBox(height: 40),

                              // Welcome message
                              Text(
                                l10n.get('what_do_you_want_to_do'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 60),

                              // Break slide button
                              SlideToActionButton(
                                title: l10n.get('slide_to_take_a_break'),
                                icon: Icons.coffee,
                                color: Colors.orange,
                                onCompleted: _handleBreakCompleted,
                              ),

                              const SizedBox(height: 30),

                              // Checkout slide button
                              SlideToActionButton(
                                title: l10n.get('slide_to_checkout'),
                                icon: Icons.logout,
                                color: Colors.red,
                                onCompleted: _handleCheckoutCompleted,
                              ),

                              const SizedBox(height: 60),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ));
        },
      ),
    );
  }
}

class SlideToActionButton extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onCompleted;

  const SlideToActionButton({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onCompleted,
  });

  @override
  State<SlideToActionButton> createState() => _SlideToActionButtonState();
}

class _SlideToActionButtonState extends State<SlideToActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _dragValue = 0.0;
  bool _isCompleted = false;
  bool _isDisabled = false;
  DateTime? _lastTapTime;

  static const Duration _doubleTapPreventionDuration =
      Duration(milliseconds: 500);
  static const Duration _postCompletionDisableDuration = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isCompleted || _isDisabled) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final maxDragDistance =
        screenWidth - 140; // Account for padding and button size

    setState(() {
      _dragValue =
          (_dragValue + details.delta.dx / maxDragDistance).clamp(0.0, 1.0);
    });

    if (_dragValue >= 0.95) {
      // Trigger at 95% to make it easier
      _complete();
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isCompleted || _isDisabled) return;

    if (_dragValue < 1.0) {
      setState(() {
        _dragValue = 0.0;
      });
    }
  }

  void _complete() {
    final now = DateTime.now();

    // Prevent double-tap completion
    if (_lastTapTime != null &&
        now.difference(_lastTapTime!) < _doubleTapPreventionDuration) {
      return;
    }

    if (_isCompleted || _isDisabled) return;

    _lastTapTime = now;

    setState(() {
      _isCompleted = true;
      _isDisabled = true;
    });
    _controller.forward();

    // Haptic feedback
    // HapticFeedback.mediumImpact();

    Future.delayed(const Duration(milliseconds: 500), () {
      widget.onCompleted();

      // Keep the button disabled for a short period to prevent accidental re-triggering
      Future.delayed(_postCompletionDisableDuration, () {
        if (mounted) {
          setState(() {
            _isDisabled = false;
            _isCompleted = false;
            _dragValue = 0.0;
          });
          _controller.reset();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _isDisabled
          ? null
          : () {
              _complete();
            },
      child: Opacity(
        opacity: _isDisabled ? 0.6 : 1.0,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: 300,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: _isDisabled ? 0.3 : 0.5),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: widget.color.withValues(alpha: _isDisabled ? 0.2 : 0.3),
              width: 2,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isCompleted ? Icons.check : widget.icon,
                  color: Colors.white,
                  size: 50,
                ),
                Text(
                  _isCompleted ? 'Completed' : widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_isDisabled && !_isCompleted)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Please wait...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom color list tween for smooth background transitions
class ColorListTween extends Tween<List<Color>> {
  ColorListTween({required List<Color> begin, required List<Color> end})
      : super(begin: begin, end: end);

  @override
  List<Color> lerp(double t) {
    final beginColors = begin!;
    final endColors = end!;

    return List.generate(beginColors.length, (index) {
      return Color.lerp(beginColors[index], endColors[index], t)!;
    });
  }
}

class ShinyText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const ShinyText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  State<ShinyText> createState() => _ShinyTextState();
}

class _ShinyTextState extends State<ShinyText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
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
          shaderCallback: (bounds) {
            final shimmerWidth = bounds.width;
            final shimmerPosition =
                _controller.value * shimmerWidth * 2 - shimmerWidth;

            return LinearGradient(
              colors: const [
                Colors.transparent,
                Colors.white,
                Colors.transparent,
              ],
              stops: const [0.3, 0.5, 0.7],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              transform: GradientTranslation(shimmerPosition),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: Text(
        widget.text,
        style: widget.style,
      ),
    );
  }
}

class GradientTranslation extends GradientTransform {
  final double offsetX;

  const GradientTranslation(this.offsetX);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(offsetX, 0, 0);
  }
}
