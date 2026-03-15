// lib/presentation/routes/app_router.dart
import 'package:auto_route/auto_route.dart';
import '../../../domain/entities/note.dart';
import '../pages/home/home_page.dart';
import '../pages/note_form/note_form_page.dart';
import '../pages/note_detail/note_detail_page.dart';
import '../pages/settings/settings_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends _$AppRouter {
  AppRouter({super.navigatorKey});

  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(page: NoteFormRoute.page),
        AutoRoute(page: NoteDetailRoute.page),
        AutoRoute(page: SettingsRoute.page),
      ];
}
