import 'package:tktts_schedule/models/data_base.dart';

class CoupleSubgroupModel {
  Couple couple;
  Teacher teacher;
  Auditory auditorie;
  Group group;
  int number = 1;

  CoupleSubgroupModel(
    this.couple,
    this.teacher,
    this.auditorie,
    this.group,
    this.number
  );

   Map<String, dynamic> toJson() => {
        'couple': couple.toJson(),
        'teacher': teacher.toJson(),
        'auditorie': auditorie.toJson(),
        'group': group.toJson(),
        'number': number,
      };

  factory CoupleSubgroupModel.fromJson(Map<String, dynamic> json) =>
      CoupleSubgroupModel(
        Couple.fromJson(json['couple'] as Map<String, dynamic>),
        Teacher.fromJson(json['teacher'] as Map<String, dynamic>),
        Auditory.fromJson(json['auditorie'] as Map<String, dynamic>),
        Group.fromJson(json['group'] as Map<String, dynamic>),
        json['number'] as int,
      );
}