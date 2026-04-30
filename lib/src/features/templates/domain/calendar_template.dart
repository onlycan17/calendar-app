import 'package:flutter/material.dart';

enum CalendarTemplateId {
  photoFrame,
  sunsetField,
  goldenHourSky,
  paintedDusk,
  twilightField,
  christmasEve,
  christmasNight,
  cozyStudio,
  floatingRoom,
  dreamyRoom,
  forestBreeze,
  calmDaydream,
  moonlitLake,
  auroraGlass,
}

class CalendarTemplate {
  const CalendarTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.priceLabel,
    required this.accentColor,
    required this.isAvailable,
    required this.hasAnimation,
    this.videoAssetPath,
  });

  final CalendarTemplateId id;
  final String name;
  final String subtitle;
  final String priceLabel;
  final Color accentColor;
  final bool isAvailable;
  final bool hasAnimation;
  final String? videoAssetPath;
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
    subtitle: '손그림 애니메이션 감성의 노을과 흐르는 하늘 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFFFB36B),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._Illustration-like_evening_glow_and_a_splendid_sky__a4e14ea5-3e0e-48df-91d9-86b184f6416a_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.goldenHourSky,
    name: 'Golden Hour Sky',
    subtitle: '따뜻한 저녁빛이 퍼지는 일러스트 하늘 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFFFC17A),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._Illustration-like_evening_glow_and_a_splendid_sky__195a4710-c64d-4cf0-bc3f-2d7887605147_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.paintedDusk,
    name: 'Painted Dusk',
    subtitle: '붓으로 칠한 듯한 노을과 깊은 하늘빛 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFEFA1FF),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._Illustration-like_evening_glow_and_a_splendid_sky__3befb02b-fd84-4910-ad1c-12eb7279b6e7_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.twilightField,
    name: 'Twilight Field',
    subtitle: '잔잔한 황혼빛과 부드러운 움직임의 풍경 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFFFAFA3),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._Illustration-like_evening_glow_and_a_splendid_sky__ae1c2613-2c4c-46ef-bcfb-8b5ff7c80928_1.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.christmasEve,
    name: 'Christmas Eve',
    subtitle: '포근한 크리스마스 분위기를 담은 계절 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFFEF8C77),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._A_beautiful_illustration-style_Christmas_scene_--a_6c9b0a24-ceae-4ec4-924a-02b9d112d403_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.christmasNight,
    name: 'Christmas Night',
    subtitle: '반짝이는 겨울밤 감성의 크리스마스 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFF90D7C6),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._A_beautiful_illustration-style_Christmas_scene_--a_f5f14ab1-6614-4cec-a9c3-c2c425bf9330_3.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.cozyStudio,
    name: 'Cozy Studio',
    subtitle: '입체감 있는 방 안 풍경이 천천히 살아나는 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFFB6D77B),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._3d_______--ar_7758_--video_1_afc2390b-4bd1-447f-b55e-36305fe27267_3.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.floatingRoom,
    name: 'Floating Room',
    subtitle: '작은 공간과 몽환적인 움직임을 담은 3D 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFFAFC7FF),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._3d_______--ar_7758_--video_1_4cd30a49-f669-48fa-b6bd-c7be1fb4b930_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.dreamyRoom,
    name: 'Dreamy Room',
    subtitle: '부드러운 입체 오브젝트와 감성 조명이 있는 템플릿',
    priceLabel: '₩3,900',
    accentColor: Color(0xFFD8B4FE),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._3d_______--ar_7758_--video_1_279e04bb-893b-4755-8a7c-bc10388a5e14_0.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.forestBreeze,
    name: 'Forest Breeze',
    subtitle: '맑은 자연 풍경과 산뜻한 움직임의 힐링 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFF8FE3A2),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123._Studio_Ghibli-style_clear_natural_landscape_--ar_7_71b74434-bab3-4767-b82d-176c2ccee425_3.mp4',
  ),
  CalendarTemplate(
    id: CalendarTemplateId.calmDaydream,
    name: 'Calm Daydream',
    subtitle: '차분한 일상 공간에 애니메이션 감성을 더한 템플릿',
    priceLabel: '₩2,900',
    accentColor: Color(0xFFFFD1A3),
    isAvailable: true,
    hasAnimation: true,
    videoAssetPath:
        'assets/videos/gureum123.______--ar_7758_--video_1_e730f6a0-d7c7-487a-a195-8abd97f7d467_3.mp4',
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
