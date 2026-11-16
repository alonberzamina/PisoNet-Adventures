import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/main_theme_audio.dart';
import '../../../app/ui_sfx.dart';
import '../../../app/app_audio_preferences.dart';
import '../../../app/app_state.dart';
import '../../../app/pisonet_ui_architecture.dart';
import 'approved_screens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double music = MainThemeAudio.musicVolume;
  double sfx = UiSfx.volume;
  bool haptics = true;
  bool wifiOnly = true;

  @override
  void initState(){
    super.initState();
    _refreshAudioPreferences();
  }

  Future<void> _refreshAudioPreferences()async{
    await AppAudioPreferences.load();
    if(!mounted)return;
    setState((){
      music=MainThemeAudio.musicVolume;
      sfx=UiSfx.volume;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const PisonetScreenHeader(title: 'SETTINGS', baybayin: 'ᜆᜃ᜔ᜇ'),
        body: MythicBackdrop(
          child: MythicPageBody(
            maxWidth: 1120,
            child: LayoutBuilder(builder: (context, c) {
                final landscape = MediaQuery.orientationOf(context) == Orientation.landscape && c.maxWidth >= 760;
                final nav = _settingsNavigation(context);
                final audio = _audioPanel();
                return landscape
                    ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 300, child: nav), const SizedBox(width: 14), Expanded(child: audio)])
                    : Column(children: [audio, const SizedBox(height: 16), nav]);
              }),
          ),
        ),
      );

  Widget _audioPanel() => OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _section('AUDIO'),
              MythicSlider(label: 'MUSIC', icon: Icons.music_note, value: music, onChanged: (v) {
                setState(() => music = v);
                MainThemeAudio.instance.setVolume(v);
              }),
              MythicSlider(label: 'SFX', icon: Icons.volume_up_outlined, value: sfx, onChanged: (v) {
                setState(() => sfx = v);
                UiSfx.instance.setVolume(v);
              }),
              MythicToggle(label: 'HAPTIC FEEDBACK', subtitle: 'Mechanical confirmation for supported actions', value: haptics, onChanged: (v) => setState(() => haptics = v)),
              const SizedBox(height: 8),
              PisonetOrnateButton(label: 'TEST AUDIO', icon: Icons.play_circle_outline, onPressed: () => UiSfx.instance.confirm()),
            ]));

  Widget _settingsNavigation(BuildContext context) => OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _section('PREFERENCES'),
            MythicMenuTile(icon: Icons.sports_esports, title: 'GAMEPLAY', subtitle: 'LARO', onTap: () => openPage(context, const PreferenceScreen(title: 'GAMEPLAY', baybayin: 'ᜎᜇᜓ', rows: ['TURN CONFIRMATIONS', 'COMBAT FEEDBACK', 'CAMERA FOLLOW']))),
            MythicMenuTile(icon: Icons.accessibility_new, title: 'ACCESSIBILITY', subtitle: 'AKSES', onTap: () => openPage(context, const AccessibilitySettingsScreen())),
            MythicMenuTile(icon: Icons.gamepad_outlined, title: 'CONTROLS', subtitle: 'KONTROL', onTap: () => openPage(context, const ControlsReferenceScreen())),
            MythicMenuTile(icon: Icons.language, title: 'LANGUAGE & DATA', subtitle: 'WIKA', onTap: () => openPage(context, LanguageDataScreen(wifiOnly: wifiOnly, onWifiOnly: (v) => setState(() => wifiOnly = v)))),
            MythicMenuTile(icon: Icons.help_outline, title: 'ABOUT & SUPPORT', subtitle: 'TULONG', onTap: () => openPage(context, const AboutSupportScreen())),
          ]));

  Widget _section(String label) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(label, style: const TextStyle(color: MythicColors.brassBright, fontWeight: FontWeight.w800, letterSpacing: 1.2)));
}

