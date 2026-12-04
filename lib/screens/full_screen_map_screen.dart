import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/authenticated_content.dart';
import '../theme/app_colors.dart';
import '../services/campus_navigation.dart';
import '../widgets/navigation_map.dart';

class FullScreenMapScreen extends StatefulWidget {
  final CampusRoute? route;
  final String? selectedId;
  const FullScreenMapScreen({super.key, this.route, this.selectedId});
  @override
  State<FullScreenMapScreen> createState() => _FullScreenMapScreenState();
}

class _FullScreenMapScreenState extends State<FullScreenMapScreen> {
  final _transformationController = TransformationController();
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _transformationController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _zoom(double amount) {
    final current = _transformationController.value.getMaxScaleOnAxis();
    final next = (current * amount).clamp(1.0, 6.0);
    _transformationController.value = _transformationController.value.clone()
      ..scaleByDouble(next / current, next / current, 1, 1);
  }

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => widget.route != null || widget.selectedId != null
        ? Scaffold(
            appBar: AppBar(title: const Text('Campus Map')),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    NavigationMap(
                      route: widget.route,
                      selectedId: widget.selectedId,
                    ),
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(guidanceLabel),
                    ),
                  ],
                ),
              ),
            ),
          )
        : PopScope(
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.mapBackground,
              body: SafeArea(
                child: Column(
                  children: [
                    Material(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            Expanded(
                              child: Text(
                                'Campus Map',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Reset map',
                              onPressed: () => _transformationController.value =
                                  Matrix4.identity(),
                              icon: const Icon(Icons.fit_screen_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: InteractiveViewer(
                              transformationController:
                                  _transformationController,
                              minScale: 1,
                              maxScale: 6,
                              boundaryMargin: const EdgeInsets.all(80),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/DNSC_MAP.jpg',
                                  fit: BoxFit.contain,
                                  semanticLabel: 'Original DNSC campus map',
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: Material(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Zoom in',
                                    onPressed: () => _zoom(1.3),
                                    icon: const Icon(Icons.add_rounded),
                                  ),
                                  IconButton(
                                    tooltip: 'Zoom out',
                                    onPressed: () => _zoom(1 / 1.3),
                                    icon: const Icon(Icons.remove_rounded),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 86,
                            bottom: 20,
                            child: Text(
                              'Swipe to explore - Pinch to zoom',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
}
