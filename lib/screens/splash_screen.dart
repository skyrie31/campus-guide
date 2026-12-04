import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onComplete;
  final bool waiting;
  const SplashScreen({super.key, this.onComplete, this.waiting = false});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completed = false;

  late final Animation<double> _mapScaleAnimation;
  late final Animation<Offset> _mapOffsetAnimation;
  late final Animation<double> _pathAnimation;
  late final Animation<double> _markerPulseAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _mapScaleAnimation = Tween<double>(begin: 1.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _mapOffsetAnimation =
        Tween<Offset>(
          begin: const Offset(-0.08, -0.05),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
          ),
        );

    _pathAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.65, curve: Curves.easeInOut),
      ),
    );

    _markerPulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 0.8, curve: Curves.easeInOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.85, curve: Curves.easeIn),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_completed) {
        _completed = true;
        widget.onComplete?.call();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned.fill(
                child: Transform.scale(
                  scale: _mapScaleAnimation.value,
                  child: Transform.translate(
                    offset: _mapOffsetAnimation.value * size.width,
                    child: Opacity(
                      opacity: 0.85,
                      child: Image.asset(
                        'assets/images/DNSC_MAP.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFF0F4F1),
                            child: const Center(
                              child: Icon(
                                Icons.map_outlined,
                                size: 100,
                                color: Colors.green,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.3),
                        Colors.white.withValues(alpha: 0.85),
                        Colors.white,
                      ],
                      stops: const [0.0, 0.55, 0.85],
                    ),
                  ),
                ),
              ),

              Positioned.fill(
                child: CustomPaint(
                  painter: NavigationPathPainter(
                    progress: _pathAnimation.value,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              ),

              _buildAnimatedMarker(size),

              Positioned(
                left: 0,
                right: 0,
                top: size.height * 0.42,
                bottom: 0,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Image.asset(
                              'assets/images/campus_guide_logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.school,
                                  size: 40,
                                  color: Color(0xFF2E7D32),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'CampusGuide',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                              letterSpacing: 0.8,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Your campus assistant',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (widget.waiting) ...[
                            const SizedBox(height: 12),
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(),
                            ),
                            const SizedBox(height: 8),
                            const Text('Checking your session?'),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAnimatedMarker(Size size) {
    final currentPos = Offset(
      size.width * (0.3 + 0.4 * _pathAnimation.value),
      size.height * (0.45 - 0.15 * _pathAnimation.value),
    );

    return Positioned(
      left: currentPos.dx - 20,
      top: currentPos.dy - 40,
      child: Transform.scale(
        scale: _markerPulseAnimation.value,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF2E7D32),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.navigation_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            Container(width: 4, height: 6, color: const Color(0xFF2E7D32)),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NAVIGATION PATH PAINTER
// ============================================================

class NavigationPathPainter extends CustomPainter {
  final double progress;
  final Color color;

  NavigationPathPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    final start = Offset(size.width * 0.3, size.height * 0.45);

    final controlPoint1 = Offset(size.width * 0.45, size.height * 0.48);

    final controlPoint2 = Offset(size.width * 0.55, size.height * 0.32);

    final end = Offset(size.width * 0.7, size.height * 0.30);

    path.moveTo(start.dx, start.dy);

    path.cubicTo(
      controlPoint1.dx,
      controlPoint1.dy,
      controlPoint2.dx,
      controlPoint2.dy,
      end.dx,
      end.dy,
    );

    final pathMetrics = path.computeMetrics();

    for (final metric in pathMetrics) {
      final extractPath = metric.extractPath(0.0, metric.length * progress);

      const double dashWidth = 8.0;
      const double dashSpace = 6.0;

      double distance = 0.0;

      final dashPathMetrics = extractPath.computeMetrics();

      for (final dashMetric in dashPathMetrics) {
        while (distance < dashMetric.length) {
          final endDistance = (distance + dashWidth) < dashMetric.length
              ? distance + dashWidth
              : dashMetric.length;

          canvas.drawPath(dashMetric.extractPath(distance, endDistance), paint);

          distance += dashWidth + dashSpace;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant NavigationPathPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
