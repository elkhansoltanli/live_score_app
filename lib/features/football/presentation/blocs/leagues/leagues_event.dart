import 'package:equatable/equatable.dart';

abstract class LeaguesEvent extends Equatable {
  const LeaguesEvent();

  @override
  List<Object?> get props => [];
}

class FetchCompetitions extends LeaguesEvent {}

class FetchLeagueStandings extends LeaguesEvent {
  final String competitionCode;

  const FetchLeagueStandings(this.competitionCode);

  @override
  List<Object?> get props => [competitionCode];
}
