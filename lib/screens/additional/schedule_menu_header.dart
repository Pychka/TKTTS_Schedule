import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/screens/additional/search_component_v2.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/receipt_type.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class ScheduleMenuHeader extends StatefulWidget{
  const ScheduleMenuHeader({
    super.key
  });

  @override
  State<StatefulWidget> createState() => _ScheduleMenuHeaderState();
}

class _ScheduleMenuHeaderState extends State<ScheduleMenuHeader> with WidgetsBindingObserver {
  bool _isSearchExpanded = false;
  BorderRadius? radius;

  @override void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      radius = _getRadius();
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return GlassContainer(
      borderRadius: radius,
      child: Column(
        children: [
          SearchComponentV2(
            isExpanded: _isSearchExpanded,
            onExpandedChanged: (expanded) {
              setState(() {
                _isSearchExpanded = expanded;
              });
            },
            objects: SessionInfo.instance.scheduleService.objects,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isSearchExpanded ? SizedBox.shrink() : ListenableBuilder(
              listenable: Listenable.merge([
                SessionInfo.instance.scheduleService.selectedDateNotifier,
                SessionInfo.instance.scheduleService.showTypeNotifier,
                SessionInfo.instance.scheduleService.currentModelNotifier,
              ]),
              builder: (context, child) {
                final model = SessionInfo.instance.scheduleService.currentModelNotifier.value;
                final showType = SessionInfo.instance.scheduleService.showTypeNotifier.value;
                final date = SessionInfo.instance.scheduleService.selectedDateNotifier.value;
                if(model == null) {
                  return const SizedBox.shrink();
                }
                final dates = model.object.groupedRawLessons.keys.toList();
                return Column(
                  children: [
                    if(showType == ShowType.singleDay && dates.isNotEmpty) ...[
                      Divider(
                        color: Color(0xFFFFFFFF),
                        thickness: 0.8,
                        height: 1.6,
                      ),
                      Padding(
                        padding: EdgeInsetsGeometry.only(bottom: 1),
                        child: WheelPickerV2<DateTime>(
                          borderRadius: radius?.bottomLeft.x ?? 13 - 1,
                          textScale: 0.8,
                          initialValue: date ?? model.object.groupedRawLessons.keys.first,
                          values: model.object.groupedRawLessons.keys.toList(),
                          fontSize: 20,
                          baseTextColor: Colors.white,
                          onChanged: (value) {
                            SessionInfo.instance.scheduleService.selectedDate = value;
                          },
                          labelBuilder: (value) => DateFormat('dd E').format(value)
                        ),
                      ),
                    ],
                    if(model.receiptType == ReceiptType.db) ...[
                      Divider(
                        color: Color(0xFFFFFFFF),
                        thickness: 0.8,
                        height: 1.6,
                      ),
                      Padding(
                        padding: EdgeInsetsGeometry.symmetric(vertical: 4),
                        child: Text(
                          'Расписание актуально с ${DateFormat('dd.MM.yyyy HH:mm').format(model.object.scheduleObject.updatedAt)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFFFFF)
                          ),
                        ),
                      )
                    ]
                  ],
                );
              }
            ),
          ),
        ],
      )
    );
  }

  
  BorderRadius? _getRadius(){
    final res = getScreenRadii();
    if (res == null) return null;
    final menuBaseRadius = 15.0 - 8.0;
    final topLeft = ((res['topLeft'] as double?) ?? 15.0) - 8.0;
    final topRight = ((res['topRight'] as double?) ?? 15.0) - 8.0;
    final bottomLeft = ((res['bottomLeft'] as double?) ?? 15.0) - 8.0;
    final bottomRight = ((res['bottomRight'] as double?) ?? 15.0) - 8.0;
    return BorderRadius.only(
      topLeft: Radius.circular(topLeft >= 0.0 ? topLeft : menuBaseRadius),
      topRight: Radius.circular(topRight >= 0.0 ? topRight : menuBaseRadius),
      bottomLeft: Radius.circular(bottomLeft >= 0.0 ? bottomLeft : menuBaseRadius),
      bottomRight: Radius.circular(bottomRight >= 0.0 ? bottomRight : menuBaseRadius),
    );
  }
}