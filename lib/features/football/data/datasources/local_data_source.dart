import '../../../../core/cache/cache_manager.dart';
import '../models/models.dart';

abstract class ILocalDataSource {
  Future<void> cacheCompetitions(List<CompetitionModel> competitions);
  List<CompetitionModel>? getCachedCompetitions();

  Future<void> cacheTodayMatches(List<MatchModel> matches);
  List<MatchModel>? getCachedTodayMatches();

  Future<void> cacheLeagueStandings(String code, List<StandingModel> standings);
  List<StandingModel>? getCachedLeagueStandings(String code);

  Future<void> cacheCompetitionMatches(String competitionCode, List<MatchModel> matches);
  Future<List<MatchModel>> getCompetitionMatches(String competitionCode);
}

class LocalDataSourceImpl implements ILocalDataSource {
  final CacheManager cacheManager;

  LocalDataSourceImpl(this.cacheManager);

  // Constants for cache durations based on PRD requirements
  static const Duration _competitionsCacheDuration = Duration(hours: 1);
  static const Duration _todayMatchesCacheDuration = Duration(minutes: 1);
  static const Duration _standingsCacheDuration = Duration(minutes: 15);

  @override
  Future<void> cacheCompetitions(List<CompetitionModel> competitions) async {
    final data = competitions.map((e) => e.toJson()).toList();
    await cacheManager.saveCache('competitions', data);
  }

  @override
  List<CompetitionModel>? getCachedCompetitions() {
    final data = cacheManager.getCache('competitions', _competitionsCacheDuration);
    if (data != null && data is List) {
      return data.map((e) => CompetitionModel.fromJson(e)).toList();
    }
    return null;
  }

  @override
  Future<void> cacheLeagueStandings(String code, List<StandingModel> standings) async {
    final data = standings.map((e) => e.toJson()).toList();
    await cacheManager.saveCache('standings_$code', data);
  }

  @override
  List<StandingModel>? getCachedLeagueStandings(String code) {
    final data = cacheManager.getCache('standings_$code', _standingsCacheDuration);
    if (data != null && data is List) {
      return data.map((e) => StandingModel.fromJson(e)).toList();
    }
    return null;
  }

  @override
  Future<void> cacheTodayMatches(List<MatchModel> matches) async {
    final data = matches.map((e) => e.toJson()).toList();
    await cacheManager.saveCache('today_matches', data);
  }

  @override
  List<MatchModel>? getCachedTodayMatches() {
    final data = cacheManager.getCache('today_matches', _todayMatchesCacheDuration);
    if (data != null && data is List) {
      return data.map((e) => MatchModel.fromJson(e)).toList();
    }
    return null;
  }

  @override
  Future<void> cacheCompetitionMatches(String competitionCode, List<MatchModel> matches) async {
    // Optionally cache fixtures for this specific competition
  }

  @override
  Future<List<MatchModel>> getCompetitionMatches(String competitionCode) async {
    return [];
  }
}
