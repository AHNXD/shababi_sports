import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart'; // لاستيراد Clipboard
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/features/volleyball/data/models/team-model.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/start_match_screen.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/widgets/add_player_dialog.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/widgets/add_team_dialog.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/widgets/volleyball_team_card.dart';

class VolleyBallScreen extends StatelessWidget {
  static const String routeName = "/volleyball";

  const VolleyBallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, StartMatchScreen.routeName);
        },
        child: Icon(Icons.stadium),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primaryColors,
        title: Text(
          "volleyball".tr(context),
          style: const TextStyle(fontFamily: "cocon-next-arabic"),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add),
            onPressed:
                () => showDialog(
                  context: context,
                  builder: (_) => AddTeamDialog(),
                ),
          ),
          BlocBuilder<VolleyballTeamsCubit, VolleyballTeamsState>(
            builder: (context, state) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                color: AppColors.primaryColors,
                onSelected: (value) async {
                  if (value == 'export') {
                    if (state is VolleyballTeamsLoaded) {
                      final jsonString = json.encode(
                        state.teams.map((t) => t.toJson()).toList(),
                      );
                      await Clipboard.setData(ClipboardData(text: jsonString));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('export_copied'.tr(context))),
                      );
                    }
                  } else if (value == 'import') {
                    final importResult = await showDialog<String>(
                      context: context,
                      builder: (_) => _ImportTeamsDialog(),
                    );
                    if (importResult != null && importResult.isNotEmpty) {
                      try {
                        final List<dynamic> decoded = json.decode(importResult);
                        final importedTeams =
                            decoded
                                .map((teamJson) => TeamModel.fromJson(teamJson))
                                .toList();
                        context.read<VolleyballTeamsCubit>().importTeams(
                          importedTeams,
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('invalid_json'.tr(context))),
                        );
                      }
                    }
                  }
                },
                itemBuilder:
                    (BuildContext context) => [
                      PopupMenuItem(
                        value: 'export',
                        child: Text(
                          'export'.tr(context),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'import',
                        child: Text(
                          'import'.tr(context),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<VolleyballTeamsCubit, VolleyballTeamsState>(
        builder: (context, state) {
          if (state is! VolleyballTeamsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final teams = state.teams;
          double cardWidth = MediaQuery.of(context).size.width / 2 - 16;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(teams.length, (teamIndex) {
                TeamModel team = teams[teamIndex];
                return TeamCard(
                  team: team,
                  teamIndex: teamIndex,
                  cardWidth: cardWidth,
                  onAddPlayer:
                      () => showDialog(
                        context: context,
                        builder:
                            (dialogContext) => Builder(
                              builder:
                                  (innerContext) =>
                                      AddPlayerDialog(teamIndex: teamIndex),
                            ),
                      ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}

// Dialog لاستيراد الفرق (Paste JSON)
class _ImportTeamsDialog extends StatefulWidget {
  @override
  State<_ImportTeamsDialog> createState() => _ImportTeamsDialogState();
}

class _ImportTeamsDialogState extends State<_ImportTeamsDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('import'.tr(context)),
      content: TextField(
        controller: _controller,
        maxLines: 10,
        decoration: InputDecoration(
          hintText: 'paste_json_here'.tr(context),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('cancel'.tr(context)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, _controller.text.trim());
          },
          child: Text('import'.tr(context)),
        ),
      ],
    );
  }
}
