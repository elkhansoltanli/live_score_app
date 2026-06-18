import 'package:equatable/equatable.dart';

abstract class MatchesEvent extends Equatable {
  const MatchesEvent();

  @override
  List<Object?> get props => [];
}

class FetchTodayMatches extends MatchesEvent {}

class FetchMatchesByDate extends MatchesEvent {
  final String dateFrom;
  final String dateTo;

  const FetchMatchesByDate(this.dateFrom, this.dateTo);

  @override
  List<Object> get props => [dateFrom, dateTo];
}

class FetchCompetitionMatches extends MatchesEvent {
  final String competitionCode;

  const FetchCompetitionMatches(this.competitionCode);

  @override
  List<Object> get props => [competitionCode];
}
