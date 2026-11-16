import 'package:audioplayers/audioplayers.dart';
import '../../../../app/main_theme_audio.dart';
import '../../../../app/app_audio_preferences.dart';

/// Presentation-only New Court audio. Gameplay never waits on audio.
class SiquijorBattleAudio {
  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _impact = AudioPlayer();
  bool _started = false;
  DateTime? _lastInvalidMoveAt;

  static double get musicVolume => AppAudioPreferences.musicVolume;
  static double get sfxVolume => AppAudioPreferences.sfxVolume;
  static bool get musicMuted => AppAudioPreferences.musicMuted;
  static bool get sfxMuted => AppAudioPreferences.sfxMuted;

  double get currentMusicVolume => musicMuted ? 0 : musicVolume;
  double get currentSfxVolume => sfxMuted ? 0 : sfxVolume;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await MainThemeAudio.instance.yieldToBattle();
    // B2.43 hotfix: music and SFX must mix instead of stealing audio focus
    // from each other on Android/iOS.
    final mixContext = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
    ).build();
    await _music.setAudioContext(mixContext);
    await _sfx.setAudioContext(mixContext);
    await _impact.setAudioContext(mixContext);
    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.play(
      AssetSource('audio/siquijor_battle_theme.mp3'),
      volume: currentMusicVolume,
    );
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    await _music.stop();
  }

  Future<void> setMusicVolume(double value) async {
    await MainThemeAudio.instance.setVolume(value);
    await _music.setVolume(currentMusicVolume);
  }

  Future<void> setSfxVolume(double value) async {
    await AppAudioPreferences.setSfxVolume(value);
  }

  Future<void> toggleMusicMute() async {
    await MainThemeAudio.instance.toggleMute();
    await _music.setVolume(currentMusicVolume);
  }

  Future<void> toggleSfxMute()=>AppAudioPreferences.toggleSfxMute();

  Future<void> duckMusic() => _music.setVolume(currentMusicVolume * .28);
  Future<void> restoreMusic() => _music.setVolume(currentMusicVolume);

  Future<void> _play(String file, {AudioPlayer? player, double gain = 1}) async {
    if (sfxMuted || sfxVolume <= .001) return;
    final p = player ?? _sfx;
    await p.stop();
    await p.play(
      AssetSource('audio/sfx/$file'),
      volume: (sfxVolume * gain).clamp(0.0, 1.0).toDouble(),
    );
  }

  Future<void> coinFocus() => _play('ui_click.wav', gain: .55);
  Future<void> actionRing() => _play('ui_click.wav', gain: .68);
  Future<void> summon() => _play('ui_click.wav', gain: .75);
  Future<void> move() => _play('ui_click.wav', gain: .42);
  Future<void> attack() => _play('heavy_strike.wav', gain: .66);
  Future<void> damage() => _play('damage.wav', player: _impact, gain: .80);
  Future<void> heartLoss() => _play('heart_loss.wav', player: _impact, gain: .95);
  Future<void> defeat() => _play('defeat.wav', player: _impact, gain: .95);
  Future<void> victory() => _play('victory.wav', player: _impact, gain: 1.0);

  /// Dedicated blocked-movement sound with anti-spam overlap protection.
  Future<void> invalidMove() async {
    final now = DateTime.now();
    if (_lastInvalidMoveAt != null &&
        now.difference(_lastInvalidMoveAt!) < const Duration(milliseconds: 170)) {
      return;
    }
    _lastInvalidMoveAt = now;
    await _play('invalid_move.wav', player: _impact, gain: .90);
  }

  Future<void> invalidAction() => _play('ui_click.wav', gain: .45);

  /// Reusable attack-family mapping. Impact damage is still a separate event.
  Future<void> attackById(String attackId) {
    if (attackId.contains('pounce')) return _play('pounce.wav', gain: .95);
    if (attackId.contains('claw') || attackId.contains('slash')) {
      return _play('claw.wav', gain: .95);
    }
    if (attackId.contains('water') || attackId.contains('song')) {
      return _play('water.wav', gain: .88);
    }
    if (attackId.contains('toss') || attackId.contains('lash') || attackId.contains('burst')) {
      return _play('projectile.wav', gain: .88);
    }
    return _play('heavy_strike.wav', gain: .88);
  }

  Future<void> trapDeploy() => _play('ui_click.wav', gain: .55);
  Future<void> trapTrigger() => _play('heart_loss.wav', gain: .70);

  Future<void> dispose() async {
    await Future.wait([_music.dispose(), _sfx.dispose(), _impact.dispose()]);
    await MainThemeAudio.instance.returnFromBattle();
  }
}
