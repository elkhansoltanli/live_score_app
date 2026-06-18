import '../../../../core/network/dio_client.dart';
import '../models/models.dart';

abstract class IRemoteDataSource {
  Future<List<MatchModel>> getMatches({String? dateFrom, String? dateTo});
  Future<List<MatchModel>> getTodayMatches();
  Future<List<CompetitionModel>> getCompetitions();
  Future<List<StandingModel>> getLeagueStandings(String competitionCode);
  Future<MatchModel> getMatchDetails(int matchId);
  Future<TeamModel> getTeamDetails(int teamId);
  Future<List<MatchModel>> getTeamMatches(int teamId, {int? limit});
  Future<List<MatchModel>> getCompetitionMatches(String competitionCode);
}

class RemoteDataSourceImpl implements IRemoteDataSource {
  final DioClient dioClient;

  RemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<CompetitionModel>> getCompetitions() async {
    final response = await dioClient.dio.get('competitions');
    final comps = response.data['competitions'] as List;
    return comps.map((c) => CompetitionModel.fromJson(c)).toList();
  }

  @override
  Future<List<StandingModel>> getLeagueStandings(String competitionCode) async {
    final response = await dioClient.dio.get('competitions/$competitionCode/standings');
    final standings = response.data['standings'] as List;
    return standings.map((s) => StandingModel.fromJson(s)).toList();
  }

  @override
  Future<MatchModel> getMatchDetails(int matchId) async {
    final response = await dioClient.dio.get('matches/$matchId');
    return MatchModel.fromJson(response.data);
  }

  @override
  Future<List<MatchModel>> getMatches({String? dateFrom, String? dateTo}) async {
    final Map<String, dynamic> query = {};
    if (dateFrom != null) query['dateFrom'] = dateFrom;
    if (dateTo != null) query['dateTo'] = dateTo;
    
    final response = await dioClient.dio.get('matches', queryParameters: query);
    final matches = response.data['matches'] as List;
    return matches.map((m) => MatchModel.fromJson(m)).toList();
  }

  @override
  Future<TeamModel> getTeamDetails(int teamId) async {
    final response = await dioClient.dio.get('teams/$teamId');
    return TeamModel.fromJson(response.data);
  }

  @override
  Future<List<MatchModel>> getTeamMatches(int teamId, {int? limit}) async {
    final Map<String, dynamic>? query = limit != null ? {'limit': limit} : null;
    final response = await dioClient.dio.get('teams/$teamId/matches', queryParameters: query);
    final matches = response.data['matches'] as List;
    return matches.map((m) => MatchModel.fromJson(m)).toList();
  }

  @override
  Future<List<MatchModel>> getCompetitionMatches(String competitionCode) async {
    final response = await dioClient.dio.get('competitions/$competitionCode/matches');
    final matches = response.data['matches'] as List;
    return matches.map((m) => MatchModel.fromJson(m)).toList();
  }

  @override
  Future<List<MatchModel>> getTodayMatches() async {
    final response = await dioClient.dio.get('matches');
    final matches = response.data['matches'] as List;
    return matches.map((m) => MatchModel.fromJson(m)).toList();
  }
}
