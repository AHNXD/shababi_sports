part of 'scoreboard_cubit.dart';

class ScoreboardState extends Equatable {
  final int teamAScore;
  final int teamBScore;
  final String teamAName;
  final String teamBName;
  final int currentQuarter;
  final int teamAFouls;
  final int teamBFouls;
  final bool isBreakTime;
  final String breakMessage;
  final Duration mainTime;
  final Duration shotClockTime;
  final Duration intervalDuration;
  final Duration halftimeDuration;
  final bool isMainTimerRunning;
  final bool isShotClockTimerRunning;

  const ScoreboardState({
    required this.teamAScore,
    required this.teamBScore,
    required this.teamAName,
    required this.teamBName,
    required this.currentQuarter,
    required this.teamAFouls,
    required this.teamBFouls,
    required this.isBreakTime,
    required this.breakMessage,
    required this.mainTime,
    required this.shotClockTime,
    required this.intervalDuration,
    required this.halftimeDuration,
    required this.isMainTimerRunning,
    required this.isShotClockTimerRunning,
  });

  factory ScoreboardState.initial() {
    return const ScoreboardState(
      teamAScore: 0,
      teamBScore: 0,
      teamAName: 'TEAM A',
      teamBName: 'TEAM B',
      currentQuarter: 1,
      teamAFouls: 0,
      teamBFouls: 0,
      isBreakTime: false,
      breakMessage: "",
      mainTime: Duration(minutes: 12),
      shotClockTime: Duration(seconds: 24),
      intervalDuration: Duration(minutes: 2),
      halftimeDuration: Duration(minutes: 10),
      isMainTimerRunning: false,
      isShotClockTimerRunning: false,
    );
  }

  @override
  List<Object> get props => [
    teamAScore,
    teamBScore,
    teamAName,
    teamBName,
    currentQuarter,
    teamAFouls,
    teamBFouls,
    isBreakTime,
    breakMessage,
    mainTime,
    shotClockTime,
    intervalDuration,
    halftimeDuration,
    isMainTimerRunning,
    isShotClockTimerRunning,
  ];

  ScoreboardState copyWith({
    int? teamAScore,
    int? teamBScore,
    String? teamAName,
    String? teamBName,
    int? currentQuarter,
    int? teamAFouls,
    int? teamBFouls,
    bool? isBreakTime,
    String? breakMessage,
    Duration? mainTime,
    Duration? shotClockTime,
    Duration? intervalDuration,
    Duration? halftimeDuration,
    bool? isMainTimerRunning,
    bool? isShotClockTimerRunning,
  }) {
    return ScoreboardState(
      teamAScore: teamAScore ?? this.teamAScore,
      teamBScore: teamBScore ?? this.teamBScore,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      currentQuarter: currentQuarter ?? this.currentQuarter,
      teamAFouls: teamAFouls ?? this.teamAFouls,
      teamBFouls: teamBFouls ?? this.teamBFouls,
      isBreakTime: isBreakTime ?? this.isBreakTime,
      breakMessage: breakMessage ?? this.breakMessage,
      mainTime: mainTime ?? this.mainTime,
      shotClockTime: shotClockTime ?? this.shotClockTime,
      intervalDuration: intervalDuration ?? this.intervalDuration,
      halftimeDuration: halftimeDuration ?? this.halftimeDuration,
      isMainTimerRunning: isMainTimerRunning ?? this.isMainTimerRunning,
      isShotClockTimerRunning:
          isShotClockTimerRunning ?? this.isShotClockTimerRunning,
    );
  }
}
