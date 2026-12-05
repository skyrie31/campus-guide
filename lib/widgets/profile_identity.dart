import 'package:flutter/material.dart';

import '../services/profile_service.dart';
import '../theme/app_colors.dart';

class ProfileIdentity extends StatelessWidget {
  final bool compact;
  final bool showName;
  const ProfileIdentity({
    super.key,
    this.compact = false,
    this.showName = true,
  });
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ProfileState>(
    valueListenable: ProfileService.state,
    builder: (context, state, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: compact ? 16 : 36,
          backgroundColor: AppColors.mint,
          foregroundColor: AppColors.primary,
          backgroundImage: state.avatar == null
              ? null
              : MemoryImage(state.avatar!),
          child: state.avatar == null
              ? Text(
                  state.initials,
                  style: TextStyle(fontSize: compact ? 11 : 24),
                )
              : null,
        ),
        if (showName) ...[
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              state.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ],
    ),
  );
}