class AccessibilitySettingsScreen extends StatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  State<AccessibilitySettingsScreen> createState() => _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState extends State<AccessibilitySettingsScreen> {
  @override
  Widget build(BuildContext context){
    final state=AppStateScope.of(context);
    return Scaffold(
        appBar: const PisonetScreenHeader(title: 'ACCESSIBILITY', baybayin: 'ᜀᜃ᜔ᜐᜒᜐ᜔'),
        body: MythicBackdrop(
          child: MythicPageBody(
            maxWidth: 880,
            child: OrnateFrame(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(
                  header:true,
                  child:Row(children: [
                  const Icon(Icons.text_fields, color: MythicColors.brassBright),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('TEXT SCALE', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright))),
                  Text('${(state.textScale * 100).round()}%', style: const TextStyle(color: MythicColors.brassBright, fontWeight: FontWeight.w700)),
                ])),
                const Padding(
                  padding:EdgeInsets.only(top:6,bottom:4),
                  child:Text('Make words easier to read everywhere in the app.',style:TextStyle(color:MythicColors.muted)),
                ),
                Semantics(
                  label:'Text scale',
                  value:'${(state.textScale * 100).round()} percent',
                  child:Slider(
                    value:state.textScale,
                    min:1,
                    max:1.5,
                    divisions:2,
                    label:'${(state.textScale * 100).round()}%',
                    onChanged:state.setTextScale,
                  ),
                ),
                const Divider(color: Color(0x536E532D)),
                MythicToggle(label:'REDUCE MOTION',subtitle:'Calms or skips non-essential movement and effects.',value:state.reduceMotion,onChanged:state.setReduceMotion),
                MythicToggle(label:'HIGH CONTRAST',subtitle:'Makes important words and controls stand out more.',value:state.highContrast,onChanged:state.setHighContrast),
                MythicToggle(label:'COLOR-VISION SUPPORT',subtitle:'Keeps icons and labels beside important color cues.',value:state.colorVisionSupport,onChanged:state.setColorVisionSupport),
                const SizedBox(height:12),
                PisonetOrnateButton(label:'RESET TO DEFAULTS',icon:Icons.restart_alt,onPressed:state.resetAccessibility),
              ]),
            ),
          ),
        ),
      );
  }
}

class ControlsReferenceScreen extends StatelessWidget {
  const ControlsReferenceScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        appBar: PisonetScreenHeader(title: 'CONTROLS', baybayin: 'ᜃᜓᜈ᜔ᜆ᜔ᜇᜓᜎ᜔'),
        body: MythicBackdrop(
          child: MythicPageBody(
            maxWidth: 880,
            child: OrnateFrame(
              child: Column(children: [
                _ControlInstruction(icon: Icons.touch_app_outlined, title: 'TAP', detail: 'FOCUS OR SELECT'),
                _ControlInstruction(icon: Icons.pan_tool_alt_outlined, title: 'HOLD', detail: 'OPEN ACTION RING'),
                _ControlInstruction(icon: Icons.swipe_outlined, title: 'SWIPE', detail: 'MOVE THROUGH CAROUSEL'),
                _ControlInstruction(icon: Icons.zoom_in_map_outlined, title: 'PINCH', detail: 'ZOOM SUPPORTED VIEWS', showDivider: false),
              ]),
            ),
          ),
        ),
      );
}

class _ControlInstruction extends StatelessWidget {
  const _ControlInstruction({required this.icon, required this.title, required this.detail, this.showDivider = true});
  final IconData icon;
  final String title;
  final String detail;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(children: [
            Icon(icon, color: MythicColors.brassBright, size: 28),
            const SizedBox(width: 16),
            SizedBox(width: 76, child: Text(title, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            Expanded(child: Text(detail, style: const TextStyle(color: MythicColors.muted, letterSpacing: .7))),
          ]),
        ),
        if (showDivider) const Divider(color: Color(0x536E532D), height: 1),
      ]);
}

class PreferenceScreen extends StatefulWidget {
  const PreferenceScreen({super.key, required this.title, required this.baybayin, required this.rows});
  final String title, baybayin;
  final List<String> rows;

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen> {
  late final List<bool> values = [for (final row in widget.rows) !row.startsWith('REDUCE')];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: PisonetScreenHeader(title: widget.title, baybayin: widget.baybayin),
        body: MythicBackdrop(child: MythicPageBody(child: OrnateFrame(child: Column(children: [
          for (var i = 0; i < widget.rows.length; i++)
            MythicToggle(label: widget.rows[i], value: values[i], onChanged: (next) => setState(() => values[i] = next)),
        ])))),
      );
}

