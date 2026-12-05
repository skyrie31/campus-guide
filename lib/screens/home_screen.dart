import 'package:flutter/material.dart';

import '../widgets/authenticated_content.dart';
import '../widgets/profile_identity.dart';
import '../widgets/campus_ui.dart';
import '../widgets/campus_map_panel.dart';
import '../theme/app_colors.dart';
import 'procedures_screen.dart';
import 'favorites_screen.dart';
import 'personal_notes_screen.dart';
import 'search_screen.dart';
import 'full_screen_map_screen.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});
  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => CampusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileIdentity(),
          const SizedBox(height: 20),
          const PageIntro(
            eyebrow: 'Your student companion',
            title: 'A little guidance. A confident start.',
            description: 'What can we help you find today?',
          ),
          const SizedBox(height: 24),
          CampusSearchField(
            label: 'Search campus information',
            hint: 'Search campus, offices, procedures...',
            onTap: () => _open(context, const SearchScreen()),
          ),
          const SectionHeading('Start exploring'),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 680;
              final map = CampusMapPanel(
                onExpand: () => _open(context, const FullScreenMapScreen()),
              );
              final shortcuts = ResourceList(
                children: [
                  ResourceTile(
                    title: 'Procedures',
                    subtitle: 'Requirements, steps and the right office.',
                    icon: Icons.assignment_outlined,
                    onTap: () => _open(context, const ProceduresScreen()),
                  ),
                  ResourceTile(
                    title: 'Ask Campus',
                    subtitle: 'Clear answers to common student questions.',
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => onNavigate(2),
                  ),
                  ResourceTile(
                    title: 'School information',
                    subtitle: 'Get to know DNSC and its institutes.',
                    icon: Icons.auto_stories_outlined,
                    onTap: () => onNavigate(3),
                  ),
                ],
              );
              return wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: map),
                        const SizedBox(width: 24),
                        Expanded(flex: 4, child: shortcuts),
                      ],
                    )
                  : Column(
                      children: [map, const SizedBox(height: 16), shortcuts],
                    );
            },
          ),
          const SectionHeading('Your own corner of campus'),
          ResourceList(
            children: [
              ResourceTile(
                title: 'Favorites',
                subtitle: 'Your saved places and student procedures.',
                icon: Icons.star_outline_rounded,
                onTap: () => _open(context, const FavoritesScreen()),
              ),
              ResourceTile(
                title: 'Personal notes',
                subtitle: 'Keep a private reminder beside a saved item.',
                icon: Icons.edit_note_outlined,
                onTap: () => _open(context, const PersonalNotesScreen()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.school_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'One campus. A place for you. Explore at your pace and keep the information you need close by.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
