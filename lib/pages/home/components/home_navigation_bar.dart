import 'dart:ui';

import 'package:agros/main.dart';
import 'package:agros/pages/home/controller.dart';
import 'package:material_ui/material_ui.dart';

class HomeNavigationBar extends StatelessWidget {
  final HomeController controller;

  const HomeNavigationBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedColor = colorScheme.primary;
    final unselectedColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.7);

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
            ),
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  height: 68,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  indicatorColor: selectedColor.withValues(alpha: 0.15),
                  iconTheme: WidgetStateProperty.resolveWith(
                    (states) => IconThemeData(
                      color: states.contains(WidgetState.selected)
                          ? selectedColor
                          : unselectedColor,
                    ),
                  ),
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (states) => TextStyle(
                      fontSize: 12,
                      fontWeight: states.contains(WidgetState.selected)
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: states.contains(WidgetState.selected)
                          ? selectedColor
                          : unselectedColor,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: controller.page.index,
                  onDestinationSelected: controller.selectPage,
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.dynamic_feed_outlined),
                      selectedIcon: const Icon(Icons.dynamic_feed),
                      label: 'Feed'.tr,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.chat_bubble_outline),
                      selectedIcon: const Icon(Icons.chat_bubble),
                      label: 'Messages'.tr,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.storefront_outlined),
                      selectedIcon: const Icon(Icons.storefront),
                      label: 'Marketplace'.tr,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.person_outline),
                      selectedIcon: const Icon(Icons.person),
                      label: 'Profile'.tr,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
