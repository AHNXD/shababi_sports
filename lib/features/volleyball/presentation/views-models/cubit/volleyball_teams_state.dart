part of 'volleyball_teams_cubit.dart';

@immutable
sealed class VolleyballTeamsState {}

final class VolleyballTeamsInitial extends VolleyballTeamsState {}

final class VolleyballTeamsLoaded extends VolleyballTeamsState {
  final List<TeamModel> teams;

  VolleyballTeamsLoaded(this.teams);
}
