import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:multi_window/multi_window.dart';
import 'package:shababi_admin/features/basketball/presentation/views-models/cubit/scoreboard_cubit.dart';

class DisplayScreen extends StatefulWidget {
  const DisplayScreen({super.key});

  @override
  State<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends State<DisplayScreen> {
  ScoreboardState _state = ScoreboardState.initial();

  @override
  void initState() {
    super.initState();
    // Set up a handler to receive state updates from the control window
    // MultiWindow.setMethodHandler((call, fromWindowId) async {
    //   final stateMap = Map<String, dynamic>.from(jsonDecode(call.arguments));
    //   if (mounted) {
    //     setState(() {
    //       _state = ScoreboardState.fromJson(stateMap);
    //     });
    //   }
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildDisplayGameInfoSection(_state),
              const SizedBox(height: 15),
              _buildDisplayTimersSection(_state),
              if (_state.isBreakTime || _state.breakMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Text(
                    _state.breakMessage,
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.orangeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 15),
              Expanded(
                child: Row(
                  children: [
                    _buildDisplayTeamPanel(_state, 'A'),
                    const VerticalDivider(color: Colors.white54, thickness: 3),
                    _buildDisplayTeamPanel(_state, 'B'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET BUILDERS FOR DISPLAY SCREEN (READ-ONLY) ---

Widget _buildDisplayGameInfoSection(ScoreboardState state) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.grey[900],
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'QUARTER',
          style: TextStyle(fontSize: 32, color: Colors.white70),
        ),
        const SizedBox(width: 25),
        Text(
          state.currentQuarter.toString(),
          style: const TextStyle(
            fontSize: 50,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget _buildDisplayTimersSection(ScoreboardState state) {
  final String mainTimeStr =
      (state.mainTime.inMinutes.toString().padLeft(2, '0')) +
      ':' +
      (state.mainTime.inSeconds.remainder(60).toString().padLeft(2, '0'));

  return Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.grey[900],
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        const Text(
          'GAME CLOCK',
          style: TextStyle(fontSize: 28, color: Colors.white70),
        ),
        Text(
          mainTimeStr,
          style: const TextStyle(
            fontSize: 90,
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'SHOT CLOCK',
          style: TextStyle(fontSize: 28, color: Colors.white70),
        ),
        Text(
          state.shotClockTime.inSeconds.toString(),
          style: const TextStyle(
            fontSize: 90,
            color: Colors.yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget _buildDisplayTeamPanel(ScoreboardState state, String team) {
  final name = team == 'A' ? state.teamAName : state.teamBName;
  final score = team == 'A' ? state.teamAScore : state.teamBScore;
  final fouls = team == 'A' ? state.teamAFouls : state.teamBFouls;

  return Expanded(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 45,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          score.toString(),
          style: const TextStyle(
            fontSize: 150,
            fontWeight: FontWeight.bold,
            color: Colors.orangeAccent,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'FOULS: $fouls',
          style: const TextStyle(fontSize: 32, color: Colors.white),
        ),
      ],
    ),
  );
}
