import 'package:shared_preferences/shared_preferences.dart';

class AppAudioPreferences {
  const AppAudioPreferences._();

  static const _musicVolumeKey='pisonet.audio.music.volume';
  static const _sfxVolumeKey='pisonet.audio.sfx.volume';
  static const _musicMutedKey='pisonet.audio.music.muted';
  static const _sfxMutedKey='pisonet.audio.sfx.muted';

  static double musicVolume=.72;
  static double sfxVolume=.82;
  static bool musicMuted=false;
  static bool sfxMuted=false;

  static Future<void> load()async{
    try{
      final prefs=SharedPreferencesAsync();
      musicVolume=((await prefs.getDouble(_musicVolumeKey))??musicVolume).clamp(0.0,1.0).toDouble();
      sfxVolume=((await prefs.getDouble(_sfxVolumeKey))??sfxVolume).clamp(0.0,1.0).toDouble();
      musicMuted=(await prefs.getBool(_musicMutedKey))??musicMuted;
      sfxMuted=(await prefs.getBool(_sfxMutedKey))??sfxMuted;
    }catch(_){}
  }

  static Future<void> setMusicVolume(double value)async{
    musicVolume=value.clamp(0.0,1.0).toDouble();
    musicMuted=musicVolume<=.001;
    await _write(_musicVolumeKey,musicVolume,_musicMutedKey,musicMuted);
  }

  static Future<void> setSfxVolume(double value)async{
    sfxVolume=value.clamp(0.0,1.0).toDouble();
    sfxMuted=sfxVolume<=.001;
    await _write(_sfxVolumeKey,sfxVolume,_sfxMutedKey,sfxMuted);
  }

  static Future<void> toggleMusicMute()async{
    musicMuted=!musicMuted;
    await _writeBool(_musicMutedKey,musicMuted);
  }

  static Future<void> toggleSfxMute()async{
    sfxMuted=!sfxMuted;
    await _writeBool(_sfxMutedKey,sfxMuted);
  }

  static Future<void> _write(String volumeKey,double volume,String muteKey,bool muted)async{
    try{
      final prefs=SharedPreferencesAsync();
      await prefs.setDouble(volumeKey,volume);
      await prefs.setBool(muteKey,muted);
    }catch(_){}
  }

  static Future<void> _writeBool(String key,bool value)async{
    try{await SharedPreferencesAsync().setBool(key,value);}catch(_){}
  }
}
