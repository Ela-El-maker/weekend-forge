import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';

class AppNavigationWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppNavigationWidget({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 600) {
      return _TerminalRail(
        currentIndex: currentIndex,
        onDestinationSelected: onDestinationSelected,
      );
    }
    return _TerminalBottomNav(
      currentIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
    );
  }
}

class _TerminalBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const _TerminalBottomNav({
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  static const List<_NavItem> _items = [
    _NavItem(label: 'HOME', cmd: 'SYS.HOME'),
    _NavItem(label: 'VAULT', cmd: 'VAULT_INV'),
    _NavItem(label: 'REVIEW', cmd: 'FRI.REVIEW'),
    _NavItem(label: 'SPRINT', cmd: 'MISSION'),
    _NavItem(label: 'LOG', cmd: 'POSTMORTEM'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding, top: 0),
      child: Row(
        children: List.generate(_items.length, (index) {
          final isActive = index == currentIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onDestinationSelected(index),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryContainer
                      : Colors.transparent,
                  border: Border(
                    right: index < _items.length - 1
                        ? const BorderSide(color: AppTheme.gridLine, width: 1)
                        : BorderSide.none,
                    top: isActive
                        ? const BorderSide(color: AppTheme.primary, width: 2)
                        : BorderSide.none,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isActive
                          ? '> ${_items[index].label}'
                          : _items[index].label,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isActive ? AppTheme.primary : AppTheme.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _items[index].cmd,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 7,
                        fontWeight: FontWeight.w400,
                        color: isActive
                            ? AppTheme.textSecondary
                            : AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TerminalRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const _TerminalRail({
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  static const List<_NavItem> _items = [
    _NavItem(label: 'HOME', cmd: 'SYS.HOME'),
    _NavItem(label: 'VAULT', cmd: 'VAULT_INV'),
    _NavItem(label: 'REVIEW', cmd: 'FRI.REVIEW'),
    _NavItem(label: 'SPRINT', cmd: 'MISSION'),
    _NavItem(label: 'LOG', cmd: 'POSTMORTEM'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(right: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: const Text(
              'WF\nSYS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 2.0,
                height: 1.4,
              ),
            ),
          ),
          Container(height: 1, color: AppTheme.border),
          const SizedBox(height: 8),
          ...List.generate(_items.length, (index) {
            final isActive = index == currentIndex;
            return GestureDetector(
              onTap: () => onDestinationSelected(index),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryContainer
                      : Colors.transparent,
                  border: Border(
                    left: isActive
                        ? const BorderSide(color: AppTheme.primary, width: 2)
                        : BorderSide.none,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _items[index].label,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isActive ? AppTheme.primary : AppTheme.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final String cmd;
  const _NavItem({required this.label, required this.cmd});
}

// Shell widget that wraps all main screens with navigation
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();

  /// Build the bottom nav bar for screens that use it directly
  static Widget buildNavBar(BuildContext context, int currentIndex) {
    return _TerminalBottomNav(
      currentIndex: currentIndex,
      onDestinationSelected: (index) {
        final routes = [
          AppRoutes.homeScreen,
          AppRoutes.vaultScreen,
          AppRoutes.fridayReviewScreen,
          AppRoutes.sprintDashboardScreen,
          AppRoutes.reflectionScreen,
        ];
        if (index < routes.length) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            routes[index],
            (r) => false,
          );
        }
      },
    );
  }
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  final List<String> _routes = [
    AppRoutes.homeScreen,
    AppRoutes.vaultScreen,
    AppRoutes.fridayReviewScreen,
    AppRoutes.sprintDashboardScreen,
    AppRoutes.reflectionScreen,
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    Navigator.pushNamedAndRemoveUntil(
      context,
      _routes[index],
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      bottomNavigationBar: AppNavigationWidget(
        currentIndex: _currentIndex,
        onDestinationSelected: _onNavTap,
      ),
      body: Navigator(
        initialRoute: _routes[_currentIndex],
        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
