import 'team_summary_model.dart';

class StandingModel {
  final String id;
  final int position;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int points;
  final int gameWins;
  final int gameLosses;
  final int gameDifference;
  final TeamSummaryModel team;

  const StandingModel({
    required this.id,
    required this.position,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.points,
    required this.gameWins,
    required this.gameLosses,
    required this.gameDifference,
    required this.team,
  });

  factory StandingModel.fromJson(Map<String, dynamic> json) {
    return StandingModel(
      id: json['id']?.toString() ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      played: (json['played'] as num?)?.toInt() ?? 0,
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      gameWins: (json['gameWins'] as num?)?.toInt() ?? 0,
      gameLosses: (json['gameLosses'] as num?)?.toInt() ?? 0,
      gameDifference: (json['gameDifference'] as num?)?.toInt() ?? 0,
      team: json['team'] is Map
          ? TeamSummaryModel.fromJson(
              (json['team'] as Map).map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            )
          : const TeamSummaryModel(id: '', name: '', shortName: '', slug: ''),
    );
  }
}
