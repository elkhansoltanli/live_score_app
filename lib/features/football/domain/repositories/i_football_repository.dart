import '../entities/entities.dart';

abstract class IFootballRepository {
  Future<List<MatchEntity>> getMatches({String? dateFrom, String? dateTo});
  Future<List<MatchEntity>> getCompetitionMatches(String competitionCode);
  Future<List<MatchEntity>> getTodayMatches();
  Future<List<Competition>> getCompetitions();
  Future<List<Standing>> getLeagueStandings(String competitionCode);
  Future<MatchEntity> getMatchDetails(int matchId);
  Future<Team> getTeamDetails(int teamId);
  Future<List<MatchEntity>> getTeamMatches(int teamId, {int? limit});
}
