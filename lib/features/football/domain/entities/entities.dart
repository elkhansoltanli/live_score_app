import 'package:equatable/equatable.dart';

class Competition extends Equatable {
  final int id;
  final String name;
  final String code;
  final String? emblem;

  const Competition({
    required this.id,
    required this.name,
    required this.code,
    this.emblem,
  });

  @override
  List<Object?> get props => [id, name, code, emblem];
}

class Team extends Equatable {
  final int id;
  final String name;
  final String? shortName;
  final String? crest;
  final String? form;

  const Team({
    required this.id,
    required this.name,
    this.shortName,
    this.crest,
    this.form,
  });

  @override
  List<Object?> get props => [id, name, shortName, crest, form];
}

class Score extends Equatable {
  final int? home;
  final int? away;

  const Score({this.home, this.away});

  @override
  List<Object?> get props => [home, away];
}

class MatchScore extends Equatable {
  final String? winner;
  final Score? fullTime;
  final Score? halfTime;

  const MatchScore({this.winner, this.fullTime, this.halfTime});

  @override
  List<Object?> get props => [winner, fullTime, halfTime];
}

class MatchEntity extends Equatable {
  final int id;
  final Competition competition;
  final DateTime utcDate;
  final String status;
  final int? minute;
  final Team homeTeam;
  final Team awayTeam;
  final MatchScore score;

  const MatchEntity({
    required this.id,
    required this.competition,
    required this.utcDate,
    required this.status,
    this.minute,
    required this.homeTeam,
    required this.awayTeam,
    required this.score,
  });

  bool get isLive => status == 'IN_PLAY' || status == 'PAUSED';

  @override
  List<Object?> get props => [
        id,
        competition,
        utcDate,
        status,
        minute,
        homeTeam,
        awayTeam,
        score,
      ];
}

class StandingTable extends Equatable {
  final int position;
  final Team team;
  final int playedGames;
  final int won;
  final int draw;
  final int lost;
  final int points;
  final int goalDifference;

  const StandingTable({
    required this.position,
    required this.team,
    required this.playedGames,
    required this.won,
    required this.draw,
    required this.lost,
    required this.points,
    required this.goalDifference,
  });

  @override
  List<Object?> get props => [
        position,
        team,
        playedGames,
        won,
        draw,
        lost,
        points,
        goalDifference,
      ];
}

class Standing extends Equatable {
  final String type; // e.g. TOTAL
  final List<StandingTable> table;

  const Standing({required this.type, required this.table});

  @override
  List<Object?> get props => [type, table];
}

class Player extends Equatable {
  final int id;
  final String name;
  final String? position;
  final int? shirtNumber;

  const Player({
    required this.id,
    required this.name,
    this.position,
    this.shirtNumber,
  });

  @override
  List<Object?> get props => [id, name, position, shirtNumber];
}
