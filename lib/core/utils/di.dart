import 'package:get_it/get_it.dart';
import '../navigation/app_router.dart';
import '../storage/local_database.dart';
import '../../features/library/data/saved_codes.dart';
import '../../features/library/domain/code_repository.dart';
import '../../features/library/presentation/library_cubit.dart';
import '../../features/studio/presentation/studio_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton(LocalDatabase.new, dispose: (db) => db.close());
  getIt.registerLazySingleton<CodeRepository>(() => SavedCodes(getIt()));
  getIt.registerLazySingleton(
    () => LibraryCubit(getIt()),
    dispose: (cubit) => cubit.close(),
  );
  getIt.registerLazySingleton(
    StudioCubit.new,
    dispose: (cubit) => cubit.close(),
  );
  getIt.registerLazySingleton(
    createAppRouter,
    dispose: (router) => router.dispose(),
  );
}
