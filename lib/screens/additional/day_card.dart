import 'package:collection/collection.dart';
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
  final bool showAdditionalInfo;
  final Widget Function(LessonsModel, bool) footerBuilder;

  const DayCard({
    super.key,
    required this.date,
    required this.lessons,
    required this.cardWidth,
    required this.scaler,
    required this.lessonWidth,
    required this.footerBuilder,
    this.showAdditionalInfo = true
  });

  @override
  Widget build(BuildContext context) {
    String rawDay = DateFormat('EEEE, dd.MM.yyyy').format(date);
    final showType = SessionInfo.instance.scheduleService.showTypeNotifier.value;

    return SizedBox(
      width: cardWidth,
      child: Card(
        color: const Color.fromARGB(255, 243, 249, 255),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
        elevation: 0,
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showType != ShowType.singleDay)
              ListenableBuilder(
                listenable: Listenable.merge([
                  SessionInfo.instance.scheduleService.showTypeNotifier,
                  SessionInfo.instance.scheduleService.selectedDateNotifier,
                ]),
                builder: (context, child) {
                  return Column(
                    spacing: 10,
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
                            if(showAdditionalInfo)
                              ValueListenableBuilder(
                                valueListenable: SessionInfo.instance.scheduleService.selectedObjectNotifier,
                                builder:(context, value, child){
                                  if(value == null) return SizedBox.shrink();
                                  return shareButton(
                                    context,
                                    from: showType == ShowType.today ? DateUtils.dateOnly(date) : date,
                                    singleDay: showType == ShowType.today,
                                    backgroundColor: const Color(0x00FFFFFF),
                                    fontColor: const Color(0xFF000000),
                                    highlightColor: const Color(0xFF78BFFF)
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
                },
              ),
            Builder(
              builder: (context) {
                final rawCols = cardWidth ~/ lessonWidth;
                final maxColumns = rawCols < 1 ? 1 : rawCols;
                final rows = lessons.slices(maxColumns).toList();
                final maxRows = rows.length;
                const rad = 20.0;
                final showTop = showType == ShowType.singleDay;
                return Column(
                  spacing: 10.0,
                  mainAxisSize: MainAxisSize.min,
                  children: rows.mapIndexed((rowIndex, rowLessons) {
                    final row = rowIndex + 1;
                    final double colSpacing = maxColumns > 1 
                      ? ((cardWidth - maxColumns * lessonWidth) / (maxColumns - 1)).clamp(0.0, double.infinity) 
                      : 0.0;
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: colSpacing,
                        children: [
                          ...rowLessons.mapIndexed((colIndex, lesson) {
                            final column = colIndex + 1;
                            final isCurrent = lesson.isCurrent();
                             final isLastInIncompleteRow = (colIndex == rowLessons.length - 1) && (rowLessons.length < maxColumns);
                            final radius = BorderRadius.only(
                              topLeft: Radius.circular(column == 1 && row == 1 && showTop ? rad : 0.0),
                              topRight: Radius.circular(row == 1 && column == maxColumns && showTop ? rad : 0.0),
                              bottomLeft: Radius.circular(column == 1 && row == maxRows ? rad : 0.0),
                              bottomRight: Radius.circular(row == maxRows && (column == maxColumns || isLastInIncompleteRow) ? rad : 0.0),
                            );
                            final card = LessonCard(
                              lesson: lesson,
                              isCurrent: isCurrent,
                              width: isLastInIncompleteRow ? double.infinity : lessonWidth,
                              scaler: scaler,
                              footer: footerBuilder(lesson, isCurrent),
                              showAdditionalInfo: showAdditionalInfo,
                              radius: radius,
                            );
                            return isLastInIncompleteRow ? Expanded(child: card) : card;
                          }),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}