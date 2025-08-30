import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/features/volleyball/data/models/team-model.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/one_team_screen.dart';

class TeamCard extends StatelessWidget {
  final TeamModel team;
  final int teamIndex;
  final double cardWidth;
  final VoidCallback onAddPlayer;

  const TeamCard({
    super.key,
    required this.team,
    required this.teamIndex,
    required this.cardWidth,
    required this.onAddPlayer,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cardWidth,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      team.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => TeamDetailScreen(
                                team: team,
                                teamNumber: 2, // ممكن تمرر رقم الفريق لو تحتاج
                              ),
                        ),
                      );
                    },
                    icon: Icon(Icons.play_arrow),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (team.players.isNotEmpty)
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children:
                      team.players
                          .asMap()
                          .entries
                          .map(
                            (entry) => GestureDetector(
                              onTap: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder:
                                      (_) => AlertDialog(
                                        title: Text(
                                          'confirm_delete_title'.tr(context),
                                        ),
                                        content: Text(
                                          '${"confirm_delete_body".tr(context)}" ${entry.value.name}" ?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () => Navigator.pop(
                                                  context,
                                                  false,
                                                ),
                                            child: Text('cancel'.tr(context)),
                                          ),
                                          ElevatedButton(
                                            onPressed:
                                                () => Navigator.pop(
                                                  context,
                                                  true,
                                                ),
                                            child: Text('confirm'.tr(context)),
                                          ),
                                        ],
                                      ),
                                );

                                if (confirm == true) {
                                  context
                                      .read<VolleyballTeamsCubit>()
                                      .deletePlayer(teamIndex, entry.key);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColors,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                alignment: Alignment.center,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final fontSize =
                                        constraints.maxWidth /
                                        (entry.value.name.length / 2);
                                    return Text(
                                      overflow: TextOverflow.ellipsis,

                                      entry.value.name,
                                      style: TextStyle(
                                        fontSize: fontSize.clamp(12, 24),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          )
                          .toList(),
                )
              else
                Text(
                  "no_players".tr(context),
                  style: TextStyle(color: Colors.grey),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed:
                        () => context.read<VolleyballTeamsCubit>().deleteTeam(
                          teamIndex,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.person_add),
                    onPressed: onAddPlayer,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
