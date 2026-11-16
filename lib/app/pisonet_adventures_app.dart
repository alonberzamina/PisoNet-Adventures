import 'package:flutter/material.dart';
import 'app_state.dart';
import 'mythic_ui.dart';
import 'main_theme_audio.dart';
import 'ui_sfx.dart';
import 'app_audio_preferences.dart';
import 'accessibility_text.dart';
import '../features/home/presentation/home_screen.dart';

class PisoNetAdventuresApp extends StatefulWidget {
  const PisoNetAdventuresApp({super.key});
  @override
  State<PisoNetAdventuresApp> createState() => _PisoNetAdventuresAppState();
}

class _PisoNetAdventuresAppState extends State<PisoNetAdventuresApp> with WidgetsBindingObserver {
  final AppState _state = AppState();
  final UiSfxNavigatorObserver _uiSfxObserver = UiSfxNavigatorObserver();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startAudio();
  }

  Future<void> _startAudio()async{
    await _state.loadAccessibility();
    await _state.loadBattleTray();
    await AppAudioPreferences.load();
    await MainThemeAudio.instance.start();
    if(mounted)setState((){});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      MainThemeAudio.instance.resume();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      MainThemeAudio.instance.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    MainThemeAudio.instance.dispose();
    UiSfx.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            title: 'PisoNet Adventures',
            debugShowCheckedModeBanner: false,
            theme: buildMythicTheme(highContrast:_state.highContrast),
            navigatorObservers: [_uiSfxObserver],
            builder:(context,child){
              final media=MediaQuery.of(context);
              final systemScale=media.textScaler.scale(16)/16;
              final readingScale=(systemScale*_state.textScale).clamp(1.0,1.5).toDouble();
              final interfaceScale=readingScale.clamp(1.0,1.25).toDouble();
              return AccessibilityScaleScope(
                readingScale:readingScale,
                interfaceScale:interfaceScale,
                tacticalScale:1.0,
                child:MediaQuery(
                  data:media.copyWith(
                  textScaler:TextScaler.linear(interfaceScale),
                  disableAnimations:media.disableAnimations||_state.reduceMotion,
                  highContrast:media.highContrast||_state.highContrast,
                ),
                child:child!,
                ),
              );
            },
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
