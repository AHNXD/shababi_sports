import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';

class AddPlayerDialog extends StatelessWidget {
  final int teamIndex;

  const AddPlayerDialog({super.key, required this.teamIndex});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return AlertDialog(
      title: Text("add_player".tr(context)),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: "player_name".tr(context)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("cancel".tr(context)),
        ),
        ElevatedButton(
          onPressed: () {
            context.read<VolleyballTeamsCubit>().addPlayer(
              teamIndex,
              controller.text,
            );
            Navigator.pop(context);
          },
          child: Text("add".tr(context)),
        ),
      ],
    );
  }
}
