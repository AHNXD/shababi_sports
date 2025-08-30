import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:multi_window/multi_window.dart';

class BasketballScreen extends StatefulWidget {
  static const String routeName = "/basketball";
  const BasketballScreen({super.key});

  @override
  State<BasketballScreen> createState() => _BasketballScreenState();
}

class _BasketballScreenState extends State<BasketballScreen> {
  // Audio player instance for the buzzer
  final _audioPlayer = AudioPlayer();

  // Team scores
  int _teamAScore = 0;
  int _teamBScore = 0;
  String _teamAName = 'TEAM A';
  String _teamBName = 'TEAM B';

  // Game state
  int _currentQuarter = 1;
  int _teamAFouls = 0;
  int _teamBFouls = 0;
  bool _isBreakTime = false;
  String _breakMessage = "";

  // Timers
  Timer? _mainTimer;
  Timer? _shotClockTimer;

  // Durations for the timers
  Duration _mainTime = const Duration(minutes: 12);
  Duration _shotClockTime = const Duration(seconds: 24);
  Duration _intervalDuration = const Duration(minutes: 2);
  Duration _halftimeDuration = const Duration(minutes: 10);

  // Timer running states
  bool _isMainTimerRunning = false;
  bool _isShotClockTimerRunning = false;

  @override
  void dispose() {
    // Dispose timers and audio player to prevent memory leaks
    _mainTimer?.cancel();
    _shotClockTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  // New method to play the buzzer sound
  void _playBuzzer() async {
    await _audioPlayer.play(AssetSource('audio/buzzer.mp3'));
  }

  // --- Score & Foul Manipulation Methods ---

  void _changeScore(String team, int points) {
    setState(() {
      if (team == 'A') {
        _teamAScore += points;
        if (_teamAScore < 0) _teamAScore = 0; // Prevent negative scores
      } else {
        _teamBScore += points;
        if (_teamBScore < 0) _teamBScore = 0;
      }
    });
  }

  void _incrementFoul(String team) {
    setState(() {
      if (team == 'A') {
        _teamAFouls++;
      } else {
        _teamBFouls++;
      }
    });
  }

  void _decrementFoul(String team) {
    setState(() {
      if (team == 'A') {
        if (_teamAFouls > 0) _teamAFouls--;
      } else {
        if (_teamBFouls > 0) _teamBFouls--;
      }
    });
  }

  // --- Timer Logic Methods ---

  void _startMainTimer() {
    if (_isMainTimerRunning || _mainTime.inSeconds == 0) return;
    setState(() {
      _isMainTimerRunning = true;
    });
    _mainTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_mainTime.inSeconds > 0) {
          _mainTime = _mainTime - const Duration(seconds: 1);
        } else {
          _stopMainTimer();
          _playBuzzer(); // Play buzzer when time runs out
          _handleNextPeriod(); // Automatically move to the next period
        }
      });
    });
  }

  void _stopMainTimer() {
    if (!_isMainTimerRunning) return;
    setState(() {
      _isMainTimerRunning = false;
    });
    _mainTimer?.cancel();
  }

  void _startShotClockTimer() {
    if (_isShotClockTimerRunning || _shotClockTime.inSeconds == 0) return;
    setState(() {
      _isShotClockTimerRunning = true;
    });
    _shotClockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_shotClockTime.inSeconds > 0) {
          _shotClockTime = _shotClockTime - const Duration(seconds: 1);
        } else {
          _stopShotClockTimer();
          _playBuzzer(); // Play buzzer when time runs out
        }
      });
    });
  }

  void _stopShotClockTimer() {
    if (!_isShotClockTimerRunning) return;
    setState(() {
      _isShotClockTimerRunning = false;
    });
    _shotClockTimer?.cancel();
  }

  void _setShotClock(int seconds) {
    _stopShotClockTimer();
    setState(() {
      _shotClockTime = Duration(seconds: seconds);
    });
  }

  // --- Game State Methods ---

  void _handleNextPeriod() {
    _stopMainTimer();
    _stopShotClockTimer();
    setState(() {
      if (_isBreakTime) {
        // If we are in a break, start the next quarter
        _isBreakTime = false;
        _breakMessage = "";
        _currentQuarter++;
        _mainTime = const Duration(minutes: 12);
        _shotClockTime = const Duration(seconds: 24);
        _teamAFouls = 0;
        _teamBFouls = 0;
      } else {
        // If the game is running, start a break period
        if (_currentQuarter < 4) {
          _isBreakTime = true;
          if (_currentQuarter == 2) {
            _mainTime = _halftimeDuration;
            _breakMessage = "HALFTIME";
          } else {
            _mainTime = _intervalDuration;
            _breakMessage = "INTERVAL";
          }
        } else {
          _breakMessage = "END OF GAME";
        }
      }
    });
  }

  void _resetFullGame() {
    _stopMainTimer();
    _stopShotClockTimer();
    setState(() {
      _teamAScore = 0;
      _teamBScore = 0;
      _teamAName = 'TEAM A';
      _teamBName = 'TEAM B';
      _currentQuarter = 1;
      _teamAFouls = 0;
      _teamBFouls = 0;
      _mainTime = const Duration(minutes: 12);
      _shotClockTime = const Duration(seconds: 24);
      _isBreakTime = false;
      _breakMessage = "";
    });
  }

  // --- UI Helper Methods ---

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  Future<void> _editTeamName(BuildContext context, String team) async {
    final nameController = TextEditingController(
      text: team == 'A' ? _teamAName : _teamBName,
    );

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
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
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Set', style: TextStyle(color: Colors.white)),
              onPressed: () {
                String newName = nameController.text;
                if (newName.isNotEmpty) {
                  setState(() {
                    if (team == 'A') {
                      _teamAName = newName.toUpperCase();
                    } else {
                      _teamBName = newName.toUpperCase();
                    }
                  });
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _editTime(BuildContext context, bool isMainTimer) async {
    final timeController = TextEditingController();
    if (isMainTimer) {
      _stopMainTimer();
    } else {
      _stopShotClockTimer();
    }

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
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
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Set', style: TextStyle(color: Colors.white)),
              onPressed: () {
                String input = timeController.text;
                if (input.isNotEmpty) {
                  if (isMainTimer) {
                    int minutes = 0;
                    int seconds = 0;
                    if (input.length > 2) {
                      minutes =
                          int.tryParse(input.substring(0, input.length - 2)) ??
                          0;
                      seconds =
                          int.tryParse(input.substring(input.length - 2)) ?? 0;
                    } else {
                      seconds = int.tryParse(input) ?? 0;
                    }
                    if (seconds < 60) {
                      setState(
                        () =>
                            _mainTime = Duration(
                              minutes: minutes,
                              seconds: seconds,
                            ),
                      );
                    }
                  } else {
                    setState(
                      () =>
                          _shotClockTime = Duration(
                            seconds: int.tryParse(input) ?? 0,
                          ),
                    );
                  }
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSettingsDialog() async {
    final intervalController = TextEditingController(
      text: _intervalDuration.inMinutes.toString(),
    );
    final halftimeController = TextEditingController(
      text: _halftimeDuration.inMinutes.toString(),
    );

    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Settings', style: TextStyle(color: Colors.white)),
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
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
              onPressed: () {
                final newInterval =
                    int.tryParse(intervalController.text) ??
                    _intervalDuration.inMinutes;
                final newHalftime =
                    int.tryParse(halftimeController.text) ??
                    _halftimeDuration.inMinutes;
                setState(() {
                  _intervalDuration = Duration(minutes: newInterval);
                  _halftimeDuration = Duration(minutes: newHalftime);
                });
                Navigator.of(context).pop();
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openDisplayWindow() async {
    await MultiWindow.create(
      'multi_window_mode',
      size: const Size(800, 600),
      title: 'Basketball Live Display',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            onPressed: _showSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.monitor, color: Colors.white),
            onPressed: _openDisplayWindow, // Add this button
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              _buildGameInfoSection(),
              const SizedBox(height: 10),
              _buildTimersSection(),
              if (_isBreakTime || _breakMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    _breakMessage,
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
                    _buildTeamPanel('A', _teamAName, _teamAScore, _teamAFouls),
                    const VerticalDivider(color: Colors.white54, thickness: 2),
                    _buildTeamPanel('B', _teamBName, _teamBScore, _teamBFouls),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _buildGameControls(),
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
            _currentQuarter.toString(),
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
          GestureDetector(
            onTap: () => _editTime(context, true),
            child: Column(
              children: [
                const Text(
                  'GAME CLOCK',
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
                Text(
                  _formatDuration(_mainTime),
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
          // Shot Clock
          GestureDetector(
            onTap: () => _editTime(context, false),
            child: Column(
              children: [
                const Text(
                  'SHOT CLOCK',
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
                Text(
                  _shotClockTime.inSeconds.toString(),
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
          // Timer Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                _isMainTimerRunning ? _stopMainTimer : _startMainTimer,
                _isMainTimerRunning ? 'Stop Clock' : 'Start Clock',
                _isMainTimerRunning ? Colors.red : Colors.green,
              ),
              _buildControlButton(
                _isShotClockTimerRunning
                    ? _stopShotClockTimer
                    : _startShotClockTimer,
                _isShotClockTimerRunning ? 'Stop Shot' : 'Start Shot',
                _isShotClockTimerRunning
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
                () => _setShotClock(24),
                '24s',
                Colors.indigo,
              ),
              _buildControlButton(
                () => _setShotClock(14),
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

  Widget _buildTeamPanel(String team, String name, int score, int fouls) {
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
          // Scoring buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildScoreButton(team, 3, true),
              _buildScoreButton(team, 2, true),
              _buildScoreButton(team, 1, true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildScoreButton(team, -3, false),
              _buildScoreButton(team, -2, false),
              _buildScoreButton(team, -1, false),
            ],
          ),
          const Spacer(),
          // Fouls Section
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'FOULS: $fouls',
                style: const TextStyle(fontSize: 24, color: Colors.white),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => _decrementFoul(team),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[800],
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.remove, color: Colors.white),
              ),
              ElevatedButton(
                onPressed: () => _incrementFoul(team),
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

  Widget _buildScoreButton(String team, int value, bool isPositive) {
    return ElevatedButton(
      onPressed: () => _changeScore(team, value),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPositive ? Colors.green[600] : Colors.red[600],
        shape: const CircleBorder(),
        padding:
            isPositive ? const EdgeInsets.all(28) : const EdgeInsets.all(20),
      ),
      child: Text(
        '${isPositive ? '+' : ''}$value',
        style: TextStyle(
          fontSize: isPositive ? 24 : 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildGameControls() {
    String buttonText = 'Next Quarter';
    if (_isBreakTime) {
      if (_currentQuarter < 4) {
        buttonText = 'Start Quarter ${_currentQuarter + 1}';
      } else {
        buttonText = 'End Game';
      }
    } else if (_currentQuarter == 4 && _mainTime.inSeconds == 0) {
      buttonText = 'End Game';
    } else if (_currentQuarter == 2) {
      buttonText = 'Start Halftime';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: _handleNextPeriod,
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
          onPressed: _resetFullGame,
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
