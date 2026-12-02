import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tktts_schedule/date_time_to_int.dart';
import 'package:tktts_schedule/screens/additional/model_card.dart';
import 'package:tktts_schedule/share_img.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';
import 'package:tktts_schedule/ui_models/group_model.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class ScheduleSchareScreen extends StatefulWidget {
  final BaseModel baseModel;
  final DateTime? from;
  final bool singleDay;
  const ScheduleSchareScreen({
    super.key,
    required this.baseModel,
    this.from,
    this.singleDay = false
  });

  @override
  State<ScheduleSchareScreen> createState() => _ScheduleSchareScreenState();
}

class _ScheduleSchareScreenState extends State<ScheduleSchareScreen> {
  final buttonStyle = ElevatedButton.styleFrom(
    foregroundColor: Colors.white,
    backgroundColor: Color.fromARGB(255, 132, 195, 255),
    padding: EdgeInsets.symmetric(vertical: 7, horizontal: 10),
    elevation: 3, 
    shadowColor: Colors.black.withValues(alpha: 0.5),
    minimumSize: const Size(76, 48),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
  ); 

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.start,
        runAlignment: WrapAlignment.start,
        spacing: 10,
        children: [
          _getButton(
            'Файл',
            Icons.file_copy_rounded,
            onPressed: () async {
              final fileName = '${widget.baseModel.scheduleObject.name.replaceAll(RegExp(r'[\\/:*?"<>.|]'), '_')}_${DateFormat('dd-MM-yyyy_HH-mm-ss').format(DateTime.now())}.tktts';
              if (Platform.isWindows) {
                final bytes = await widget.baseModel.exportEncryptedBytes(
                  from: widget.from,
                  singleDay: widget.singleDay,
                );

                final Uri? savedUri = await FilePicker.saveFile(
                  dialogTitle: 'Сохранить расписание',
                  fileName: fileName,
                  bytes: bytes,
                );

                if (savedUri != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Сохранено')),
                  );
                }
              } else {
                final file = await widget.baseModel.saveEncrypted(
                  fileName,
                  from: widget.from,
                  singleDay: widget.singleDay,
                );

                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path, mimeType: 'application/octet-stream')],
                  ),
                );
              }

              if (context.mounted) Navigator.of(context).pop();
            }
          ),
          _getButton(
            'Фото',
            Icons.image_rounded,
            onPressed: () async {
              final fromInt = widget.from?.toInt();
              final Map<DateTime, List<LessonsModel>> dates = widget.from == null
                  ? widget.baseModel.groupedRawLessons
                  : widget.singleDay
                      ? {widget.from!: widget.baseModel.groupedRawLessons[widget.from]!}
                      : Map.fromEntries(
                          widget.baseModel.groupedRawLessons.entries
                              .where((entry) => entry.key.toInt() >= fromInt!),
                        );
              final cardWidth = 300.0;
              final double contentWidth = dates.length == 1
                  ? cardWidth
                  : (cardWidth * (dates.length > 2 ? 4 : 3)) + (24.0 * (dates.length > 2 ? 3 : 2));

              final widgetToCapture = ModelCard(
                scaler: const TextScaler.linear(1),
                cardWidth: cardWidth,
                showType: ShowType.all,
                maxWidth: contentWidth,
                days: dates,
                model: widget.baseModel,
              );

              await shareScheduleAsImage(
                context,
                widgetToCapture,
                width: contentWidth + 32.0,
              );
              
              if (!context.mounted) return;

              Navigator.of(context).pop();
            },
          ),
          _getButton(
            'Текст',
            Icons.copy,
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                    text: widget.baseModel.copy(
                    from: widget.from,
                    singleDay: widget.singleDay
                  )
                )
              );

              if (!context.mounted) return;

              Navigator.of(context).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Расписание скопировано'),
                  duration: Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          ),

        ],
        
      ),
    );
  }

  ElevatedButton _getButton(String text, IconData icon, { void Function()? onPressed }){
    return ElevatedButton(
      style: buttonStyle,
      onPressed: onPressed,
      child: Column(
        spacing: 2.5,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 30,
          ),
          Text(text),
        ],
      )
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