class LanguageDataScreen extends StatelessWidget {
  const LanguageDataScreen({super.key, required this.wifiOnly, required this.onWifiOnly});
  final bool wifiOnly;
  final ValueChanged<bool> onWifiOnly;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const PisonetScreenHeader(title: 'LANGUAGE & DATA', baybayin: 'ᜏᜒᜃ'),
        body: MythicBackdrop(child: MythicPageBody(child: Column(children: [
          MythicMenuTile(icon: Icons.chat_bubble_outline, title: 'ENGLISH', subtitle: 'More languages can be added later', onTap: () {}),
          OrnateFrame(child: MythicToggle(label: 'DOWNLOAD OVER WI-FI ONLY', value: wifiOnly, onChanged: onWifiOnly)),
          const SizedBox(height: 10),
          MythicMenuTile(icon: Icons.download_for_offline_outlined, title: 'MANAGE DOWNLOADED CONTENT', onTap: () => openPage(context, const ManageDownloadsScreen())),
          const MythicPanel(child: Column(children: [ListTile(leading: Icon(Icons.cloud_done_outlined, color: MythicColors.success), title: Text('CLOUD SYNC'), trailing: Text('UP TO DATE')), ListTile(leading: Icon(Icons.storage_outlined), title: Text('LOCAL STORAGE'), trailing: Text('248 MB'))])),
        ]))),
      );
}

class AboutSupportScreen extends StatelessWidget {
  const AboutSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const PisonetScreenHeader(title: 'ABOUT & SUPPORT', baybayin: 'ᜆᜓᜎᜓᜅ᜔'),
        body: MythicBackdrop(child: MythicPageBody(child: Column(children: [
          MythicMenuTile(icon: Icons.support_agent, title: 'HELP CENTER', onTap: () {}),
          MythicMenuTile(icon: Icons.report_problem_outlined, title: 'REPORT A PROBLEM', onTap: () {}),
          MythicMenuTile(icon: Icons.email_outlined, title: 'CONTACT SUPPORT', onTap: () {}),
          MythicMenuTile(icon: Icons.description_outlined, title: 'TERMS OF SERVICE', onTap: () => openPage(context, const LegalReaderScreen(title: 'TERMS OF SERVICE'))),
          MythicMenuTile(icon: Icons.shield_outlined, title: 'PRIVACY POLICY', onTap: () => openPage(context, const LegalReaderScreen(title: 'PRIVACY POLICY'))),
          MythicMenuTile(icon: Icons.star_outline, title: 'CREDITS', onTap: () {}),
          MythicMenuTile(icon: Icons.account_balance_outlined, title: 'CULTURAL & RESEARCH ACKNOWLEDGEMENTS', subtitle: 'Includes The Aswang Project research collection', onTap: () {}),
          const MythicPanel(child: Row(children: [Icon(Icons.info_outline, color: MythicColors.brass), SizedBox(width: 12), Expanded(child: Text('VERSION B2.105.1')), Text('COPY DIAGNOSTIC INFO', style: TextStyle(color: MythicColors.brassBright))])),
        ]))),
      );
}

class ManageDownloadsScreen extends StatelessWidget {
  const ManageDownloadsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const PisonetScreenHeader(title: 'MANAGE DOWNLOADS', baybayin: 'ᜎᜋᜈ᜔'),
        body: MythicBackdrop(child: MythicPageBody(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('248 MB USED', style: TextStyle(color: MythicColors.brassBright, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const LinearProgressIndicator(value: .248, color: MythicColors.success, backgroundColor: Color(0xFF2A2926)),
          const SizedBox(height: 18),
          MythicMenuTile(icon: Icons.wb_sunny_outlined, title: 'SIQUIJOR', subtitle: 'DOWNLOADED', trailing: const Text('REMOVE', style: TextStyle(color: MythicColors.brassBright)), onTap: () => confirmAction(context, title: 'REMOVE SIQUIJOR DOWNLOAD?', message: 'Progress, ownership, and Battle Trays will remain.', confirm: 'REMOVE', destructive: true)),
          MythicMenuTile(icon: Icons.landscape_outlined, title: 'DAVAO', subtitle: 'AVAILABLE', trailing: const Text('DOWNLOAD', style: TextStyle(color: MythicColors.brassBright)), onTap: () {}),
          MythicMenuTile(icon: Icons.lock_outline, title: 'BIRINGAN', subtitle: 'LOCKED', enabled: false, onTap: () {}),
          MythicMenuTile(icon: Icons.grid_view_outlined, title: 'COURT ASSETS', subtitle: 'DOWNLOADED', onTap: () {}),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () {}, child: const Padding(padding: EdgeInsets.all(14), child: Text('CLEAR UNUSED FILES'))),
          const SizedBox(height: 10),
          const Text('Removing downloads does not delete progress, ownership, or Battle Trays.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted)),
        ]))),
      );
}
