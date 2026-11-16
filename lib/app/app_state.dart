import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppDesign { lightBlue, skyBlue, blueGray }

enum BattleTrayFormat {
  quick5(capacity: 5, label: 'QUICK 5'),
  standard8(capacity: 8, label: 'STANDARD 8'),
  full12(capacity: 12, label: 'FULL 12');

  const BattleTrayFormat({required this.capacity, required this.label});
  final int capacity;
  final String label;
}

enum CourtDesign {
  classicDark,
  earthTones,
  mysticPurple,
  oceanBreeze,
  natureGreen,
  goldBlack,
  minimalLight,
  sunsetWarm,
  iceStone,
  bloodIron,
}

class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.primary,
    required this.ink,
    required this.muted,
    required this.border,
  });
  final Color background, surface, primary, ink, muted, border;
}

AppPalette paletteFor(AppDesign design) {
  switch (design) {
    case AppDesign.lightBlue:
      return const AppPalette(
        background: Color(0xFF050A0D), surface: Color(0xFF091217),
        primary: Color(0xFFC58A3A), ink: Color(0xFFF1E3C7),
        muted: Color(0xFFA89678), border: Color(0xFF63451F),
      );
    case AppDesign.skyBlue:
      return const AppPalette(
        background: Color(0xFF050A0D), surface: Color(0xFF091217),
        primary: Color(0xFFC58A3A), ink: Color(0xFFF1E3C7),
        muted: Color(0xFFA89678), border: Color(0xFF63451F),
      );
    case AppDesign.blueGray:
      return const AppPalette(
        background: Color(0xFF050A0D), surface: Color(0xFF091217),
        primary: Color(0xFFC58A3A), ink: Color(0xFFF1E3C7),
        muted: Color(0xFFA89678), border: Color(0xFF63451F),
      );
  }
}

class AppState extends ChangeNotifier {
  static const _textScaleKey='pisonet.accessibility.text_scale';
  static const _reduceMotionKey='pisonet.accessibility.reduce_motion';
  static const _highContrastKey='pisonet.accessibility.high_contrast';
  static const _colorVisionSupportKey='pisonet.accessibility.color_vision_support';
  static const _battleTrayFormatKey='pisonet.battle_tray.format';
  static const _battleTrayCoinsKey='pisonet.battle_tray.coins';
  static const _battleTrayLoadoutsKey='pisonet.battle_tray.loadouts';

  AppDesign design = AppDesign.lightBlue;
  CourtDesign courtDesign = CourtDesign.classicDark;
  String equippedSummoningDevice = 'Angkol Sling Bag';
  double textScale=1;
  bool reduceMotion=false;
  bool highContrast=false;
  bool colorVisionSupport=true;
  BattleTrayFormat battleTrayFormat=BattleTrayFormat.full12;

  Future<void> loadAccessibility()async{
    try{
      final preferences=await SharedPreferences.getInstance();
      textScale=(preferences.getDouble(_textScaleKey)??textScale).clamp(1.0,1.5).toDouble();
      reduceMotion=preferences.getBool(_reduceMotionKey)??reduceMotion;
      highContrast=preferences.getBool(_highContrastKey)??highContrast;
      colorVisionSupport=preferences.getBool(_colorVisionSupportKey)??colorVisionSupport;
      notifyListeners();
    }catch(_){}
  }

  Future<void> loadBattleTray()async{
    try{
      final preferences=await SharedPreferences.getInstance();
      final formatName=preferences.getString(_battleTrayFormatKey);
      battleTrayFormat=BattleTrayFormat.values.firstWhere(
        (format)=>format.name==formatName,
        orElse:()=>BattleTrayFormat.full12,
      );
      final encodedLoadouts=preferences.getString(_battleTrayLoadoutsKey);
      if(encodedLoadouts!=null){
        final decoded=jsonDecode(encodedLoadouts);
        if(decoded is Map<String,dynamic>){
          for(final format in BattleTrayFormat.values){
            final encodedTray=decoded[format.name];
            if(encodedTray is Map<String,dynamic>){
              final restoredRaw=_validatedTrayMap(encodedTray);
          final restored=restoredRaw.isEmpty &&
                  format!=BattleTrayFormat.full12
              ? _defaultTrayForFormat(format)
              : restoredRaw;
              _trayByFormat[format]!
                ..clear()
                ..addAll(restored);
              _savedTrayByFormat[format]!
                ..clear()
                ..addAll(restored);
            }
          }
        }
      }else{
        // M3.0 migration: its single saved map belongs to its saved format.
        final encodedCoins=preferences.getString(_battleTrayCoinsKey);
        if(encodedCoins!=null){
          final decoded=jsonDecode(encodedCoins);
          if(decoded is Map<String,dynamic>){
            final restored=_validatedTrayMap(decoded);
            _trayByFormat[battleTrayFormat]!
              ..clear()
              ..addAll(restored);
            _savedTrayByFormat[battleTrayFormat]!
              ..clear()
              ..addAll(restored);
          }
        }
      }
      notifyListeners();
    }catch(_){}
  }

