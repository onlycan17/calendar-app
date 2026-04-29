import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/living_calendar_theme.dart';
import 'features/ambient_display/presentation/ambient_home_screen.dart';

final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const AmbientHomeScreen();
      },
    ),
  ],
);

class LivingCalendarApp extends StatelessWidget {
  const LivingCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Living Calendar',
      debugShowCheckedModeBanner: false,
      theme: LivingCalendarTheme.dark(),
      routerConfig: _router,
    );
  }
}
