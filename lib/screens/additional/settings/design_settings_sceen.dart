import 'package:flutter/material.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';

class DesignSettingsSceen extends StatefulWidget{
  const DesignSettingsSceen({super.key});

  @override
  State<StatefulWidget> createState() => _DesignSettingsSceenState();
}

class _DesignSettingsSceenState extends State<DesignSettingsSceen> with WidgetsBindingObserver {
  MainAxisAlignment currentValue = SessionInfo.instance.appSettings.bottomNavContentAligmentValue;
  Alignment currentValue2 = SessionInfo.instance.appSettings.bottomNavAligmentValue;
  MainAxisSize currentValue3 = SessionInfo.instance.appSettings.bottomNavStretchValue;

  final textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Text(
            'Размер панели задач:',
            style: textStyle,
          ),
          WheelPickerV2(
            initialValue: SessionInfo.instance.appSettings.bottomNavStretchNotifier.value,
            values: [MainAxisSize.min, MainAxisSize.max],
            onChanged: (val) {
              setState(() {
                currentValue3 = val;
              });
              SessionInfo.instance.appSettings.bottomNavStretchValue = val;
            },
            fontSize: 18,
            labelBuilder: (val) => switch(val){
              MainAxisSize.min => "Растянуть по контену",
              MainAxisSize.max => "Растянуть на экран",
            }
          ),
          if(currentValue3 == MainAxisSize.max)
            ...[
              Text(
                'Расположение элементов в панели задач:',
                style: textStyle,
              ),
              WheelPickerV2(
                initialValue: SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value,
                values: [MainAxisAlignment.start, MainAxisAlignment.center, MainAxisAlignment.end],
                onChanged: (val) {
                  currentValue = val;
                  SessionInfo.instance.appSettings.bottomNavContentAligmentValue = val;
                },
                fontSize: 18,
                labelBuilder: (val) => switch(val){
                  MainAxisAlignment.center => "По центру",
                  MainAxisAlignment.start => "С лева",
                  MainAxisAlignment.end => "С права",
                  _ => val.toString()
                }
              ),
            ],
            
          if(currentValue3 == MainAxisSize.min)
            ...[
              Text(
                'Расположение панели задач:',
                style: textStyle,
              ),
              WheelPickerV2(
                initialValue: SessionInfo.instance.appSettings.bottomNavAligmentNotifier.value,
                values: [Alignment.bottomLeft, Alignment.bottomCenter, Alignment.bottomRight],
                onChanged: (val) {
                  currentValue2 = val;
                  SessionInfo.instance.appSettings.bottomNavAligmentValue = val;
                },
                fontSize: 18,
                labelBuilder: (val) => switch(val){
                  Alignment.bottomCenter => "По центру",
                  Alignment.bottomLeft => "С лева",
                  Alignment.bottomRight => "С права",
                  _ => val.toString()
                }
              ),
            ],
        ],
      )
    );
  }
}