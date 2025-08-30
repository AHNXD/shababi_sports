import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';

class AddTeamDialog extends StatelessWidget {
  const AddTeamDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return AlertDialog(
      title: Text("add_team".tr(context)),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: "team_name".tr(context)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("cancel".tr(context)),
        ),
        ElevatedButton(
          onPressed: () {
            context.read<VolleyballTeamsCubit>().addTeam(controller.text);
            Navigator.pop(context);
          },
          child: Text("add".tr(context)),
        ),
      ],
    );
  }
}
