import '../../domain/entities/entities.dart';
import '../../domain/repositories/i_football_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';

class FootballRepositoryImpl implements IFootballRepository {
  final IRemoteDataSource remoteDataSource;
  final ILocalDataSource localDataSource;

  FootballRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Competition>> getCompetitions() async {
    try {
      final cached = localDataSource.getCachedCompetitions();
      if (cached != null) return cached;

      final remote = await remoteDataSource.getCompetitions();
      await localDataSource.cacheCompetitions(remote);
      return remote;
    } catch (e) {
      // In a real app we would use Either<Failure, List<Competition>> with dartz
      // For now, if API fails and we have no valid cache, try to return an expired cache or throw
      rethrow;
    }
  }

  @override
  Future<List<Standing>> getLeagueStandings(String competitionCode) async {
    try {
      final cached = localDataSource.getCachedLeagueStandings(competitionCode);
      if (cached != null) return cached;

      final remote = await remoteDataSource.getLeagueStandings(competitionCode);
      await localDataSource.cacheLeagueStandings(competitionCode, remote);
      return remote;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MatchEntity> getMatchDetails(int matchId) async {
    // Match details might not need long cache if live, but we'll fetch direct
    return await remoteDataSource.getMatchDetails(matchId);
  }

  @override
  Future<List<MatchEntity>> getMatches({String? dateFrom, String? dateTo}) async {
    return await remoteDataSource.getMatches(dateFrom: dateFrom, dateTo: dateTo);
  }

  @override
  Future<Team> getTeamDetails(int teamId) async {
    return await remoteDataSource.getTeamDetails(teamId);
  }

  @override
  Future<List<MatchEntity>> getTeamMatches(int teamId, {int? limit}) async {
    return await remoteDataSource.getTeamMatches(teamId, limit: limit);
  }

  @override
  Future<List<MatchEntity>> getTodayMatches() async {
    try {
      final cached = localDataSource.getCachedTodayMatches();
      if (cached != null) return cached;

      final remote = await remoteDataSource.getTodayMatches();
      // Sort to prioritize live matches at the top (IN_PLAY or PAUSED)
      remote.sort((a, b) {
        if (a.isLive && !b.isLive) return -1;
        if (!a.isLive && b.isLive) return 1;
        return a.utcDate.compareTo(b.utcDate);
      });
      await localDataSource.cacheTodayMatches(remote);
      return remote;
    } catch (e) {
      throw Exception('Failed to load today matches');
    }
  }

  @override
  Future<List<MatchEntity>> getCompetitionMatches(String competitionCode) async {
    try {
      final remoteMatches = await remoteDataSource.getCompetitionMatches(competitionCode);
      return remoteMatches;
    } catch (e) {
      throw Exception('Failed to load competition matches');
    }
  }
}
