import '../widgets/authenticated_content.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FullScreenMapScreen extends StatefulWidget {
  const FullScreenMapScreen({super.key});

  @override
  State<FullScreenMapScreen> createState() => _FullScreenMapScreenState();
}

class _FullScreenMapScreenState extends State<FullScreenMapScreen> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();

    // Hide the system status/navigation bars while viewing the map.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _transformationController.dispose();

    // Restore normal system UI.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  // ============================================================
  // BACK
  // ============================================================

  void _goBack() {
    Navigator.pop(context);
  }

  // ============================================================
  // RESET MAP TO FIT SCREEN
  // ============================================================

  void _resetMap() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEAF2ED),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // ======================================================
              // SCREEN SIZE
              // ======================================================

              final double screenWidth = constraints.maxWidth;

              /*
               * Your DNSC map is a wide landscape image.
               *
               * By setting the image width to the available
               * screen width and allowing the height to be
               * calculated automatically, the entire map
               * remains visible without distortion or cropping.
               */

              return Stack(
                children: [
                  // ==================================================
                  // INTERACTIVE DNSC MAP
                  // ==================================================

                  Positioned.fill(
                    child: InteractiveViewer(
                      transformationController: _transformationController,

                      // Original fitted size.
                      minScale: 1.0,

                      // Maximum zoom.
                      maxScale: 6.0,

                      // Enable dragging/swiping.
                      panEnabled: true,

                      // Enable pinch zoom.
                      scaleEnabled: true,

                      // Allows the user to move the map
                      // after zooming.
                      boundaryMargin: const EdgeInsets.all(100),

                      // Keep the viewport clipped cleanly.
                      clipBehavior: Clip.hardEdge,

                      child: Center(
                        child: Image.asset(
                          'assets/images/DNSC_MAP.jpg',

                          /*
                           * IMPORTANT:
                           *
                           * Width = available phone width.
                           *
                           * Height is automatically calculated
                           * from the original image ratio.
                           *
                           * This means:
                           * - Entire map is visible
                           * - No cropping
                           * - No stretching
                           * - No distortion
                           */
                          width: screenWidth,

                          fit: BoxFit.contain,

                          // High quality image filtering.
                          filterQuality: FilterQuality.high,

                          isAntiAlias: true,

                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: screenWidth,
                              height: 250,
                              alignment: Alignment.center,
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.broken_image_outlined,
                                    size: 52,
                                    color: Color(0xFF557065),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Campus map could not be loaded.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF1F3028),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Check DNSC_MAP.jpg in assets/images.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF557065),
                                      fontSize: 12,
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

                  // ==================================================
                  // BACK BUTTON
                  // ==================================================
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _goBack,
                        borderRadius: BorderRadius.circular(17),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF064D3B),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ==================================================
                  // TITLE
                  // ==================================================
                  Positioned(
                    top: 12,
                    left: 76,
                    right: 76,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.map_rounded,
                              color: Color(0xFF064D3B),
                              size: 18,
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Campus Map',
                                style: TextStyle(
                                  color: Color(0xFF064D3B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ==================================================
                  // RESET / FIT MAP BUTTON
                  // ==================================================
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _resetMap,
                        borderRadius: BorderRadius.circular(17),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.fit_screen_rounded,
                            color: Color(0xFF064D3B),
                            size: 23,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ==================================================
                  // BOTTOM INSTRUCTION
                  // ==================================================
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 14,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.pan_tool_alt_rounded,
                              color: Color(0xFF064D3B),
                              size: 15,
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Swipe to explore • Pinch to zoom',
                                style: TextStyle(
                                  color: Color(0xFF36574A),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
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
          ),
        ),
      ),
    );
  }
}
