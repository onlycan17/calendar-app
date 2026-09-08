import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';
import 'package:living_calendar/src/features/templates/domain/calendar_template.dart';
import '../widgets/interactive_spring_tap.dart';

class AmbientTemplateStoreSheet extends ConsumerWidget {
  const AmbientTemplateStoreSheet({super.key, required this.settings});

  final AmbientSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isWide = MediaQuery.sizeOf(context).width >= 720;

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.84,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildGrabHandle(),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '감성 템플릿 스토어',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FE3CF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF8FE3CF).withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Text(
                      'Ghibli Motion',
                      style: TextStyle(
                        color: Color(0xFF8FE3CF),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '지브리풍 일러스트 애니메이션 및 고화질 비디오 배경을 바로 적용해 보세요.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  itemCount: calendarTemplates.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 2 : 1,
                    mainAxisExtent: 180,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final CalendarTemplate template = calendarTemplates[index];
                    final bool isSelected = settings.templateId == template.id;

                    return _TemplateStoreCard(
                      template: template,
                      isSelected: isSelected,
                      onApply: template.isAvailable
                          ? () async {
                              await ref
                                  .read(settingsControllerProvider.notifier)
                                  .setTemplate(template.id, settings);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrabHandle() {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _TemplateStoreCard extends StatelessWidget {
  const _TemplateStoreCard({
    required this.template,
    required this.isSelected,
    required this.onApply,
  });

  final CalendarTemplate template;
  final bool isSelected;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '${template.name}, ${template.priceLabel}, ${template.subtitle}'
          '${isSelected ? ', 적용 중' : ''}',
      button: onApply != null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: isSelected ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? template.accentColor
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: template.accentColor.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: <Widget>[
            Container(
              width: 120,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    template.accentColor.withValues(alpha: 0.35),
                    template.accentColor.withValues(alpha: 0.08),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  template.hasAnimation
                      ? Icons.motion_photos_on_outlined
                      : Icons.photo_outlined,
                  size: 38,
                  color: template.accentColor,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            template.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (template.hasAnimation)
                          Icon(
                            Icons.auto_awesome,
                            color: template.accentColor,
                            size: 16,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      template.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          template.priceLabel,
                          style: TextStyle(
                            color: template.accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        InteractiveSpringTap(
                          onTap: isSelected ? null : onApply,
                          tooltip: isSelected
                              ? '${template.name} 적용 중'
                              : '${template.name} 적용하기',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.12)
                                  : template.accentColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isSelected ? '적용 중' : '적용하기',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white70
                                    : const Color(0xFF0C1414),
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
