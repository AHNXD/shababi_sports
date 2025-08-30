// basketball_display.dart
import 'package:flutter/material.dart';

class BasketballDisplay extends StatelessWidget {
  final int teamAScore;
  final int teamBScore;
  final String teamAName;
  final String teamBName;
  final int currentQuarter;
  final int teamAFouls;
  final int teamBFouls;
  final Duration mainTime;
  final Duration shotClockTime;
  final String breakMessage;

  const BasketballDisplay({
    super.key,
    required this.teamAScore,
    required this.teamBScore,
    required this.teamAName,
    required this.teamBName,
    required this.currentQuarter,
    required this.teamAFouls,
    required this.teamBFouls,
    required this.mainTime,
    required this.shotClockTime,
    required this.breakMessage,
  });

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Live Scoreboard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[900],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              _buildGameInfoSection(),
              const SizedBox(height: 10),
              _buildTimersSection(),
              if (breakMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    breakMessage,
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
                    _buildTeamPanel(teamAName, teamAScore, teamAFouls),
                    const VerticalDivider(color: Colors.white54, thickness: 2),
                    _buildTeamPanel(teamBName, teamBScore, teamBFouls),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameInfoSection() {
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
            currentQuarter.toString(),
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

  Widget _buildTimersSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Main Timer
          Column(
            children: [
              const Text(
                'GAME CLOCK',
                style: TextStyle(fontSize: 20, color: Colors.white70),
              ),
              Text(
                _formatDuration(mainTime),
                style: const TextStyle(
                  fontSize: 64,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Shot Clock
          Column(
            children: [
              const Text(
                'SHOT CLOCK',
                style: TextStyle(fontSize: 20, color: Colors.white70),
              ),
              Text(
                shotClockTime.inSeconds.toString(),
                style: const TextStyle(
                  fontSize: 64,
                  color: Colors.yellow,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamPanel(String name, int score, int fouls) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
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
          const Spacer(),
          // Fouls Section
          Text(
            'FOULS: $fouls',
            style: const TextStyle(fontSize: 24, color: Colors.white),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
