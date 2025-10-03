import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/database/database_helper.dart';
import 'core/services/audio_service.dart';
import 'core/services/file_scanner_service.dart';
import 'features/music_library/bloc/music_library_bloc.dart';
import 'features/music_library/bloc/music_library_event.dart';
import 'features/player/bloc/player_bloc.dart';
import 'features/player/bloc/player_event.dart';
import 'features/home/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize just_audio_background
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.orionplayer.audio',
    androidNotificationChannelName: 'Orion Player',
    androidNotificationOngoing: true,
  );

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Setup service locator
  await setupServiceLocator();

  runApp(const OrionPlayerApp());
}

class OrionPlayerApp extends StatelessWidget {
  const OrionPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => MusicLibraryBloc(
            db: getIt<DatabaseHelper>(),
            scanner: getIt<FileScannerService>(),
          )..add(const LoadLibrary()),
        ),
        BlocProvider(
          create: (context) => PlayerBloc(
            audioService: getIt<AudioService>(),
          )..add(const InitializePlayer()),
        ),
      ],
      child: MaterialApp(
        title: 'Orion Player',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const MainScreen(),
      ),
    );
  }
}
