// ─────────────────────────────────────────────────────────────────────────────
// home_screen.dart
// Konum: lib/home_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart' show AppColors;
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // ── 5 sekme tanımı ────────────────────────────────────────────────────────
  final List<_Tab> _tabs = const [
    _Tab(
      screen: _HomePlaceholder(),
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _Tab(
      screen: _WorkoutsPlaceholder(),
      icon: Icons.fitness_center_outlined,
      activeIcon: Icons.fitness_center_rounded,
      label: 'Workouts',
    ),
    _Tab(
      screen: _RoutinePlaceholder(),
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Routine',
    ),
    _Tab(
      screen: _CaloriesPlaceholder(),
      icon: Icons.local_fire_department_outlined,
      activeIcon: Icons.local_fire_department_rounded,
      label: 'Calories',
    ),
    _Tab(
      screen: ProfileScreen(),
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final tab = _tabs[i];
              final isActive = _currentIndex == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentIndex = i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isActive ? tab.activeIcon : tab.icon,
                          key: ValueKey(isActive),
                          size: 22,
                          color: isActive ? AppColors.accent : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isActive ? AppColors.accent : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: isActive ? 16 : 0,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Tab modeli ───────────────────────────────────────────────────────────────
class _Tab {
  final Widget screen;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _Tab({
    required this.screen,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// PLACEHOLDER EKRANLAR
// Ekip arkadaşın ilgili sayfayı hazırladığında bu class'ı
// kendi dosyasından import edip _tabs listesindeki ilgili screen: satırını
// değiştirir. Başka hiçbir yere dokunmaz.
// ─────────────────────────────────────────────────────────────────────────────

class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderView(emoji: '🏠', label: 'Home');
}

class _WorkoutsPlaceholder extends StatelessWidget {
  const _WorkoutsPlaceholder();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderView(emoji: '💪', label: 'Workouts');
}

class _RoutinePlaceholder extends StatelessWidget {
  const _RoutinePlaceholder();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderView(emoji: '📅', label: 'Routine');
}

class _CaloriesPlaceholder extends StatelessWidget {
  const _CaloriesPlaceholder();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderView(emoji: '🔥', label: 'Calories');
}

class _PlaceholderView extends StatelessWidget {
  final String emoji;
  final String label;
  const _PlaceholderView({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.card,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Yakında burada olacak ✦',
              style: GoogleFonts.nunito(fontSize: 14, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
