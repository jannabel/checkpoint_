import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';

List<Color> getCurrentTimeColors() {
  final now = DateTime.now();
  final hour = now.hour;
  return timeBasedColors[hour] ?? timeBasedColors[12]!; // Default to midday
}

// Time-based color map (24-hour format)
final Map<int, List<Color>> timeBasedColors = {
  // Night (0-5 AM) - Dark blue/purple
  0: [
    const Color(0xFF0F0F23),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E)
  ],
  1: [
    const Color(0xFF0F0F23),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E)
  ],
  2: [
    const Color(0xFF0F0F23),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E)
  ],
  3: [
    const Color(0xFF0F0F23),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E)
  ],
  4: [
    const Color(0xFF0F0F23),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E)
  ],

  // Dawn (5-7 AM) - Purple to pink
  5: [
    const Color(0xFF2E1065),
    const Color(0xFF3730A3),
    const Color(0xFF4338CA)
  ],
  6: [
    const Color(0xFF7C3AED),
    const Color(0xFF8B5CF6),
    const Color(0xFFA78BFA)
  ],

  // Sunrise (7-9 AM) - Pink to orange
  7: [
    const Color(0xFFFF6B9D),
    const Color(0xFFFF8CC8),
    const Color(0xFFFFB3E6)
  ],
  8: [
    const Color(0xFFFF9A8B),
    const Color(0xFFFFA99F),
    const Color(0xFFFFD1C1)
  ],

  // Morning (9-12 PM) - Light blue/yellow
  9: [
    const Color(0xFFFFE066),
    const Color.fromARGB(255, 255, 225, 57),
    const Color(0xFFFFFBE6)
  ],
  10: [
    const Color(0xFFFFE066),
    const Color.fromARGB(255, 255, 225, 57),
    const Color(0xFFFFFBE6)
  ],
  11: [
    const Color(0xFFFFE066),
    const Color.fromARGB(255, 255, 225, 57),
    const Color(0xFFFFFBE6)
  ],

  // Midday (12-3 PM) - Bright blue
  12: [
    const Color(0xFF00BFFF),
    const Color(0xFF66D9FF),
    const Color(0xFFB3ECFF)
  ],
  13: [
    const Color(0xFF00BFFF),
    const Color(0xFF66D9FF),
    const Color(0xFFB3ECFF)
  ],
  14: [
    const Color(0xFF00BFFF),
    const Color(0xFF66D9FF),
    const Color(0xFFB3ECFF)
  ],

  // Afternoon (3-6 PM) - Warm blue to orange
  15: [
    const Color(0xFF87CEEB),
    const Color(0xFFB8E6FF),
    const Color(0xFFE8F4FD)
  ],
  16: [
    const Color(0xFFFFA726),
    const Color(0xFFFFCC80),
    const Color(0xFFFFF3E0)
  ],
  17: [
    const Color(0xFFFF8A65),
    const Color(0xFFFFAB91),
    const Color(0xFFFFF8E1)
  ],

  // Sunset (6-8 PM) - Orange to red
  18: [
    const Color(0xFFFF7043),
    const Color(0xFFFF9E80),
    const Color(0xFFFFE0B2)
  ],
  19: [
    const Color(0xFFFF5722),
    const Color(0xFFFF8A65),
    const Color(0xFFFFCC80)
  ],

  // Twilight (8-10 PM) - Purple
  20: [
    const Color(0xFFAB47BC),
    const Color(0xFFBA68C8),
    const Color(0xFFE1BEE7)
  ],
  21: [
    const Color(0xFF7B1FA2),
    const Color(0xFF9C27B0),
    const Color(0xFFBA68C8)
  ],

  // Night (10 PM-12 AM) - Dark purple/blue
  22: [
    const Color(0xFF3F51B5),
    const Color(0xFF5C6BC0),
    const Color(0xFF7986CB)
  ],
  23: [
    const Color(0xFF1A237E),
    const Color(0xFF303F9F),
    const Color(0xFF3F51B5)
  ],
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
        title: Image.asset(
          'assets/images/logo.png',
          color: Colors.white,
          width: 200,
          height: 200,
        ),
      ),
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
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Header
                    const SizedBox(height: 50),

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
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
                          const Text(
                            '¿Qué deseas hacer?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 60),

                          // Break slide button
                          SlideToActionButton(
                            title: 'Desliza para tomar un descanso',
                            icon: Icons.coffee,
                            color: Colors.orange,
                            onCompleted: _handleBreakCompleted,
                          ),

                          const SizedBox(height: 30),

                          // Checkout slide button
                          SlideToActionButton(
                            title: 'Desliza para salir',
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
          );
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
    if (_isCompleted) return;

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
    if (_isCompleted) return;

    if (_dragValue < 1.0) {
      setState(() {
        _dragValue = 0.0;
      });
    }
  }

  void _complete() {
    setState(() {
      _isCompleted = true;
    });
    _controller.forward();

    // Haptic feedback
    // HapticFeedback.mediumImpact();

    Future.delayed(const Duration(milliseconds: 500), () {
      widget.onCompleted();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          // Background progress
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(38),
              child: LinearProgressIndicator(
                value: _isCompleted ? 1.0 : _dragValue,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation(
                  widget.color.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),

          // Text with sliding hint
          Center(
            child: AnimatedOpacity(
              opacity: _dragValue < 0.8 ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShinyText(
                    text: widget.title,
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_dragValue < 0.1) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.double_arrow,
                      color: Colors.black45,
                      size: 16,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Sliding circle
          Positioned(
            left: _isCompleted
                ? null
                : 8 + (_dragValue * (MediaQuery.of(context).size.width - 140)),
            right: _isCompleted ? 8 : null,
            top: 8,
            child: GestureDetector(
              onHorizontalDragUpdate: _onPanUpdate,
              onHorizontalDragEnd: _onPanEnd,
              onTap: null, // Disable tap to ensure only sliding works
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: _isCompleted ? widget.color : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 30,
                          )
                        : Icon(
                            widget.icon,
                            color: widget.color,
                            size: 30,
                          ),
                  );
                },
              ),
            ),
          ),
        ],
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
