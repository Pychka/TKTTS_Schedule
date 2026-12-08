import 'package:flutter/material.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';

class UpdatesScreen extends StatefulWidget{
  const UpdatesScreen({super.key});

  @override
  State<StatefulWidget> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> with WidgetsBindingObserver {
  int currentValue = SessionInfo.instance.userInfo.syncIntervalMinutes;
  final padding = EdgeInsets.symmetric(horizontal: 10);

  final textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: padding,
          child: Text(
            'Автообновление:',
            style: textStyle,
          ),
        ),
        Expanded(
          child: WheelPickerV2(
            borderRadius: 15 - 5,
            initialValue: SessionInfo.instance.userInfo.syncIntervalMinutes,
            fontSize: 18,
            values: List.generate(22, (i) => 15 + i * 5),
            onChanged: (val) async {
              currentValue = val;
              await SessionInfo.instance.userInfo.syncIntervalMinutesValue(val);
              await StorageService.instance.saveUserInfo(SessionInfo.instance.userInfo);
            },
            labelBuilder: (val) {
              int hours = val ~/ 60;
              int minutes = val % 60;
              return '${hours > 0 ? '$hours ч. ' : ''}${minutes > 0 ? '$minutes мин.' : ''}'; 
            } 
          ),
        ),
      ],
    );
  }
}