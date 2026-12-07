import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/get_size.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';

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
  BorderRadius _menuBorderRadius = const BorderRadius.all(Radius.circular(15));
  BorderRadius _buttonBorderRadius = const BorderRadius.all(Radius.circular(11));
  final ScrollController _scrollController = ScrollController();
  final TextScaler textScaler = TextScaler.linear(1.0);
  late List<NavItem> items;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initRadius();
    });
    items = widget.navItems;
  }
  
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AlignmentGeometry>(
      valueListenable: SessionInfo.instance.appSettings.bottomNavAligmentNotifier,
      builder: (context, screenAlignment, child) {
        return AnimatedAlign(
          heightFactor: 1.0,
          alignment: screenAlignment,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: child!,
        );
      },
      child: Container(
        margin: EdgeInsets.all(8.0),
        child: DragTarget(
          onWillAcceptWithDetails: (details) {
            final obj = details.data;
            if(obj is ScheduleObject){
              final type = getType(obj);
              final alreadyExists = items.any((element) => element.obj?.id == obj.id && element.obj?.type == type);
              
              return !alreadyExists;
            }
            return false;
          },
          onAcceptWithDetails: (details) async {
            final obj = details.data;
            if(obj is ScheduleObject){
              final item = NavItem(
                  baseIcon: obj is Group ? Icons.group_outlined : obj is Teacher ? Icons.person_outlined : Icons.door_back_door_outlined,
                  activeIcon: obj is Group ? Icons.grade_rounded : obj is Teacher ? Icons.person_rounded : Icons.door_back_door_rounded,
                  obj: RoadMap(
                    id: obj.id,
                    type: getType(obj),
                    showType: SessionInfo.instance.userInfo.showType,
                    name: obj.name
                  )
                );
              setState(() {
                items.add(item);
              });
              await SessionInfo.instance.appSettings.addNavItem(item);
            }
          },
          builder: (context, candidateData, rejectedData) {
            final canAccept = candidateData.isNotEmpty; 
            final isRejected = rejectedData.isNotEmpty;
            return GlassContainer(
              borderRadius: _menuBorderRadius,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = getSize(50, constraints.maxWidth, space: widget.spacing);
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: Listener(
                      onPointerSignal: (pointerSignal) {
                        if (pointerSignal is PointerScrollEvent && _scrollController.hasClients) {
                          final delta = pointerSignal.scrollDelta.dy != 0
                              ? pointerSignal.scrollDelta.dy
                              : pointerSignal.scrollDelta.dx;

                          final targetOffset = (_scrollController.offset + delta).clamp(
                            _scrollController.position.minScrollExtent,
                            _scrollController.position.maxScrollExtent,
                          );

                          _scrollController.jumpTo(targetOffset);
                        }
                      },
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: ListenableBuilder(
                          listenable: Listenable.merge([
                            SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier,
                            SessionInfo.instance.appSettings.bottomNavStretchNotifier,
                          ]),
                          builder: (context, child) {
                            final stretch = SessionInfo.instance.appSettings.bottomNavStretchNotifier.value;
                            return ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: stretch == MainAxisSize.max ? constraints.maxWidth : 0,
                              ),
                              child: Row(
                                mainAxisAlignment: SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: SessionInfo.instance.appSettings.bottomNavStretchNotifier.value,
                                spacing: widget.spacing,
                                children: List.generate(
                                  items.length,
                                  (index) {
                                    final item = items[index];
                                    final isSelected = _selectedIndex == index;

                                    return MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: () {
                                          if(_selectedIndex == index) return;

                                          setState(() {
                                            _selectedIndex = index;
                                          });
                                          widget.onTap(index);
                                        },
                                        onSecondaryTapDown: item.obj != null
                                            ? (details) => _showContextMenu(context, details.globalPosition, index)
                                            : null,
                                        onLongPressStart: item.obj != null
                                            ? (details) => _showContextMenu(context, details.globalPosition, index)
                                            : null,
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 250),
                                          curve: Curves.easeInOut,
                                          height: textScaler.scale(48),
                                          alignment: Alignment.center,
                                          width: itemWidth,
                                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              width: canAccept ? 2 : 0,
                                              color: canAccept
                                                  ? Colors.transparent 
                                                  : isRejected
                                                      ? Colors.redAccent
                                                      : Colors.transparent,
                                            ),
                                            color: isSelected
                                                ? const Color(0xB73FA2FF)
                                                : const Color(0xEEfafcff),
                                            borderRadius: _buttonBorderRadius,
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
                                          child: item.obj == null ? Icon(
                                            isSelected ? item.activeIcon : item.baseIcon,
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.blueGrey,
                                            size: textScaler.scale(isSelected ? 25 : 22),
                                            shadows: [
                                              if(isSelected)
                                                Shadow(
                                                  offset: Offset(0, 1.5),
                                                  blurRadius: 1.5,
                                                  color: const Color(0xDC126CC0),
                                                ),
                                            ],
                                          ) : Text(
                                              item.obj!.name ?? "",
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              textScaler: textScaler,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                height: 1.05,
                                                color: isSelected
                                                    ? Colors.white
                                                    : Colors.blueGrey,
                                                fontSize: isSelected ? 11 : 10,
                                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                                shadows: [
                                                  if (isSelected)
                                                    const Shadow(
                                                      offset: Offset(0, 1.5),
                                                      blurRadius: 1.5,
                                                      color: Color(0xDC126CC0),
                                                    ),
                                                ],
                                              ),
                                            ),
                                        ),
                                      )
                                    );
                                  },
                                ),
                              )
                            );
                          }
                        )
                      )
                    )
                  );
                }
              )
            );
          }
        )
      ),
    );
  }

  ModelType getType(ScheduleObject obj) => obj is Group ? ModelType.group : obj is Teacher ? ModelType.teacher : ModelType.auditory;

  Future<void> _showContextMenu(BuildContext context, Offset globalPosition, int index) async {
    final item = items[index];
    if (item.obj == null) return;

    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      menuPadding: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: Builder(
            builder: (popupContext) => GlassContainer(
              blurSigma: 4.5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Text(
                      item.obj!.name ?? 'Действия',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _buildGlassContextItem(
                    popupContext,
                    'delete',
                    'Открепить',
                    icon: Icons.delete_outline_rounded,
                    textColor: Colors.redAccent,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (result == 'delete' && mounted) {
      setState(() {
        items.removeAt(index);
        if (_selectedIndex == index) {
          _selectedIndex = 0;
          widget.onTap(0);
        } else if (_selectedIndex > index) {
          _selectedIndex--;
        }
      });
      await SessionInfo.instance.appSettings.removeNavItem(item);
    }
  }

  Widget _buildGlassContextItem(
    BuildContext popupContext,
    String value,
    String title, {
    IconData? icon,
    Color textColor = Colors.white,
    bool isLast = false,
  }) {
    final radius = BorderRadius.vertical(
      bottom: isLast ? const Radius.circular(15) : Radius.zero,
    );

    return InkWell(
        onTap: () => Navigator.pop(popupContext, value),
        borderRadius: radius,
        splashColor: const Color.fromARGB(183, 133, 167, 199),
        highlightColor: const Color(0xB73FA2FF),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (icon != null) IconTheme(
                data: const IconThemeData(opacity: 1.0),
                child: Icon(
                  Icons.delete_rounded,
                  color: textColor,
                  size: 20,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  void _initRadius() {
    final res = getScreenRadii();
    if (res == null) return;
    final menuBaseRadius = 15.0;
    final buttonBaseRadius = menuBaseRadius - 4.0;
    final bottomLeft = ((res['bottomLeft'] as double?) ?? 15.0) - 8.0;
    final bottomRight = ((res['bottomRight'] as double?) ?? 15.0) - 8.0;
    setState(() {
      _menuBorderRadius = BorderRadius.only(
        topLeft: Radius.circular(menuBaseRadius),
        topRight: Radius.circular(menuBaseRadius),
        bottomLeft: Radius.circular(bottomLeft >= 0.0 ? bottomLeft : menuBaseRadius),
        bottomRight: Radius.circular(bottomRight >= 0.0 ? bottomRight : menuBaseRadius),
      );
      _buttonBorderRadius = BorderRadius.only(
        topLeft: Radius.circular(buttonBaseRadius),
        topRight: Radius.circular(buttonBaseRadius),
        bottomLeft: Radius.circular(bottomLeft - 4.0 >= 0.0 ? bottomLeft - 4.0 : buttonBaseRadius),
        bottomRight: Radius.circular(bottomRight - 4.0 >= 0.0 ? bottomRight - 4.0 : buttonBaseRadius),
      );
    });
  }
}