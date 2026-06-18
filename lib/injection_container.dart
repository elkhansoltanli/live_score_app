import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/cache/cache_manager.dart';
import 'core/network/dio_client.dart';
import 'core/services/notification_service.dart';
import 'features/football/data/datasources/local_data_source.dart';
import 'features/football/data/datasources/remote_data_source.dart';
import 'features/football/data/repositories/football_repository_impl.dart';
import 'features/football/domain/repositories/i_football_repository.dart';
import 'features/football/domain/usecases/usecases.dart';
import 'features/football/presentation/blocs/matches/matches_bloc.dart';
import 'features/football/presentation/blocs/leagues/leagues_bloc.dart';
import 'features/football/presentation/blocs/favorites/favorites_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  // Core
  sl.registerLazySingleton(() => DioClient(sl()));
  sl.registerLazySingleton(() => CacheManager(sl()));
  
  sl.registerLazySingleton(() => NotificationService());

  // Data sources
  sl.registerLazySingleton<IRemoteDataSource>(
    () => RemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ILocalDataSource>(
    () => LocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<IFootballRepository>(
    () => FootballRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTodayMatches(sl()));
  sl.registerLazySingleton(() => GetMatchesByDate(sl()));
  sl.registerLazySingleton(() => GetCompetitions(sl()));
  sl.registerLazySingleton(() => GetLeagueStandings(sl()));
  sl.registerLazySingleton(() => GetMatchDetails(sl()));
  sl.registerLazySingleton(() => GetTeamDetails(sl()));
  sl.registerLazySingleton(() => GetTeamMatches(sl()));
  sl.registerLazySingleton(() => GetCompetitionMatches(sl()));

  // Blocs
  sl.registerFactory(() => MatchesBloc(
    getTodayMatches: sl(),
    getMatchesByDate: sl(),
    getCompetitionMatches: sl(),
  ));

  sl.registerFactory(() => LeaguesBloc(
    getCompetitions: sl(),
    getLeagueStandings: sl(),
  ));

  sl.registerFactory(() => FavoritesBloc(sl()));
}
