import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tktts_schedule/screens/additional/lesson_card.dart';
import 'package:tktts_schedule/screens/additional/share_button.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class DayCard extends StatelessWidget {
  final DateTime date;
  final List<LessonsModel> lessons;
  final double cardWidth;
  final TextScaler scaler;
  final double lessonWidth;
  final bool showShare;
  final Widget Function(LessonsModel, bool) footerBuilder;

  const DayCard({
    super.key,
    required this.date,
    required this.lessons,
    required this.cardWidth,
    required this.scaler,
    required this.lessonWidth,
    required this.footerBuilder,
    this.showShare = false
  });

  @override
  Widget build(BuildContext context) {
    String rawDay = DateFormat('EEEE, dd.MM.yyyy').format(date);
    
    return SizedBox(
      width: cardWidth,
      child: Card(
        color: const Color.fromARGB(255, 243, 249, 255),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: EdgeInsets.zero,
        elevation: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([
                SessionInfo.instance.scheduleService.showTypeNotifier,
                SessionInfo.instance.scheduleService.selectedDateNotifier,
              ]),
              builder: (context, child) {
                final showType = SessionInfo.instance.scheduleService.showTypeNotifier.value;
                if (showType != ShowType.singleDay) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 6, 5, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${rawDay[0].toUpperCase()}${rawDay.substring(1)}',
                                style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            if(showShare)
                              ValueListenableBuilder(
                                valueListenable: SessionInfo.instance.scheduleService.selectedObjectNotifier,
                                builder:(context, value, child){
                                  if(value == null) return SizedBox.shrink();
                                  return shareButton(
                                    context,
                                    from: showType == ShowType.today ? DateUtils.dateOnly(date) : date,
                                    singleDay: showType == ShowType.today
                                  );
                                }
                              ),
                          ],
                        ),
                      ),
                      const Divider(
                        color: Colors.blueGrey,
                        height: 1.6,
                        thickness: 0.8,
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            Wrap(
              spacing: 15.0,
              runSpacing: 10.0,
              children: lessons.map((lesson) {
                final isCurrent = lesson.isCurrent();
                return LessonCard(
                  lesson: lesson,
                  isCurrent: isCurrent,
                  width: lessonWidth,
                  scaler: scaler,
                  footer: footerBuilder(lesson, isCurrent),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}