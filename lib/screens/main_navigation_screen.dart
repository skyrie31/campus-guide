import '../widgets/authenticated_content.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/campus_ui.dart';
import '../theme/app_colors.dart';

import '../services/backend_service.dart';
import '../services/catalog_state.dart';
import 'campus_screen.dart';
import 'faq_screen.dart';
import 'home_screen.dart';
import 'school_info_screen.dart';
import 'account_screen.dart';
import '../services/profile_service.dart';
import '../widgets/profile_identity.dart';
import 'personal_notes_screen.dart';

// ============================================================
// MAIN NAVIGATION SCREEN
// ============================================================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  StreamSubscription<dynamic>? _authSubscription;

  @override
  void initState() {
    super.initState();
    ProfileService.bind();
    unawaited(Future.microtask(ProfileService.refresh));
    CatalogState.unavailable.addListener(_catalogChanged);
    if (BackendService.ready) {
      _authSubscription = BackendService.client.auth.onAuthStateChange.listen(
        (_) {
          if (mounted) setState(() {});
        },
        onError: (Object _) {
          // Individual account screens show retry states; public navigation stays usable.
          if (mounted) setState(() {});
        },
      );
    }
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    CatalogState.unavailable.removeListener(_catalogChanged);
    _authSubscription?.cancel();
    super.dispose();
  }

  List<Widget> get _screens => [
    HomeScreen(onNavigate: _navigateTo),
    const CampusScreen(),
    const FaqScreen(),
    const SchoolInfoScreen(),
  ];

  void _navigateTo(int index) {
    if (index < 0 || index >= _screens.length) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final wide = c.maxWidth >= 900;
      final content = Column(
        children: [
          if (CatalogState.unavailable.value)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CampusNotice(
                'Campus data is unavailable. Showing an offline copy; please try again later.',
              ),
            ),
          Expanded(
            child: IndexedStack(
              key: ValueKey(BackendService.currentUser?.id),
              index: _currentIndex,
              children: _screens,
            ),
          ),
        ],
      );
      return Scaffold(
        appBar: AppBar(
          title: const CampusBrand(compact: true),
          actions: [
            IconButton(
              tooltip: 'Personal notes',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const PersonalNotesScreen(),
                ),
              ),
              icon: const Icon(Icons.edit_note_outlined),
            ),
            IconButton(
              tooltip: 'Student account',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const AccountScreen(),
                  ),
                );
                if (mounted) setState(() {});
              },
              icon: ProfileIdentity(compact: true, showName: wide),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            if (wide) ...[
              NavigationRail(
                selectedIndex: _currentIndex,
                onDestinationSelected: _navigateTo,
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.map_outlined),
                    selectedIcon: Icon(Icons.map_rounded),
                    label: Text('Campus'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.chat_bubble_outline_rounded),
                    selectedIcon: Icon(Icons.chat_bubble_rounded),
                    label: Text('Ask'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.auto_stories_outlined),
                    selectedIcon: Icon(Icons.auto_stories),
                    label: Text('Info'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
            ],
            Expanded(key: const ValueKey('campus-content'), child: content),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: NavigationBar(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _navigateTo,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.map_outlined),
                      selectedIcon: Icon(Icons.map_rounded),
                      label: 'Campus',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.chat_bubble_outline_rounded),
                      selectedIcon: Icon(Icons.chat_bubble_rounded),
                      label: 'Ask',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories),
                      label: 'Info',
                    ),
                  ],
                ),
              ),
      );
    },
  );
}
