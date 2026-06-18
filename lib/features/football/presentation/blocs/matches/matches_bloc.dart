import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/usecases.dart';
import 'matches_event.dart';
import 'matches_state.dart';

class MatchesBloc extends Bloc<MatchesEvent, MatchesState> {
  final GetTodayMatches getTodayMatches;
  final GetMatchesByDate getMatchesByDate;
  final GetCompetitionMatches getCompetitionMatches;

  MatchesBloc({
    required this.getTodayMatches,
    required this.getMatchesByDate,
    required this.getCompetitionMatches,
  }) : super(MatchesInitial()) {
    on<FetchTodayMatches>(_onFetchTodayMatches);
    on<FetchMatchesByDate>(_onFetchMatchesByDate);
    on<FetchCompetitionMatches>(_onFetchCompetitionMatches);
  }

  Future<void> _onFetchTodayMatches(
    FetchTodayMatches event,
    Emitter<MatchesState> emit,
  ) async {
    emit(MatchesLoading());
    try {
      final matches = await getTodayMatches();
      emit(MatchesLoaded(matches));
    } catch (e) {
      emit(MatchesError(e.toString()));
    }
  }

  Future<void> _onFetchMatchesByDate(
    FetchMatchesByDate event,
    Emitter<MatchesState> emit,
  ) async {
    emit(MatchesLoading());
    try {
      final matches = await getMatchesByDate(event.dateFrom, event.dateTo);
      emit(MatchesLoaded(matches));
    } catch (e) {
      emit(MatchesError(e.toString()));
    }
  }

  Future<void> _onFetchCompetitionMatches(
    FetchCompetitionMatches event,
    Emitter<MatchesState> emit,
  ) async {
    emit(MatchesLoading());
    try {
      final matches = await getCompetitionMatches(event.competitionCode);
      emit(MatchesLoaded(matches));
    } catch (e) {
      emit(MatchesError(e.toString()));
    }
  }
}
