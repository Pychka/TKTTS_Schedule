import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:tktts_schedule/ui_models/group_model.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';
import 'package:tktts_schedule/ui_models/teacher_model.dart';
import 'package:tktts_schedule/ui_models/auditory_model.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tktts_schedule/date_time_to_int.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/services/crypto_service.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/couple_subgroup_model.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';

class BaseModel<T extends ScheduleObject> extends ChangeNotifier {
  T _scheduleObject;
  T get scheduleObject => _scheduleObject;

  set scheduleObject(T value) {
    if (_scheduleObject == value) return;
    _scheduleObject = value;
    notifyListeners(); 
  }

  String get modelTypeString {
    if (scheduleObject is Group) return 'group';
    if (scheduleObject is Teacher) return 'teacher';
    if (scheduleObject is Auditory) return 'auditory';
    throw UnsupportedError('Неизвестный тип ScheduleObject: ${scheduleObject.runtimeType}');
  }

  ModelType get modelType {
    if (scheduleObject is Group) return ModelType.group;
    if (scheduleObject is Teacher) return ModelType.teacher;
    if (scheduleObject is Auditory) return ModelType.auditory;
    throw UnsupportedError('Неизвестный тип ScheduleObject: ${scheduleObject.runtimeType}');
  }

  List<LessonsModel> lessons;
  List<LessonsModel> lessonsToShow;
  BaseModel(
    this._scheduleObject,
    this.lessons
  ) : lessonsToShow = lessons;

  void clearLessons(){
    lessons.clear();
    notifyListeners();
  }

  void setLessons(List<LessonsModel> lessons){
    this.lessons = lessons;
    notifyListeners();
  }

  void setLessonsToShow(List<LessonsModel> lessons){
    lessonsToShow = lessons;
    notifyListeners();
  }

  Map<DateTime, List<LessonsModel>> get groupedLessons => groupBy(lessonsToShow, (lesson) => lesson.couple.date );

  Map<DateTime, List<LessonsModel>> get groupedRawLessons => groupBy(lessons, (lesson) => lesson.couple.date );

  Widget getFooter(LessonsModel lesson, bool isCurrent){
    return Text('Заглушка');
  }

