import 'package:shababi_admin/features/volleyball/data/models/player-model.dart';

class TeamModel {
  final String name;
  final List<PlayerModel> players;

  TeamModel({required this.name, required this.players});

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      name: json['name'],
      players:
          (json['players'] as List)
              .map((playerJson) => PlayerModel.fromJson(playerJson))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'players': players.map((p) => p.toJson()).toList()};
  }
}
