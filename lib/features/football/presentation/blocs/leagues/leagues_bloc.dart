import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/usecases.dart';
import 'leagues_event.dart';
import 'leagues_state.dart';

class LeaguesBloc extends Bloc<LeaguesEvent, LeaguesState> {
  final GetCompetitions getCompetitions;
  final GetLeagueStandings getLeagueStandings;

  LeaguesBloc({
    required this.getCompetitions,
    required this.getLeagueStandings,
  }) : super(LeaguesInitial()) {
    on<FetchCompetitions>(_onFetchCompetitions);
    on<FetchLeagueStandings>(_onFetchLeagueStandings);
  }

  Future<void> _onFetchCompetitions(
    FetchCompetitions event,
    Emitter<LeaguesState> emit,
  ) async {
    emit(LeaguesLoading());
    try {
      final competitions = await getCompetitions();
      emit(CompetitionsLoaded(competitions));
    } catch (e) {
      emit(LeaguesError(e.toString()));
    }
  }

  Future<void> _onFetchLeagueStandings(
    FetchLeagueStandings event,
    Emitter<LeaguesState> emit,
  ) async {
    emit(LeaguesLoading());
    try {
      final standings = await getLeagueStandings(event.competitionCode);
      emit(StandingsLoaded(standings));
    } catch (e) {
      emit(LeaguesError(e.toString()));
    }
  }
}
