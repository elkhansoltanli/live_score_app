import '../entities/entities.dart';
import '../repositories/i_football_repository.dart';

class GetTodayMatches {
  final IFootballRepository repository;

  GetTodayMatches(this.repository);

  Future<List<MatchEntity>> call() {
    return repository.getTodayMatches();
  }
}

class GetMatchesByDate {
  final IFootballRepository repository;

  GetMatchesByDate(this.repository);

  Future<List<MatchEntity>> call(String dateFrom, String dateTo) {
    return repository.getMatches(dateFrom: dateFrom, dateTo: dateTo);
  }
}

class GetCompetitions {
  final IFootballRepository repository;

  GetCompetitions(this.repository);

  Future<List<Competition>> call() {
    return repository.getCompetitions();
  }
}

class GetLeagueStandings {
  final IFootballRepository repository;

  GetLeagueStandings(this.repository);

  Future<List<Standing>> call(String competitionCode) {
    return repository.getLeagueStandings(competitionCode);
  }
}

class GetMatchDetails {
  final IFootballRepository repository;

  GetMatchDetails(this.repository);

  Future<MatchEntity> call(int matchId) {
    return repository.getMatchDetails(matchId);
  }
}

class GetTeamDetails {
  final IFootballRepository repository;

  GetTeamDetails(this.repository);

  Future<Team> call(int teamId) {
    return repository.getTeamDetails(teamId);
  }
}

class GetTeamMatches {
  final IFootballRepository repository;

  GetTeamMatches(this.repository);

  Future<List<MatchEntity>> call(int teamId, {int? limit}) {
    return repository.getTeamMatches(teamId, limit: limit);
  }
}

class GetCompetitionMatches {
  final IFootballRepository repository;

  GetCompetitionMatches(this.repository);

  Future<List<MatchEntity>> call(String competitionCode) {
    return repository.getCompetitionMatches(competitionCode);
  }
}
