class PlayerModel {
  final String name;

  PlayerModel({required this.name});

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(name: json['name']);
  }

  Map<String, dynamic> toJson() {
    return {'name': name};
  }
}
