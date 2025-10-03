import 'package:get_it/get_it.dart';
import '../database/database_helper.dart';
import '../services/audio_service.dart';
import '../services/file_scanner_service.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Services
  getIt.registerLazySingleton(() => DatabaseHelper.instance);
  getIt.registerLazySingleton(() => AudioService.instance);
  getIt.registerLazySingleton(() => FileScannerService.instance);

  // Initialize audio service
  await getIt<AudioService>().init();
}
