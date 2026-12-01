import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';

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
            Icons.file_copy_rounded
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
