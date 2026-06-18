import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';

abstract class LeaguesState extends Equatable {
  const LeaguesState();

  @override
  List<Object?> get props => [];
}

class LeaguesInitial extends LeaguesState {}

class LeaguesLoading extends LeaguesState {}

class CompetitionsLoaded extends LeaguesState {
  final List<Competition> competitions;

  const CompetitionsLoaded(this.competitions);

  @override
  List<Object?> get props => [competitions];
}

class StandingsLoaded extends LeaguesState {
  final List<Standing> standings;

  const StandingsLoaded(this.standings);

  @override
  List<Object?> get props => [standings];
}

class LeaguesError extends LeaguesState {
  final String message;

  const LeaguesError(this.message);

  @override
  List<Object?> get props => [message];
}
