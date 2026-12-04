import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'campus_ui.dart';

class CampusMapPanel extends StatefulWidget {
  final VoidCallback onExpand;
  const CampusMapPanel({super.key, required this.onExpand});
  @override
  State<CampusMapPanel> createState() => _CampusMapPanelState();
}

class _CampusMapPanelState extends State<CampusMapPanel> {
  final _controller = TransformationController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CampusSurface(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Campus Map',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Reset campus map',
                onPressed: () => _controller.value = Matrix4.identity(),
                icon: const Icon(Icons.fit_screen_rounded),
              ),
              IconButton(
                tooltip: 'Expand campus map',
                onPressed: widget.onExpand,
                icon: const Icon(Icons.fullscreen_rounded),
              ),
            ],
          ),
        ),
        const Divider(),
        AspectRatio(
          aspectRatio: 1024 / 589,
          child: ClipRect(
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: 1,
              maxScale: 5,
              clipBehavior: Clip.hardEdge,
              child: Image.asset(
                'assets/images/DNSC_MAP.jpg',
                fit: BoxFit.contain,
                semanticLabel: 'Original DNSC campus map',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(
                Icons.pinch_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pinch to zoom. Expand for a closer look.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
