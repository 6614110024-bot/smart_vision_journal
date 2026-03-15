// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/di/injection.dart';
import 'presentation/blocs/settings/settings_cubit.dart';
import 'presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initDependencies();
  runApp(SmartVisionJournalApp());
}

class SmartVisionJournalApp extends StatelessWidget {
  SmartVisionJournalApp({super.key});

  final _appRouter = AppRouter(navigatorKey: GlobalKey<NavigatorState>());

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, bool>(
      bloc: sl<SettingsCubit>(),
      builder: (context, isDark) {
        return MaterialApp.router(
          title: 'Smart Vision Journal',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme:
                ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _appRouter.config(),
        );
      },
    );
  }
}
