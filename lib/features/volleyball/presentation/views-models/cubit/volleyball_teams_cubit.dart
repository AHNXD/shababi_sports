import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:shababi_admin/core/utils/cache_helper.dart';
import 'package:shababi_admin/features/volleyball/data/models/player-model.dart';
import 'package:shababi_admin/features/volleyball/data/models/team-model.dart';

part 'volleyball_teams_state.dart';

class VolleyballTeamsCubit extends Cubit<VolleyballTeamsState> {
  static const String _cacheKey = 'volleyball_teams';

  VolleyballTeamsCubit() : super(VolleyballTeamsInitial()) {
    _loadTeamsFromCache();
  }

  List<TeamModel> _teams = [];

  void _loadTeamsFromCache() {
    final jsonString = CacheHelper.getData(key: _cacheKey);
    print(jsonString);
    if (jsonString != null) {
      final decoded = json.decode(jsonString) as List;
      _teams = decoded.map((teamJson) => TeamModel.fromJson(teamJson)).toList();
      emit(VolleyballTeamsLoaded(List.from(_teams)));
    } else {
      emit(VolleyballTeamsLoaded([]));
    }
  }

  void _saveToCache() {
    final jsonString = json.encode(_teams.map((t) => t.toJson()).toList());
    CacheHelper.setString(key: _cacheKey, value: jsonString);
  }

  void _saveAndEmit() {
    emit(VolleyballTeamsLoaded(List.from(_teams)));
    _saveToCache();
  }

  void addTeam(String name) {
    final teamName =
        name.trim().isEmpty ? "Team ${_teams.length + 1}" : name.trim();
    _teams.add(TeamModel(name: teamName, players: []));
    _saveAndEmit();
  }

  void deleteTeam(int index) {
    _teams.removeAt(index);
    _saveAndEmit();
  }

  void importTeams(List<TeamModel> importedTeams) {
    _teams = importedTeams;
    _saveAndEmit();
  }

  void addPlayer(int teamIndex, String playerName) {
    final name =
        playerName.trim().isEmpty
            ? "Player ${_teams[teamIndex].players.length + 1}"
            : playerName.trim();
    _teams[teamIndex].players.add(PlayerModel(name: name));
    _saveAndEmit();
  }

  void deletePlayer(int teamIndex, int playerIndex) {
    _teams[teamIndex].players.removeAt(playerIndex);
    _saveAndEmit();
  }

  void swapPlayers(int teamIndex, int i, int j) {
    final temp = _teams[teamIndex].players[i];
    _teams[teamIndex].players[i] = _teams[teamIndex].players[j];
    _teams[teamIndex].players[j] = temp;
    emit(VolleyballTeamsLoaded(List.from(_teams)));
    _saveAndEmit();
  }

  void rotateTeam(int teamIndex) {
    final players = _teams[teamIndex].players;
    if (players.length < 2) return;

    final playerNames = players.map((p) => p.name).toList();
    final grid = _to2DList(playerNames, 3); // 3 أعمدة
    final flatRotated = _rotateClockwise(grid).expand((row) => row).toList();

    _teams[teamIndex].players.clear();
    _teams[teamIndex].players.addAll(
      flatRotated
          .where((name) => name.isNotEmpty)
          .map((name) => PlayerModel(name: name)),
    );

    _saveAndEmit();
  }

  List<List<String>> _to2DList(List<String> list, int columns) {
    final rows = (list.length / columns).ceil();
    return List.generate(rows, (i) {
      return List.generate(columns, (j) {
        int index = i * columns + j;
        return index < list.length ? list[index] : '';
      });
    });
  }

  List<List<String>> _rotateClockwise(List<List<String>> matrix) {
    final m = matrix.length;
    final n = matrix[0].length;

    if (m * n <= 1) return matrix;

    List<String> ring = [];

    // top row
    for (int j = 0; j < n; j++) {
      ring.add(matrix[0][j]);
    }

    // right col (just bottom right)
    if (m > 1) ring.add(matrix[1][n - 1]);

    // bottom row (reverse)
    if (m > 1) {
      for (int j = n - 2; j >= 0; j--) {
        ring.add(matrix[1][j]);
      }
    }

    // تدوير العنصر الأخير إلى الأول
    ring.insert(0, ring.removeLast());

    // إعادة توزيع القيم بعد التدوير
    int idx = 0;

    for (int j = 0; j < n; j++) {
      matrix[0][j] = ring[idx++];
    }

    if (m > 1) {
      matrix[1][n - 1] = ring[idx++];
      for (int j = n - 2; j >= 0; j--) {
        matrix[1][j] = ring[idx++];
      }
    }

    return matrix;
  }
}
