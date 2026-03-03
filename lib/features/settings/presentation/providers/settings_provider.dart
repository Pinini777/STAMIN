import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stamin/core/services/retro_sound_service.dart';

const _kSoundKey = 'stamin_sound_enabled';
const _kStepGoalKey = 'stamin_step_goal';

/// Provider que controla si los sonidos retro están activos.
final soundEnabledProvider = NotifierProvider<SoundEnabledNotifier, bool>(
  SoundEnabledNotifier.new,
);

class SoundEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadState();
    return true;
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_kSoundKey) ?? true;
    RetroSoundService().isSoundEnabled = value;
    state = value;
  }

  Future<void> toggle() async {
    state = !state;
    RetroSoundService().isSoundEnabled = state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSoundKey, state);
  }
}

/// Provider que controla el objetivo de pasos de la app.
final stepGoalProvider = NotifierProvider<StepGoalNotifier, int>(
  StepGoalNotifier.new,
);

class StepGoalNotifier extends Notifier<int> {
  @override
  int build() {
    _loadState();
    return 6000;
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_kStepGoalKey) ?? 6000;
    state = value;
  }

  Future<void> setGoal(int goal) async {
    state = goal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStepGoalKey, state);
  }

  Future<void> incrementGoal(int amount) async {
    if (state + amount <= 50000) {
      await setGoal(state + amount);
    }
  }

  Future<void> decrementGoal(int amount) async {
    if (state - amount >= 1000) {
      await setGoal(state - amount);
    }
  }
}
