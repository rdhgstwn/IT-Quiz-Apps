import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_quiz/app/router/app_router.dart';
import 'package:it_quiz/core/theme/app_theme.dart';
import 'package:it_quiz/features/settings/presentation/theme_controller.dart';

class ItQuizApp extends ConsumerWidget {
  const ItQuizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp.router(
      title: 'IT Quiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
