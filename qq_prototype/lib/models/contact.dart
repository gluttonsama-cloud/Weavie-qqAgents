import 'package:flutter/material.dart';

enum RelationType { friend, classmate, family, colleague, crush, teacher, projectTeammate }

enum OnlineStatus { online, offline, busy }

class Contact {
  final String id;
  final String name;
  final String avatarLetter;
  final Color themeColor;
  final String group;
  final RelationType relationType;
  OnlineStatus onlineStatus;
  final String signature;
  final String? avatarUrl;

  Contact({
    required this.id,
    required this.name,
    required this.avatarLetter,
    required this.themeColor,
    required this.group,
    required this.relationType,
    this.onlineStatus = OnlineStatus.online,
    this.signature = '',
    this.avatarUrl,
  });

  String get relationLabel {
    switch (relationType) {
      case RelationType.friend: return '朋友';
      case RelationType.classmate: return '同学';
      case RelationType.family: return '家人';
      case RelationType.colleague: return '同事';
      case RelationType.crush: return '朋友 / 有好感';
      case RelationType.teacher: return '老师';
      case RelationType.projectTeammate: return '项目队友';
    }
  }

  String get onlineLabel {
    switch (onlineStatus) {
      case OnlineStatus.online: return '手机在线';
      case OnlineStatus.offline: return '离线';
      case OnlineStatus.busy: return '忙碌';
    }
  }
}