  Future<void> setTextScale(double value)async{
    textScale=value.clamp(1.0,1.5).toDouble();
    notifyListeners();
    try{await (await SharedPreferences.getInstance()).setDouble(_textScaleKey,textScale);}catch(_){}
  }

  Future<void> setReduceMotion(bool value)async{
    reduceMotion=value;
    notifyListeners();
    try{await (await SharedPreferences.getInstance()).setBool(_reduceMotionKey,value);}catch(_){}
  }

  Future<void> setHighContrast(bool value)async{
    highContrast=value;
    notifyListeners();
    try{await (await SharedPreferences.getInstance()).setBool(_highContrastKey,value);}catch(_){}
  }

  Future<void> setColorVisionSupport(bool value)async{
    colorVisionSupport=value;
    notifyListeners();
    try{await (await SharedPreferences.getInstance()).setBool(_colorVisionSupportKey,value);}catch(_){}
  }

  Future<void> resetAccessibility()async{
    textScale=1;
    reduceMotion=false;
    highContrast=false;
    colorVisionSupport=true;
    notifyListeners();
    try{
      final preferences=await SharedPreferences.getInstance();
      await preferences.setDouble(_textScaleKey,textScale);
      await preferences.setBool(_reduceMotionKey,reduceMotion);
      await preferences.setBool(_highContrastKey,highContrast);
      await preferences.setBool(_colorVisionSupportKey,colorVisionSupport);
    }catch(_){}
  }

  static const int trayCapacity = 12;
  static const int duplicateLimit = 2;

  Map<String,int> _validatedTrayMap(Map<String,dynamic> source){
    final restored=<String,int>{};
    for(final entry in source.entries){
      final quantity=entry.value;
      if(quantity is int && quantity>0 && quantity<=duplicateLimit && quantity<=ownedQty(entry.key)){
        restored[entry.key]=quantity;
      }
    }
    return restored;
  }

  final Map<String, int> inventory = {
    'being:aswang': 2,
    'being:duwende': 2,
    'being:tiyanak': 2,
    'being:kapre': 2,
    'being:manananggal': 2,
    'being:sirena': 2,
    'being:tikbalang': 2,
    'power:ipo_ipo': 2,
    'trap:snare_wire': 2,
    'trap:guardian_veil': 2,
  };

  // B2.60: deliberate 12/12 gameplay test roster with playable Tiyanak. Map insertion order is
  // also the Battle Tray carousel order: Beings -> Traps -> Guardian Veil.
  static const Map<String,int> _defaultFullTray={
    'being:aswang': 2,
    'being:duwende': 1,
    'being:tiyanak': 1,
    'being:sirena': 1,
    'being:manananggal': 1,
    'being:tikbalang': 1,
    'being:kapre': 1,
    'trap:snare_wire': 2,
    'power:ipo_ipo': 1,
    'trap:guardian_veil': 1,
  };

  static const Map<String,int> _defaultQuick5Tray=<String,int>{
    'being:aswang':2,
    'being:duwende':2,
    'being:sirena':1,
  };

  static const Map<String,int> _defaultStandard8Tray=<String,int>{
    'being:aswang':2,
    'being:duwende':2,
    'being:sirena':1,
    'being:manananggal':1,
    'being:tikbalang':1,
    'being:kapre':1,
  };

