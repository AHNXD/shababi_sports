import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/features/volleyball/data/models/player-model.dart';
import 'package:shababi_admin/features/volleyball/data/models/team-model.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';

class TeamDetailScreen extends StatefulWidget {
  final TeamModel team;
  final int teamNumber; // اختياري، للتحكم في عرض اللاعبين مع الفليب مثلاً

  const TeamDetailScreen({super.key, required this.team, this.teamNumber = 1});

  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  late TeamModel displayedTeam;
  late int teamIndex;

  @override
  void initState() {
    super.initState();

    final state = context.read<VolleyballTeamsCubit>().state;
    if (state is VolleyballTeamsLoaded) {
      teamIndex = state.teams.indexWhere((t) => t == widget.team);
      if (teamIndex == -1) {
        teamIndex = 0; // احتياطاً
      }
      displayedTeam = state.teams[teamIndex];
    } else {
      displayedTeam = widget.team;
      teamIndex = -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (teamIndex != -1) {
            context.read<VolleyballTeamsCubit>().rotateTeam(teamIndex);
          }
        },
        child: Text("rotate".tr(context)),
      ),
      appBar: AppBar(
        title: Text(widget.team.name),
        backgroundColor: AppColors.primaryColors,
      ),
      body: BlocListener<VolleyballTeamsCubit, VolleyballTeamsState>(
        listener: (context, state) {
          if (state is VolleyballTeamsLoaded && teamIndex != -1) {
            setState(() {
              displayedTeam = state.teams[teamIndex];
            });
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
            child: GridView.count(
              key: ValueKey(displayedTeam.players.map((p) => p.name).join(',')),
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              physics: const NeverScrollableScrollPhysics(),
              children: _buildPlayerTiles(displayedTeam, widget.teamNumber),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPlayerTiles(TeamModel team, int teamNumber) {
    final originalPlayers = team.players.take(6).toList();

    final displayPlayers =
        teamNumber == 2 ? originalPlayers.reversed.toList() : originalPlayers;

    return displayPlayers.asMap().entries.map((entry) {
      final player = entry.value;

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
                  fontSize: fontSize.clamp(12, 24),
                  fontWeight: FontWeight.bold,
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
                    int currentTeamIndex = -1;
                    if (cubit.state is VolleyballTeamsLoaded) {
                      final teams =
                          (cubit.state as VolleyballTeamsLoaded).teams;
                      currentTeamIndex = teams.indexOf(team);
                    }
                    final currentIndex = team.players.indexOf(currentPlayer);
                    final subIndex = team.players.indexOf(sub);

                    if (currentTeamIndex != -1) {
                      cubit.swapPlayers(
                        currentTeamIndex,
                        currentIndex,
                        subIndex,
                      );
                    }
                    Navigator.pop(context);
                  },
                );
              }).toList(),
        );
      },
    );
  }
}
