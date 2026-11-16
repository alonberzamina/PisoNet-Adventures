import 'package:audioplayers/audioplayers.dart';
import 'app_audio_preferences.dart';

class MainThemeAudio {
  MainThemeAudio._();
  static final MainThemeAudio instance = MainThemeAudio._();

  final AudioPlayer _player = AudioPlayer();
  static double get musicVolume => AppAudioPreferences.musicVolume;
  static bool get musicMuted => AppAudioPreferences.musicMuted;
  bool _started = false;
  bool _yieldedToBattle = false;

  double get currentVolume => musicMuted ? 0 : musicVolume;

  Future<void> start() async {
    if (_started || _yieldedToBattle) return;
    _started = true;
    try {
      final context = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
      await _player.setAudioContext(context);
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('audio/Dula_ta_Suroy_ta_opening.mp3'), volume: currentVolume);
    } catch (_) {
      _started = false;
    }
  }

  Future<void> pause() async {
    if (_started) await _player.pause();
  }

  Future<void> resume() async {
    if (_yieldedToBattle) return;
    if (_started) {
      await _player.resume();
    } else {
      await start();
    }
  }

  Future<void> yieldToBattle() async {
    _yieldedToBattle = true;
    if (_started) await _player.pause();
  }

  Future<void> returnFromBattle() async {
    _yieldedToBattle = false;
    await resume();
  }

  Future<void> setVolume(double value) async {
    await AppAudioPreferences.setMusicVolume(value);
    await _player.setVolume(currentVolume);
  }

  Future<void> toggleMute()async{
    await AppAudioPreferences.toggleMusicMute();
    await _player.setVolume(currentVolume);
  }

  Future<void> dispose() => _player.dispose();
}