  static Map<String,int> _defaultTrayForFormat(BattleTrayFormat format)=>switch(format){
    BattleTrayFormat.quick5=>Map<String,int>.from(_defaultQuick5Tray),
    BattleTrayFormat.standard8=>Map<String,int>.from(_defaultStandard8Tray),
    BattleTrayFormat.full12=>Map<String,int>.from(_defaultFullTray),
  };
  final Map<BattleTrayFormat,Map<String,int>> _trayByFormat = {
    BattleTrayFormat.quick5:Map<String,int>.from(_defaultQuick5Tray),
    BattleTrayFormat.standard8:Map<String,int>.from(_defaultStandard8Tray),
    BattleTrayFormat.full12:Map<String,int>.from(_defaultFullTray),
  };
  final Map<BattleTrayFormat,Map<String,int>> _savedTrayByFormat = {
    BattleTrayFormat.quick5:Map<String,int>.from(_defaultQuick5Tray),
    BattleTrayFormat.standard8:Map<String,int>.from(_defaultStandard8Tray),
    BattleTrayFormat.full12:Map<String,int>.from(_defaultFullTray),
  };

  Map<String,int> get tray=>_trayByFormat[battleTrayFormat]!;
  Map<String,int> trayForFormat(BattleTrayFormat format)=>
      Map<String,int>.unmodifiable(_trayByFormat[format]!);
  Map<String,int> savedTrayForFormat(BattleTrayFormat format)=>
      Map<String,int>.unmodifiable(_savedTrayByFormat[format]!);

  bool isSavedTrayValid(BattleTrayFormat format){
    final saved=_savedTrayByFormat[format]!;
    final count=saved.values.fold(0,(sum,value)=>sum+value);
    return count==format.capacity &&
        saved.entries.any((entry)=>entry.key.startsWith('being:') && entry.value>0) &&
        saved.entries.every((entry)=>entry.value>0 &&
            entry.value<=duplicateLimit && entry.value<=ownedQty(entry.key)) &&
        equippedSummoningDevice.isNotEmpty;
  }

  int get trayCount => tray.values.fold(0, (sum, value) => sum + value);
  int get selectedTrayCapacity => battleTrayFormat.capacity;
  int get beingTrayCount => tray.entries
      .where((entry)=>entry.key.startsWith('being:'))
      .fold(0,(sum,entry)=>sum+entry.value);
  bool get hasBeingCoin => beingTrayCount>0;
  bool get collectionOwnershipVerified => tray.entries.every((entry)=>
      entry.value>0 && entry.value<=duplicateLimit && entry.value<=ownedQty(entry.key));
  bool get isActiveTrayComplete => trayCount==selectedTrayCapacity &&
      hasBeingCoin && collectionOwnershipVerified && equippedSummoningDevice.isNotEmpty;
  bool get isFullBattleTray => battleTrayFormat==BattleTrayFormat.full12 &&
      trayCount==trayCapacity && hasBeingCoin && collectionOwnershipVerified;
  int trayQty(String key) => tray[key] ?? 0;
  int ownedQty(String key) => inventory[key] ?? 0;

  bool canAdd(String key, [int amount = 1]) =>
      trayCount + amount <= selectedTrayCapacity &&
      trayQty(key) + amount <= duplicateLimit &&
      trayQty(key) + amount <= ownedQty(key);

  void setBattleTrayFormat(BattleTrayFormat value){
    if(battleTrayFormat==value)return;
    battleTrayFormat=value;
    notifyListeners();
  }

  Future<bool> saveActiveBattleTray()async{
    if(!isActiveTrayComplete)return false;
    try{
      _savedTrayByFormat[battleTrayFormat]!
        ..clear()
        ..addAll(tray);
      final preferences=await SharedPreferences.getInstance();
      await preferences.setString(_battleTrayFormatKey,battleTrayFormat.name);
      await preferences.setString(_battleTrayLoadoutsKey,jsonEncode({
        for(final format in BattleTrayFormat.values)
          format.name:_savedTrayByFormat[format],
      }));
      await preferences.remove(_battleTrayCoinsKey);
      return true;
    }catch(_){
      return false;
    }
  }

  void add(String key, [int amount = 1]) {
    if (!canAdd(key, amount)) return;
    tray[key] = trayQty(key) + amount;
    notifyListeners();
  }

  void remove(String key, [int amount = 1]) {
    final next = (trayQty(key) - amount).clamp(0, duplicateLimit);
    if (next == 0) {
      tray.remove(key);
    } else {
      tray[key] = next;
    }
    notifyListeners();
  }

  void setDesign(AppDesign value) {
    design = value;
    notifyListeners();
  }

  void setCourtDesign(CourtDesign value) {
    courtDesign = value;
    notifyListeners();
  }

  void equipSummoningDevice(String value) {
    equippedSummoningDevice = value;
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}
