import 'package:flutter/material.dart';
import 'package:tktts_schedule/screens/additional/schedule_share_screen.dart';
import 'package:tktts_schedule/session_info.dart';

IconButton shareButton(
  BuildContext context,
  {
    DateTime? from,
    bool singleDay = false,
    Color? backgroundColor,
    Color? fontColor = const Color(0xFFFFFFFF),
    Color? highlightColor = const Color(0xFF2CABFF),
    ButtonStyle? style
  }){
  style ??= IconButton.styleFrom(
    backgroundColor: backgroundColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    highlightColor: highlightColor,
    fixedSize: Size.square(45),
    padding: const EdgeInsets.all(6),
  );

  return IconButton(
    style: style,
    tooltip: 'Поделится расписанием',
    onPressed: () {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          final currentModel = SessionInfo.instance.scheduleService.currentModel?.object;
          if(currentModel == null) return SizedBox.shrink();

          return Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: EdgeInsetsGeometry.symmetric(vertical: 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: Text(
                              'Поделиться',
                              style:  TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 25,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close, size: 20),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFE5F1FD),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(6),
                              minimumSize: const Size(40, 40),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Colors.grey,
                      thickness: 0.3,
                    ),
                    Padding(padding: EdgeInsetsGeometry.fromLTRB(10, 0, 10, 4),
                      child: ScheduleSchareScreen(
                        baseModel: currentModel,
                        from: from,
                        singleDay: singleDay,
                      ),
                    ),
                  ],
                ),
              )
            ),
          );
        },
      );
    },
    icon: Icon(
      Icons.ios_share_outlined,
      color: fontColor,
      size: 28
    )
  );
}