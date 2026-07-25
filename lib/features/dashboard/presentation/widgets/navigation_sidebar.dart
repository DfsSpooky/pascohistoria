import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../main.dart';

class NavigationSidebar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const NavigationSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<NavigationSidebar> createState() => _NavigationSidebarState();
}

class _NavigationSidebarState extends State<NavigationSidebar> {
  final List<SidebarItemData> _items = [
    SidebarItemData(
      label: 'Inicio',
      icon: Icons.home_rounded,
    ),
    SidebarItemData(
      label: 'Danzas',
      icon: Icons.theater_comedy_rounded,
    ),
    SidebarItemData(
      label: 'Cuentos',
      icon: Icons.auto_stories_rounded,
    ),
    SidebarItemData(
      label: 'Costumbres',
      icon: Icons.festival_rounded,
    ),
    SidebarItemData(
      label: 'Galería',
      icon: Icons.photo_library_rounded,
    ),
    SidebarItemData(
      label: 'Mapas',
      icon: Icons.map_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          right: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.tealPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.tealPrimary.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.movie_creation_rounded,
                      color: AppColors.tealPrimary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PASCO',
                          style: TextStyle(
                            color: isDark ? AppColors.white : AppColors.lightTextPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'HISTORIA Y CULTURA',
                          style: TextStyle(
                            color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            Divider(
              color: Theme.of(context).dividerColor,
              height: 1,
              indent: 20,
              endIndent: 20,
            ),
            const SizedBox(height: 24),

            // Navigation List
            Expanded(
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final isSelected = widget.selectedIndex == index;
                  final item = _items[index];
                  return SidebarItem(
                    label: item.label,
                    icon: item.icon,
                    isSelected: isSelected,
                    onTap: () => widget.onItemSelected(index),
                  );
                },
              ),
            ),

            // Footer branding
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: themeNotifier,
                    builder: (context, currentMode, child) {
                      final isDark = currentMode == ThemeMode.dark;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? AppColors.white.withValues(alpha: 0.05)
                              : AppColors.black.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? AppColors.white.withValues(alpha: 0.1)
                                : AppColors.black.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                  color: isDark ? AppColors.goldBright : AppColors.tealPrimary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isDark ? 'Modo Oscuro' : 'Modo Claro',
                                  style: TextStyle(
                                    color: isDark ? AppColors.white : AppColors.lightTextPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Transform.scale(
                              scale: 0.75,
                              child: Switch(
                                value: isDark,
                                activeThumbColor: AppColors.goldBright,
                                activeTrackColor: AppColors.tealPrimary.withValues(alpha: 0.4),
                                inactiveThumbColor: AppColors.tealPrimary,
                                inactiveTrackColor: AppColors.tealPrimary.withValues(alpha: 0.15),
                                onChanged: (val) {
                                  themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Text(
                    'Versión 1.0.0',
                    style: TextStyle(
                      color: isDark 
                          ? AppColors.white.withValues(alpha: 0.4)
                          : AppColors.lightTextMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SidebarItemData {
  final String label;
  final IconData icon;

  SidebarItemData({
    required this.label,
    required this.icon,
  });
}

class SidebarItem extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic styles based on selection and hover state
    final Color contentColor = widget.isSelected
        ? AppColors.tealPrimary
        : (_isHovering 
            ? (isDark ? AppColors.white : AppColors.lightTextPrimary) 
            : (isDark ? AppColors.white.withValues(alpha: 0.6) : AppColors.lightTextSecondary));

    final Color bgColor = widget.isSelected
        ? AppColors.tealPrimary.withValues(alpha: 0.08)
        : (_isHovering 
            ? (isDark ? AppColors.white.withValues(alpha: 0.04) : AppColors.black.withValues(alpha: 0.03)) 
            : Colors.transparent);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Selection indicator (Glowing bar on the left)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                left: widget.isSelected ? 0 : -4,
                top: 10,
                bottom: 10,
                width: 4,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.tealPrimary,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.tealPrimary.withValues(alpha: 0.6),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                ),
              ),
              
              // Item Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      widget.icon,
                      color: contentColor,
                      size: 22,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: contentColor,
                        fontSize: 15,
                        fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
