import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_window/multi_window.dart';
import 'package:shababi_admin/features/basketball/presentation/views-models/cubit/scoreboard_cubit.dart';

class BasketballScreen extends StatefulWidget {
  static const String routeName = "/basketball";
  const BasketballScreen({super.key});

  @override
  State<BasketballScreen> createState() => _BasketballScreenState();
}

class _BasketballScreenState extends State<BasketballScreen> {
  late final AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // Method to play the buzzer sound
  void _playBuzzer() async {
    try {
      // Ensure you have an 'assets/audio/buzzer.mp3' file in your project
      await _audioPlayer.play(AssetSource('audio/buzzer.mp3'));
    } catch (e) {
      debugPrint("Could not play buzzer sound: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScoreboardCubit, ScoreboardState>(
      // Listen for when timers reach zero to play the buzzer
      listenWhen: (previous, current) {
        final mainClockFinished =
            previous.mainTime.inSeconds > 0 && current.mainTime.inSeconds == 0;
        final shotClockFinished =
            previous.shotClockTime.inSeconds > 0 &&
            current.shotClockTime.inSeconds == 0;
        return mainClockFinished || shotClockFinished;
      },
      listener: (context, state) {
        _playBuzzer();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text(
            'Basketball Scoreboard',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.grey[900],
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () => _showSettingsDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.monitor, color: Colors.white),
              onPressed: _openDisplayWindow,
            ),
          ],
        ),
        body: BlocBuilder<ScoreboardCubit, ScoreboardState>(
          builder: (context, state) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _buildGameInfoSection(context, state),
                    const SizedBox(height: 10),
                    _buildTimersSection(context, state),
                    if (state.isBreakTime || state.breakMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          state.breakMessage,
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.orangeAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTeamPanel(context, state, 'A'),
                          const VerticalDivider(
                            color: Colors.white54,
                            thickness: 2,
                          ),
                          _buildTeamPanel(context, state, 'B'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildGameControls(context, state),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // --- UI Helper and Dialog Methods ---

  Future<void> _openDisplayWindow() async {
    // This requires platform-specific setup for desktop.
    try {
      await MultiWindow.create(
        'display_window',
        size: const Size(800, 600),
        title: 'Basketball Live Display',
      );
    } catch (e) {
      debugPrint("MultiWindow feature is primarily for desktop: $e");
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  Future<void> _editTeamName(BuildContext context, String team) async {
    final cubit = context.read<ScoreboardCubit>();
    final nameController = TextEditingController(
      text: team == 'A' ? cubit.state.teamAName : cubit.state.teamBName,
    );

    return showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Edit Team Name',
              style: TextStyle(color: Colors.white),
            ),
            content: TextField(
              controller: nameController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
              TextButton(
                child: const Text('Set', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    cubit.editTeamName(team, nameController.text);
                  }
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          ),
    );
  }

  Future<void> _editTime(BuildContext context, bool isMainTimer) async {
    final cubit = context.read<ScoreboardCubit>();
    final timeController = TextEditingController();

    return showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: Text(
              'Edit ${isMainTimer ? "Main" : "Shot Clock"} Time',
              style: const TextStyle(color: Colors.white),
            ),
            content: TextField(
              controller: timeController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: isMainTimer ? "e.g., 0530 for 5:30" : "e.g., 24",
                hintStyle: const TextStyle(color: Colors.white70),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
              TextButton(
                child: const Text('Set', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  String input = timeController.text;
                  if (input.isNotEmpty) {
                    if (isMainTimer) {
                      int minutes = 0, seconds = 0;
                      if (input.length > 2) {
                        minutes =
                            int.tryParse(
                              input.substring(0, input.length - 2),
                            ) ??
                            0;
                        seconds =
                            int.tryParse(input.substring(input.length - 2)) ??
                            0;
                      } else {
                        seconds = int.tryParse(input) ?? 0;
                      }
                      if (seconds < 60) {
                        cubit.editMainTime(
                          Duration(minutes: minutes, seconds: seconds),
                        );
                      }
                    } else {
                      cubit.editShotClockTime(
                        Duration(seconds: int.tryParse(input) ?? 0),
                      );
                    }
                  }
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          ),
    );
  }

  Future<void> _showSettingsDialog(BuildContext context) async {
    final cubit = context.read<ScoreboardCubit>();
    final intervalController = TextEditingController(
      text: cubit.state.intervalDuration.inMinutes.toString(),
    );
    final halftimeController = TextEditingController(
      text: cubit.state.halftimeDuration.inMinutes.toString(),
    );

    return showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Settings',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: intervalController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Interval Time (minutes)',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: halftimeController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Halftime (minutes)',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () {
                  final newInterval =
                      int.tryParse(intervalController.text) ??
                      cubit.state.intervalDuration.inMinutes;
                  final newHalftime =
                      int.tryParse(halftimeController.text) ??
                      cubit.state.halftimeDuration.inMinutes;
                  cubit.updateSettings(
                    Duration(minutes: newInterval),
                    Duration(minutes: newHalftime),
                  );
                  Navigator.of(dialogContext).pop();
                },
                child: const Text(
                  'Save',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  // --- Widget Builders ---

  Widget _buildGameInfoSection(BuildContext context, ScoreboardState state) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'QUARTER',
            style: TextStyle(fontSize: 24, color: Colors.white70),
          ),
          const SizedBox(width: 20),
          Text(
            state.currentQuarter.toString(),
            style: const TextStyle(
              fontSize: 40,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimersSection(BuildContext context, ScoreboardState state) {
    final cubit = context.read<ScoreboardCubit>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _editTime(context, true),
            child: Column(
              children: [
                const Text(
                  'GAME CLOCK',
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
                Text(
                  _formatDuration(state.mainTime),
                  style: const TextStyle(
                    fontSize: 64,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _editTime(context, false),
            child: Column(
              children: [
                const Text(
                  'SHOT CLOCK',
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
                Text(
                  state.shotClockTime.inSeconds.toString(),
                  style: const TextStyle(
                    fontSize: 64,
                    color: Colors.yellow,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                state.isMainTimerRunning
                    ? cubit.stopMainTimer
                    : cubit.startMainTimer,
                state.isMainTimerRunning ? 'Stop Clock' : 'Start Clock',
                state.isMainTimerRunning ? Colors.red : Colors.green,
              ),
              _buildControlButton(
                state.isShotClockTimerRunning
                    ? cubit.stopShotClockTimer
                    : cubit.startShotClockTimer,
                state.isShotClockTimerRunning ? 'Stop Shot' : 'Start Shot',
                state.isShotClockTimerRunning
                    ? Colors.red[400]!
                    : Colors.green[400]!,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                () => cubit.setShotClock(24),
                '24s',
                Colors.indigo,
              ),
              _buildControlButton(
                () => cubit.setShotClock(14),
                '14s',
                Colors.indigo,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(VoidCallback onPressed, String text, Color color) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _buildTeamPanel(
    BuildContext context,
    ScoreboardState state,
    String team,
  ) {
    final cubit = context.read<ScoreboardCubit>();
    final name = team == 'A' ? state.teamAName : state.teamBName;
    final score = team == 'A' ? state.teamAScore : state.teamBScore;
    final fouls = team == 'A' ? state.teamAFouls : state.teamBFouls;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () => _editTeamName(context, team),
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            score.toString(),
            style: const TextStyle(
              fontSize: 100,
              fontWeight: FontWeight.bold,
              color: Colors.orangeAccent,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildScoreButton(() => cubit.changeScore(team, 3), "+3", true),
              _buildScoreButton(() => cubit.changeScore(team, 2), "+2", true),
              _buildScoreButton(() => cubit.changeScore(team, 1), "+1", true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildScoreButton(() => cubit.changeScore(team, -3), "-3", false),
              _buildScoreButton(() => cubit.changeScore(team, -2), "-2", false),
              _buildScoreButton(() => cubit.changeScore(team, -1), "-1", false),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'FOULS: $fouls',
                style: const TextStyle(fontSize: 24, color: Colors.white),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => cubit.decrementFoul(team),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[800],
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.remove, color: Colors.white),
              ),
              ElevatedButton(
                onPressed: () => cubit.incrementFoul(team),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildScoreButton(
    VoidCallback onPressed,
    String text,
    bool isPositive,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPositive ? Colors.green[600] : Colors.red[600],
        shape: const CircleBorder(),
        padding:
            isPositive ? const EdgeInsets.all(28) : const EdgeInsets.all(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isPositive ? 24 : 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildGameControls(BuildContext context, ScoreboardState state) {
    final cubit = context.read<ScoreboardCubit>();
    String buttonText = 'Next Quarter';
    if (state.isBreakTime) {
      if (state.currentQuarter < 4) {
        buttonText = 'Start Quarter ${state.currentQuarter + 1}';
      } else {
        buttonText = 'End Game';
      }
    } else if (state.currentQuarter == 4 && state.mainTime.inSeconds == 0) {
      buttonText = 'End Game';
    } else if (state.currentQuarter == 2) {
      buttonText = 'Start Halftime';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: cubit.handleNextPeriod,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 20),
            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          child: Text(buttonText, style: const TextStyle(color: Colors.white)),
        ),
        ElevatedButton.icon(
          onPressed: cubit.resetFullGame,
          icon: const Icon(Icons.refresh, color: Colors.white),
          label: const Text(
            'Reset Game',
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 20),
            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
