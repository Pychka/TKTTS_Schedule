import 'package:flutter/material.dart';
import 'package:tktts_schedule/get_size.dart';
import 'package:tktts_schedule/screens/additional/day_card.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class ModelCard extends StatelessWidget {
  final Map<DateTime, List<LessonsModel>> days;
  final double cardWidth;
  final ShowType showType;
  final TextScaler scaler;
  final double maxWidth;
  final BaseModel model;
  final bool showShare;

  const ModelCard({
    super.key,
    this.cardWidth = 300.0,
    required this.scaler,
    required this.showType,
    required this.maxWidth,
    required this.days,
    required this.model,
    this.showShare = false,
  });

  @override
  Widget build(BuildContext context) {
    final dates = days.keys.toList();
    final lessons = days.values.toList();
    double currentSize;
    
    return Wrap(
      spacing: scaler.scale(26.0),
      runSpacing: scaler.scale(22.0),
      alignment: WrapAlignment.center,
      children: List.generate(dates.length, (index) {
        currentSize = showType == ShowType.singleDay || showType == ShowType.today ? maxWidth : getSize(cardWidth * 2 + 24, max: cardWidth * 3 + 48, maxWidth, space: 24.0);
        final lessonWidth = getSize(cardWidth, currentSize, screenSpace: 0, space: 15.0);
        
        return DayCard(
          date: dates[index],
          lessons: lessons[index],
          cardWidth: currentSize,
          scaler: scaler,
          lessonWidth: lessonWidth,
          showAdditionalInfo: showShare,
          footerBuilder: (lesson, isCurrent) => 
            model.getFooter(lesson, isCurrent),
        );
      })
    );
  }
}