import 'package:flutter/material.dart';
import 'package:tktts_schedule/get_size.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/session_info.dart';

class MenuComponent extends StatefulWidget{
  final List<NavItem> navItems;
  final ValueChanged<int> onTap;
  final double spacing;
  const MenuComponent({
    required this.navItems,
    required this.onTap,
    this.spacing = 5,
    super.key
  });

  @override
  State<StatefulWidget> createState() => _MenuComponentState();
}

class _MenuComponentState extends State<MenuComponent> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AlignmentGeometry>(
      valueListenable: SessionInfo.instance.appSettings.bottomNavAligmentNotifier,
      builder: (context, screenAlignment, child) {
        return AnimatedAlign(
          alignment: screenAlignment,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: child!,
        );
      },
      child: Container(
        margin: const EdgeInsets.all(8.0),
        child: GlassContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = getSize(50, constraints.maxWidth, space: widget.spacing);
                return ListenableBuilder(
                  listenable: Listenable.merge([
                    SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier,
                    SessionInfo.instance.appSettings.bottomNavStretchNotifier,
                  ]),
                  builder: (context, child) {
                    return AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: Row(
                        mainAxisAlignment: SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: SessionInfo.instance.appSettings.bottomNavStretchNotifier.value,
                        spacing: widget.spacing,
                        children: List.generate(
                          widget.navItems.length,
                          (index) {
                            final item = widget.navItems[index];
                            final isSelected = _selectedIndex == index;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedIndex = index;
                                });
                                widget.onTap(index);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                width: itemWidth,
                                padding: const EdgeInsets.symmetric(vertical: 12.0),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xB73FA2FF)
                                      : const Color(0xEEfafcff),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: isSelected
                                      ? [
                                          const BoxShadow(
                                            color: Color(0x20000000),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          )
                                        ]
                                      : [],
                                ),
                                child: Icon(
                                  isSelected ? item.activeIcon : item.baseIcon,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : Colors.blueGrey,
                                  size: isSelected ? 25 : 22,
                                  shadows: [
                                    if(isSelected)
                                      Shadow(
                                        offset: Offset(0, 1.5),
                                        blurRadius: 1.5,
                                        color: const Color(0xDC126CC0),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    );
                  }
                );
              }
            )
          ),
        ),
      ),
    );
  }
}