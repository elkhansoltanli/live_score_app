import '../../domain/entities/entities.dart';

class CompetitionModel extends Competition {
  const CompetitionModel({
    required super.id,
    required super.name,
    required super.code,
    super.emblem,
  });

  factory CompetitionModel.fromJson(Map<String, dynamic> json) {
    return CompetitionModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      emblem: json['emblem'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'emblem': emblem,
    };
  }
}

class TeamModel extends Team {
  const TeamModel({
    required super.id,
    required super.name,
    super.shortName,
    super.crest,
    super.form,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
      crest: json['crest'],
      form: json['form'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'crest': crest,
      'form': form,
    };
  }
}

class ScoreModel extends Score {
  const ScoreModel({super.home, super.away});

  factory ScoreModel.fromJson(Map<String, dynamic> json) {
    return ScoreModel(
      home: json['home'],
      away: json['away'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'home': home,
      'away': away,
    };
  }
}

class MatchScoreModel extends MatchScore {
  const MatchScoreModel({super.winner, super.fullTime, super.halfTime});

  factory MatchScoreModel.fromJson(Map<String, dynamic> json) {
    return MatchScoreModel(
      winner: json['winner'],
      fullTime: json['fullTime'] != null
          ? ScoreModel.fromJson(json['fullTime'])
          : null,
      halfTime: json['halfTime'] != null
          ? ScoreModel.fromJson(json['halfTime'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'winner': winner,
      'fullTime': (fullTime as ScoreModel?)?.toJson(),
      'halfTime': (halfTime as ScoreModel?)?.toJson(),
    };
  }
}

class MatchModel extends MatchEntity {
  const MatchModel({
    required super.id,
    required super.competition,
    required super.utcDate,
    required super.status,
    super.minute,
    required super.homeTeam,
    required super.awayTeam,
    required super.score,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'],
      competition: CompetitionModel.fromJson(json['competition'] ?? {}),
      utcDate: DateTime.parse(json['utcDate']),
      status: json['status'],
      minute: json['minute'],
      homeTeam: TeamModel.fromJson(json['homeTeam'] ?? {}),
      awayTeam: TeamModel.fromJson(json['awayTeam'] ?? {}),
      score: MatchScoreModel.fromJson(json['score'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'competition': (competition as CompetitionModel).toJson(),
      'utcDate': utcDate.toIso8601String(),
      'status': status,
      'minute': minute,
      'homeTeam': (homeTeam as TeamModel).toJson(),
      'awayTeam': (awayTeam as TeamModel).toJson(),
      'score': (score as MatchScoreModel).toJson(),
    };
  }
}

class StandingTableModel extends StandingTable {
  const StandingTableModel({
    required super.position,
    required super.team,
    required super.playedGames,
    required super.won,
    required super.draw,
    required super.lost,
    required super.points,
    required super.goalDifference,
  });

  factory StandingTableModel.fromJson(Map<String, dynamic> json) {
    return StandingTableModel(
      position: json['position'],
      team: TeamModel.fromJson(json['team'] ?? {}),
      playedGames: json['playedGames'],
      won: json['won'],
      draw: json['draw'],
      lost: json['lost'],
      points: json['points'],
      goalDifference: json['goalDifference'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position': position,
      'team': (team as TeamModel).toJson(),
      'playedGames': playedGames,
      'won': won,
      'draw': draw,
      'lost': lost,
      'points': points,
      'goalDifference': goalDifference,
    };
  }
}

class StandingModel extends Standing {
  const StandingModel({required super.type, required super.table});

  factory StandingModel.fromJson(Map<String, dynamic> json) {
    return StandingModel(
      type: json['type'],
      table: (json['table'] as List)
          .map((e) => StandingTableModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'table': (table as List<StandingTableModel>).map((e) => e.toJson()).toList(),
    };
  }
}
