import '../widgets/authenticated_content.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../services/catalog_state.dart';
import 'campus_screen.dart';
import 'faq_screen.dart';
import 'home_screen.dart';
import 'school_info_screen.dart';
import 'account_screen.dart';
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

  void _openNavigator() {
    setState(() {
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        toolbarHeight: 48,
        title: const Text('CampusGuide', style: TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: 'Personal notes',
            icon: const Icon(Icons.edit_note),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PersonalNotesScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Student account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AccountScreen()),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (CatalogState.unavailable.value)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.primary,
              padding: const EdgeInsets.all(8),
              child: const Text(
                'Campus data is unavailable. Showing an offline copy; please try again later.',
                style: TextStyle(color: Colors.white),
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
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        height:
            82 +
            48 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 2),
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: _NavigationItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: 'Home',
                    selected: _currentIndex == 0,
                    onTap: () => _navigateTo(0),
                  ),
                ),
                Expanded(
                  child: _NavigationItem(
                    icon: Icons.map_outlined,
                    selectedIcon: Icons.map_rounded,
                    label: 'Campus',
                    selected: _currentIndex == 1,
                    onTap: () => _navigateTo(1),
                  ),
                ),
                const SizedBox(width: 76),
                Expanded(
                  child: _NavigationItem(
                    icon: Icons.chat_bubble_outline_rounded,
                    selectedIcon: Icons.chat_bubble_rounded,
                    label: 'Ask',
                    selected: _currentIndex == 2,
                    onTap: () => _navigateTo(2),
                  ),
                ),
                Expanded(
                  child: _NavigationItem(
                    icon: Icons.info_outline_rounded,
                    selectedIcon: Icons.info_rounded,
                    label: 'Info',
                    selected: _currentIndex == 3,
                    onTap: () => _navigateTo(3),
                  ),
                ),
              ],
            ),
            Positioned(
              top: -25,
              child: _NavigatorButton(
                onTap: _openNavigator,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NAVIGATION ITEM
// ============================================================

class _NavigationItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final activeColor = colorScheme.primary;
    final inactiveColor = Colors.grey.shade500;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 48,
              height: 30,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                selected ? selectedIcon : icon,
                size: 21,
                color: selected ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CENTER NAVIGATOR BUTTON
// ============================================================

class _NavigatorButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color color;

  const _NavigatorButton({required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.75), color],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 18,
              spreadRadius: 2,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          child: const Icon(
            Icons.my_location_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }
}
