import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/campus_navigation.dart';
import '../services/shared_campus_data.dart';
import '../theme/app_colors.dart';

/// The image and painter always occupy the same aspect-ratio child, so pan,
/// zoom, rotation of the device and fullscreen cannot separate their coordinates.
class NavigationMap extends StatefulWidget {
  final CampusRoute? route;
  final String? selectedId;
  const NavigationMap({super.key, this.route, this.selectedId});
  @override
  State<NavigationMap> createState() => _NavigationMapState();
}

class _NavigationMapState extends State<NavigationMap> {
  final controller = TransformationController();
  Size? lastSize;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void zoom(double factor) {
    final current = controller.value.getMaxScaleOnAxis(),
        next = (current * factor).clamp(1.0, 6.0);
    controller.value = controller.value.clone()
      ..scaleByDouble(next / current, next / current, 1, 1);
  }

  void fit(Size size) {
    final points = widget.route?.points ?? [];
    if (points.length < 2) {
      controller.value = Matrix4.identity();
      return;
    }
    final left = points.map((p) => p.x).reduce(math.min),
        right = points.map((p) => p.x).reduce(math.max),
        top = points.map((p) => p.y).reduce(math.min),
        bottom = points.map((p) => p.y).reduce(math.max);
    final scale = math.min(
      2.6,
      math.max(
        1.0,
        math.min(
          (size.width - 40) / math.max(30, (right - left) * size.width),
          (size.height - 40) / math.max(30, (bottom - top) * size.height),
        ),
      ),
    );
    controller.value = Matrix4.identity()
      ..translateByDouble(
        size.width / 2 - (left + right) / 2 * size.width * scale,
        size.height / 2 - (top + bottom) / 2 * size.height * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(
        constraints.maxWidth,
        constraints.maxWidth * 589 / 1024,
      );
      if (lastSize != size) {
        lastSize = size;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) fit(size);
        });
      }
      final d = SharedCampusData.details(widget.selectedId ?? '');
      final marker =
          CampusNavigation.current?.markers[widget.selectedId] ??
          (d['position'] != null
              ? MapPoint.json(Map<String, dynamic>.from(d['position']))
              : null);
      return Column(
        children: [
          Material(
            color: Colors.white,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Campus map'),
                ),
                IconButton(
                  tooltip: 'Zoom in',
                  onPressed: () => zoom(1.3),
                  icon: const Icon(Icons.add),
                ),
                IconButton(
                  tooltip: 'Zoom out',
                  onPressed: () => zoom(1 / 1.3),
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  tooltip: 'Fit route',
                  onPressed: () => fit(size),
                  icon: const Icon(Icons.route_outlined),
                ),
                IconButton(
                  tooltip: 'Reset map',
                  onPressed: () => controller.value = Matrix4.identity(),
                  icon: const Icon(Icons.fit_screen),
                ),
              ],
            ),
          ),
          ClipRect(
            child: InteractiveViewer(
              transformationController: controller,
              minScale: 1,
              maxScale: 6,
              boundaryMargin: const EdgeInsets.all(120),
              child: SizedBox.fromSize(
                size: size,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/DNSC_MAP.jpg',
                      fit: BoxFit.fill,
                      semanticLabel: 'Original DNSC campus map. Printed reference, not live GPS.',
                    ),
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: controller,
                        builder: (context, child) => CustomPaint(
                          painter: _RoutePainter(
                            widget.route,
                            marker,
                            controller.value.getMaxScaleOnAxis(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _RoutePainter extends CustomPainter {
  final CampusRoute? route;
  final MapPoint? marker;
  final double zoom;
  _RoutePainter(this.route, this.marker, this.zoom);
  @override
  void paint(Canvas canvas, Size size) {
    Offset at(MapPoint p) => Offset(p.x * size.width, p.y * size.height);
    if (marker != null) {
      canvas.drawCircle(at(marker!), 7 / zoom, Paint()..color = Colors.white);
      canvas.drawCircle(
        at(marker!),
        5 / zoom,
        Paint()..color = AppColors.primary,
      );
    }
    if (route?.status != 'available') return;
    final path = Path()
      ..moveTo(at(route!.points.first).dx, at(route!.points.first).dy);
    for (final p in route!.points.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 / zoom
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 / zoom
        ..strokeJoin = StrokeJoin.round,
    );
    for (final step in route!.steps) {
      final p = at(route!.points[step.startIndex]);
      canvas.drawCircle(p, 8 / zoom, Paint()..color = AppColors.primary);
      final text = TextPainter(
        text: TextSpan(
          text: '${step.number}',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10 / zoom,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
    }
    final a = at(route!.points[route!.points.length - 2]),
        b = at(route!.points.last),
        angle = math.atan2(b.dy - a.dy, b.dx - a.dx);
    final arrow = Path()
      ..moveTo(b.dx, b.dy)
      ..lineTo(
        b.dx - 9 / zoom * math.cos(angle - .45),
        b.dy - 9 / zoom * math.sin(angle - .45),
      )
      ..lineTo(
        b.dx - 9 / zoom * math.cos(angle + .45),
        b.dy - 9 / zoom * math.sin(angle + .45),
      )
      ..close();
    canvas.drawPath(arrow, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) =>
      old.route != route || old.marker != marker || old.zoom != zoom;
}
