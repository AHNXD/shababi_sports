import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'scoreboard_state.dart';

class ScoreboardCubit extends Cubit<ScoreboardState> {
  Timer? _mainTimer;
  Timer? _shotClockTimer;

  ScoreboardCubit() : super(ScoreboardState.initial());

  // --- Score & Foul Manipulation ---
  void changeScore(String team, int points) {
    if (team == 'A') {
      final newScore = state.teamAScore + points;
      emit(state.copyWith(teamAScore: newScore < 0 ? 0 : newScore));
    } else {
      final newScore = state.teamBScore + points;
      emit(state.copyWith(teamBScore: newScore < 0 ? 0 : newScore));
    }
  }

  void incrementFoul(String team) {
    if (team == 'A') {
      emit(state.copyWith(teamAFouls: state.teamAFouls + 1));
    } else {
      emit(state.copyWith(teamBFouls: state.teamBFouls + 1));
    }
  }

  void decrementFoul(String team) {
    if (team == 'A') {
      if (state.teamAFouls > 0) {
        emit(state.copyWith(teamAFouls: state.teamAFouls - 1));
      }
    } else {
      if (state.teamBFouls > 0) {
        emit(state.copyWith(teamBFouls: state.teamBFouls - 1));
      }
    }
  }

  // --- Name & Settings Updates ---
  void editTeamName(String team, String newName) {
    if (team == 'A') {
      emit(state.copyWith(teamAName: newName.toUpperCase()));
    } else {
      emit(state.copyWith(teamBName: newName.toUpperCase()));
    }
  }

  void updateSettings(Duration interval, Duration halftime) {
    emit(
      state.copyWith(intervalDuration: interval, halftimeDuration: halftime),
    );
  }

  // --- Timer Logic ---
  void startMainTimer() {
    if (state.isMainTimerRunning || state.mainTime.inSeconds == 0) return;
    emit(state.copyWith(isMainTimerRunning: true));
    _mainTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.mainTime.inSeconds > 0) {
        emit(
          state.copyWith(mainTime: state.mainTime - const Duration(seconds: 1)),
        );
      } else {
        stopMainTimer();
      }
    });
  }

  void stopMainTimer() {
    if (!state.isMainTimerRunning) return;
    _mainTimer?.cancel();
    emit(state.copyWith(isMainTimerRunning: false));
  }

  void startShotClockTimer() {
    if (state.isShotClockTimerRunning || state.shotClockTime.inSeconds == 0)
      return;
    emit(state.copyWith(isShotClockTimerRunning: true));
    _shotClockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.shotClockTime.inSeconds > 0) {
        emit(
          state.copyWith(
            shotClockTime: state.shotClockTime - const Duration(seconds: 1),
          ),
        );
      } else {
        stopShotClockTimer();
      }
    });
  }

  void stopShotClockTimer() {
    if (!state.isShotClockTimerRunning) return;
    _shotClockTimer?.cancel();
    emit(state.copyWith(isShotClockTimerRunning: false));
  }

  void setShotClock(int seconds) {
    stopShotClockTimer();
    emit(state.copyWith(shotClockTime: Duration(seconds: seconds)));
  }

  void editMainTime(Duration newTime) {
    stopMainTimer();
    emit(state.copyWith(mainTime: newTime));
  }

  void editShotClockTime(Duration newTime) {
    stopShotClockTimer();
    emit(state.copyWith(shotClockTime: newTime));
  }

  // --- Game State Logic ---
  void handleNextPeriod() {
    stopMainTimer();
    stopShotClockTimer();

    if (state.isBreakTime) {
      // End break, start next quarter
      emit(
        state.copyWith(
          isBreakTime: false,
          breakMessage: "",
          currentQuarter: state.currentQuarter + 1,
          mainTime: const Duration(minutes: 12),
          shotClockTime: const Duration(seconds: 24),
          teamAFouls: 0,
          teamBFouls: 0,
        ),
      );
    } else {
      // Start a break
      if (state.currentQuarter < 4) {
        if (state.currentQuarter == 2) {
          // Halftime
          emit(
            state.copyWith(
              isBreakTime: true,
              mainTime: state.halftimeDuration,
              breakMessage: "HALFTIME",
            ),
          );
        } else {
          // Regular interval
          emit(
            state.copyWith(
              isBreakTime: true,
              mainTime: state.intervalDuration,
              breakMessage: "INTERVAL",
            ),
          );
        }
      } else {
        // End of game
        emit(state.copyWith(breakMessage: "END OF GAME"));
      }
    }
  }

  void resetFullGame() {
    stopMainTimer();
    stopShotClockTimer();
    emit(ScoreboardState.initial());
  }

  @override
  Future<void> close() {
    _mainTimer?.cancel();
    _shotClockTimer?.cancel();
    return super.close();
  }
}
