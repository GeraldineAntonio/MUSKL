import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class MusklNavItem {
  const MusklNavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Barra inferior con una selección visible y animada.
class MusklBottomNav extends StatelessWidget {
  const MusklBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<MusklNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    // Depend on Theme so this bar rebuilds immediately when the app theme
    // changes, even if the user leaves the appearance screen at once.
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDeep,
        border: Border(top: BorderSide(color: AppColors.surfaceHigh)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 70),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == currentIndex,
                    label: items[i].label,
                    onTap: () => onTap(i),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          heightFactor: 1,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: i == currentIndex
                                  ? AppColors.red.withValues(alpha: 0.13)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  items[i].icon,
                                  size: 21,
                                  color: i == currentIndex
                                      ? theme.colorScheme.primary
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  items[i].label,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: i == currentIndex
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: i == currentIndex
                                        ? theme.colorScheme.primary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
