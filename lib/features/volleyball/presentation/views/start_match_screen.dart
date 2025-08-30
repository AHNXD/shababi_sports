import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/features/volleyball/data/models/player-model.dart';
import 'package:shababi_admin/features/volleyball/data/models/team-model.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';

class StartMatchScreen extends StatefulWidget {
  static const String routeName = '/start-match';

  const StartMatchScreen({super.key});

  @override
  State<StartMatchScreen> createState() => _StartMatchScreenState();
}

class _StartMatchScreenState extends State<StartMatchScreen> {
  TeamModel? selectedTeam1;
  TeamModel? selectedTeam2;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<VolleyballTeamsCubit>().state;
    final List<TeamModel> teams =
        state is VolleyballTeamsLoaded ? state.teams : [];

    return Scaffold(
      appBar: AppBar(
        title: Text('start_match'.tr(context)),
        backgroundColor: AppColors.primaryColors,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child:
            teams.length < 2
                ? Center(
                  child: Text(
                    "not_enough_teams".tr(context),
                    style: TextStyle(color: AppColors.textColor),
                  ),
                )
                : Column(
                  children: [
                    Expanded(child: _buildTeamSelector(context, teams, 1)),
                    const Divider(thickness: 2),
                    Expanded(child: _buildTeamSelector(context, teams, 2)),
                  ],
                ),
      ),
    );
  }

  Widget _buildTeamSelector(
    BuildContext context,
    List<TeamModel> teams,
    int teamNumber,
  ) {
    final selectedTeam = teamNumber == 1 ? selectedTeam1 : selectedTeam2;

    void onTeamChanged(TeamModel? newTeam) {
      setState(() {
        if (teamNumber == 1) {
          selectedTeam1 = newTeam;
        } else {
          selectedTeam2 = newTeam;
        }
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButton<TeamModel>(
                isExpanded: true,
                hint: Text(
                  "select_team".tr(context),
                  style: TextStyle(color: AppColors.primaryColors),
                ),
                value: selectedTeam,
                onChanged: onTeamChanged,
                items:
                    teams.map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(
                          team.name,
                          style: TextStyle(color: AppColors.primaryColors),
                        ),
                      );
                    }).toList(),
              ),
            ),
            if (selectedTeam != null)
              ElevatedButton(
                onPressed: () {
                  final state = context.read<VolleyballTeamsCubit>().state;
                  if (state is VolleyballTeamsLoaded) {
                    final teamIndex = state.teams.indexOf(selectedTeam);
                    if (teamIndex != -1) {
                      context.read<VolleyballTeamsCubit>().rotateTeam(
                        teamIndex,
                      );
                    }
                  }
                },
                child: Text("rotate".tr(context)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedTeam != null)
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0), // من اليمين
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
              child: GridView.count(
                key: ValueKey(
                  selectedTeam.players.map((p) => p.name).join(','),
                ),
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                physics: const NeverScrollableScrollPhysics(),
                children: _buildPlayerTiles(selectedTeam, teamNumber),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildPlayerTiles(TeamModel team, int teamNumber) {
    final originalPlayers = team.players.take(6).toList();

    // Show normally or flipped
    final displayPlayers =
        teamNumber == 2 ? originalPlayers.reversed.toList() : originalPlayers;

    return displayPlayers.asMap().entries.map((entry) {
      final player = entry.value;

      // Get the index from the original team.players to determine role
      final originalIndex = originalPlayers.indexOf(player);

      Color bgColor;
      if (originalIndex > 2) {
        bgColor = Colors.red; // Back row (defense)
      } else if (originalIndex == 0) {
        bgColor = Colors.purple; // Setter (usually front-right)
      } else {
        bgColor = AppColors.primaryColors; // Front row
      }

      return GestureDetector(
        onTap:
            team.players.length > 6
                ? () => _showSubstitutionDialog(context, team, player)
                : null,
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fontSize = constraints.maxWidth / (player.name.length / 2);
              return Text(
                overflow: TextOverflow.ellipsis,
                player.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize.clamp(12, 24),
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      );
    }).toList();
  }

  void _showSubstitutionDialog(
    BuildContext context,
    TeamModel team,
    PlayerModel currentPlayer,
  ) {
    final allPlayers = team.players;
    final current6 = team.players.take(6).toList();
    final substitutes = allPlayers.where((p) => !current6.contains(p)).toList();

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ListView(
          children:
              substitutes.map((sub) {
                return ListTile(
                  title: Text(sub.name),
                  onTap: () {
                    final cubit = context.read<VolleyballTeamsCubit>();
                    int teamIndex = -1;
                    if (cubit.state is VolleyballTeamsLoaded) {
                      final teams =
                          (cubit.state as VolleyballTeamsLoaded).teams;
                      teamIndex = teams.indexOf(team);
                    }
                    final currentIndex = team.players.indexOf(currentPlayer);
                    final subIndex = team.players.indexOf(sub);

                    cubit.swapPlayers(teamIndex, currentIndex, subIndex);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
        );
      },
    );
  }
}