  Widget getObjectFooterButton(
    ScheduleObject object,
    IconData icon,
    bool isCurrent,
    String semanticLabelIcon,
    Future<dynamic> Function({required int id, bool changeSelection}) changeModel,
    {
      MainAxisAlignment align = MainAxisAlignment.start
    }
  ){
    if(object.id == -1) return SizedBox.shrink();

    final buttonStyle = TextButton.styleFrom(
      alignment: Alignment.centerLeft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
    final scaler = TextScaler.linear(1);
    return Expanded(
      child: TextButton(
        onPressed: () {
          changeModel(id: object.id);
        },
        style: buttonStyle,
        child: Row(
          mainAxisAlignment: align,
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            Icon(
              icon,
              color: isCurrent ? Colors.white : Colors.black87,
              semanticLabel: semanticLabelIcon,
            ),
            Flexible(
              child: Text(
                object.name,
                textAlign: TextAlign.start,
                overflow: TextOverflow.ellipsis,
                textScaler: scaler,
                maxLines: 2, 
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                  color: isCurrent ? Colors.white : Colors.black87
                ),
              ),
            ),
          ],
        )
      ),
    );
  }

  Future save() async{
    Set<Auditory> auditories = {};
    Set<Teacher> teachers = {};
    Set<Group> groups = {};
    for(final lesson in lessons){
      for(final subgroup in lesson.subgroups){
        auditories.add(subgroup.auditorie);
        teachers.add(subgroup.teacher);
        groups.add(subgroup.group);
      }
    }
    await SessionInfo.instance.scheduleService.dataBase.transaction(() async {
      await SessionInfo.instance.scheduleService.dataBase.updateAuditories(auditories);
      await SessionInfo.instance.scheduleService.dataBase.updateTeachers(teachers);
      await SessionInfo.instance.scheduleService.dataBase.updateGroups(groups);
      await SessionInfo.instance.scheduleService.dataBase.updateCalls(lessons.map((e) => e.call));
      await SessionInfo.instance.scheduleService.dataBase.updateCouples(lessons.map((e) => e.couple));
      await SessionInfo.instance.scheduleService.dataBase.updateCoupleCall(
        lessons.map((l) => 
          CoupleCall(coupleId: l.couple.id, lessonTime: l.call.time, lessonWeekday: l.call.weekday)
        )
      );
      await SessionInfo.instance.scheduleService.dataBase.updateCoupleSubgroups(
        lessons.expand((l) => 
          l.subgroups.map((s) =>
            CoupleSubgroup(coupleId: s.couple.id, auditoryId: s.auditorie.id, teacherId: s.teacher.id, groupId: s.group.id, number: s.number)
          )
        )
      );
    });
  }

  String copy({ DateTime? from, bool singleDay = false }){
    final buffer = StringBuffer();
    List<LessonsModel>? lessons;
    int dayIndex = 0;
    List<DateTime> dates = from == null ? groupedRawLessons.keys.toList() : singleDay ? [from] : groupedRawLessons.keys.where((x) => x.toInt() >= from.toInt()).toList();
    for(final day in dates){
      lessons = groupedRawLessons[day];
      if(lessons == null || lessons.isEmpty) continue;

      buffer.writeln(DateFormat('dd.MM.yyyy').format(day));
      buffer.writeln('=====================');
      int index = 0;
      for(final lesson in lessons){
        buffer.writeln('${lesson.call.time} пара, ${lesson.call.timeStart} - ${lesson.call.timeEnd}');
        buffer.writeln(lesson.couple.subject);
        getFooterString(lesson.subgroups, buffer);
        if(index++ < lessons.length - 1) buffer.writeln();
      }
      if(dayIndex++ < dates.length - 1) buffer.writeln();
    }
    return buffer.toString();
  }

  void getFooterString(List<CoupleSubgroupModel> subgroups, StringBuffer buffer){
    
  }
Map<String, dynamic> toJson({DateTime? from, bool singleDay = false}) {
    final List<LessonsModel> filteredLessons;
    if (from == null) {
      filteredLessons = lessons;
    } else if (singleDay) {
      filteredLessons = groupedRawLessons[from] ?? [];
    } else {
      final fromInt = from.toInt();
      filteredLessons = lessons.where((l) => l.couple.date.toInt() >= fromInt).toList();
    }

    return {
      'version': 1,
      'type': modelTypeString,
      'scheduleObject': (scheduleObject as dynamic).toJson(),
      'lessons': filteredLessons.map((l) => l.toJson()).toList(),
    };
  }

  String exportToJsonString({DateTime? from, bool singleDay = false}) =>
      jsonEncode(toJson(from: from, singleDay: singleDay));

  static BaseModel fromCleanJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    return switch (type) {
      'group' => GroupModel.fromCleanJson(json),
      'teacher' => TeacherModel.fromCleanJson(json),
      'auditory' => AuditoryModel.fromCleanJson(json),
      _ => throw FormatException('Unexpected schedule type in file: $type'),
    };
  }

  static Future<BaseModel> loadEncryptedBytes(Uint8List bytes) async {
    final plain = await CryptoService().decrypt(bytes);
    final jsonMap = jsonDecode(plain) as Map<String, dynamic>;
    return BaseModel.fromCleanJson(jsonMap);
  }
}

extension ModelFileIO<T extends ScheduleObject> on BaseModel<T> {
  Future<Uint8List> exportEncryptedBytes({
    DateTime? from,
    bool singleDay = false,
  }) async {
    final jsonStr = exportToJsonString(from: from, singleDay: singleDay);
    return CryptoService().encrypt(jsonStr);
  }

  Future<File> saveEncrypted(
    String fileName, {
    DateTime? from,
    bool singleDay = false,
  }) async {
    final file = File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName');
    final bytes = await exportEncryptedBytes(
      from: from,
      singleDay: singleDay,
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}