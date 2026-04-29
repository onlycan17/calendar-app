import 'package:flutter/material.dart';

enum CalendarTemplateId { photoFrame, sunsetField, moonlitLake, auroraGlass }

class CalendarTemplate {
  const CalendarTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.priceLabel,
    required this.accentColor,
    required this.isAvailable,
    required this.hasAnimation,
  });

  final CalendarTemplateId id;
  final String name;
  final String subtitle;
  final String priceLabel;
  final Color accentColor;
  final bool isAvailable;
  final bool hasAnimation;
}

const List<CalendarTemplate> calendarTemplates = <CalendarTemplate>[
  CalendarTemplate(
    id: CalendarTemplateId.photoFrame,
    name: 'Photo Frame',
    subtitle: '내 갤러리 사진을 전체 화면으로 채우는 기본 템플릿',
    priceLabel: '기본 제공',
    accentColor: Color(0xFF8FE3CF),
    isAvailable: true,
    hasAnimation: false,
  ),
  CalendarTemplate(
    id: CalendarTemplateId.sunsetField,
    name: 'Sunset Field',
    subtitle: '손그림 애니메이션 감성의 노을, 들판, 흐르는 구름 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFFFB36B),
    isAvailable: true,
    hasAnimation: true,
  ),
  CalendarTemplate(
    id: CalendarTemplateId.moonlitLake,
    name: 'Moonlit Lake',
    subtitle: '달빛 호수와 잔잔한 물결이 있는 야간 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFF9DB7FF),
    isAvailable: false,
    hasAnimation: true,
  ),
  CalendarTemplate(
    id: CalendarTemplateId.auroraGlass,
    name: 'Aurora Glass',
    subtitle: '오로라와 투명 글래스 패널이 어우러진 프리미엄 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFFA7F3D0),
    isAvailable: false,
    hasAnimation: true,
  ),
];

CalendarTemplate calendarTemplateById(CalendarTemplateId id) {
  return calendarTemplates.firstWhere(
    (template) => template.id == id,
    orElse: () => calendarTemplates.first,
  );
}
