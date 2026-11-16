import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'app_audio_preferences.dart';

class UiSfx {
  UiSfx._();
  static final UiSfx instance = UiSfx._();

  final AudioPlayer _player = AudioPlayer();
  static double get volume => AppAudioPreferences.sfxVolume;
  static bool get muted => AppAudioPreferences.sfxMuted;
  DateTime? _lastPlayedAt;

  double get currentVolume => muted ? 0 : volume;

  Future<void> _play(String file, {double gain = 1}) async {
    if (muted || volume <= .001) return;
    final now = DateTime.now();
    if (_lastPlayedAt != null && now.difference(_lastPlayedAt!) < const Duration(milliseconds: 75)) return;
    _lastPlayedAt = now;
    try {
      await _player.stop();
      await _player.play(AssetSource('audio/sfx/$file'), volume: (currentVolume * gain).clamp(0.0, 1.0).toDouble());
    } catch (_) {}
  }

  Future<void> tap() => _play('ui_click.wav', gain: .52);
  Future<void> navigate() => _play('ui_click.wav', gain: .68);
  Future<void> back() => _play('ui_click.wav', gain: .42);
  Future<void> confirm() => _play('coin_flip.wav', gain: .48);
  Future<void> cancel() => _play('ui_click.wav', gain: .34);
  Future<void> invalid() => _play('invalid_move.wav', gain: .72);

  void setVolume(double value) {
    unawaited(AppAudioPreferences.setSfxVolume(value));
  }

  Future<void> dispose() => _player.dispose();
}

class UiSfxNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) UiSfx.instance.navigate();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => UiSfx.instance.back();
}
