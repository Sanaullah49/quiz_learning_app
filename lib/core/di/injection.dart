import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/quiz_repository.dart';
import '../../data/services/api_service.dart';
import '../../data/services/local_storage_service.dart';
import '../../presentation/blocs/quiz/quiz_bloc.dart';
import '../../presentation/blocs/user/user_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);
  getIt.registerLazySingleton<http.Client>(() => http.Client());

  getIt.registerLazySingleton<ApiService>(
    () => ApiService(client: getIt<http.Client>()),
  );
  getIt.registerLazySingleton<LocalStorageService>(
    () => LocalStorageService(prefs: getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<QuizRepository>(
    () => QuizRepository(
      apiService: getIt<ApiService>(),
      localStorageService: getIt<LocalStorageService>(),
    ),
  );

  getIt.registerFactory<QuizBloc>(
    () => QuizBloc(repository: getIt<QuizRepository>()),
  );
  getIt.registerFactory<UserBloc>(
    () => UserBloc(localStorageService: getIt<LocalStorageService>()),
  );
}
