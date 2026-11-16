import 'package:flutter/material.dart';
import '../../../../app/pisonet_ui_architecture.dart';
import '../../../../app/mythic_ui.dart';

import '../../../../app/app_state.dart';
import '../../data/suroy_persistence_repository.dart';
import '../../domain/suroy_campaign_state.dart';
import '../data/suroy_tray_repository.dart';
import '../domain/suroy_tray_snapshot.dart';

class SuroyTrayEditorScreen extends StatefulWidget {
  const SuroyTrayEditorScreen({
    super.key,
    this.repository = const SuroyTrayRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyTrayRepository repository;
  final SuroyPersistenceRepository campaignRepository;

  @override
  State<SuroyTrayEditorScreen> createState() => _SuroyTrayEditorScreenState();
}

class _SuroyTrayEditorScreenState extends State<SuroyTrayEditorScreen> {
  static const List<(String, String)> _beingCoins = <(String, String)>[
    ('being:aswang', 'ASWANG'),
    ('being:duwende', 'DUWENDE'),
    ('being:kapre', 'KAPRE'),
    ('being:manananggal', 'MANANANGGAL'),
    ('being:sirena', 'SIRENA'),
    ('being:tikbalang', 'TIKBALANG'),
    ('being:tiyanak', 'TIYANAK'),
  ];

  SuroyTraySnapshot _draft = const SuroyTraySnapshot();
  SuroyCampaignState? _campaign;
  bool _loading = true;
  bool _saving = false;
  String? _feedback;

  bool get _canEdit => _campaign?.activeCheckpointId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tray = await widget.repository.load();
    final startup = await widget.campaignRepository.loadForStartup();
    if (!mounted) return;
    setState(() {
      _draft = tray;
      _campaign = startup.campaign;
      _loading = false;
    });
  }

  void _changeQuantity({
    required String key,
    required int owned,
    required int delta,
  }) {
    if (!_canEdit) return;

    final current = _draft.quantityFor(key);
    final next = (current + delta).clamp(0, owned);

    if (delta > 0 &&
        next > current &&
        _draft.totalCount >= SuroyTraySnapshot.capacity) {
      setState(() => _feedback = 'SUROY TRAY IS FULL');
      return;
    }

    setState(() {
      _draft = _draft.withQuantity(key, next);
      _feedback = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    final result = await widget.repository.saveAtCheckpoint(
      snapshot: _draft,
      campaign: _campaign,
    );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _feedback = switch (result.status) {
        SuroyTraySaveStatus.saved => 'SUROY TRAY SAVED',
        SuroyTraySaveStatus.checkpointRequired =>
          'REACH A SAFE CHECKPOINT BEFORE EDITING',
        SuroyTraySaveStatus.invalidTray => 'SUROY TRAY IS INVALID',
        SuroyTraySaveStatus.persistenceFailed =>
          'SUROY TRAY COULD NOT BE SAVED',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);

    return PisonetScreenScaffold(
      title: 'EDIT SUROY TRAY', baybayin: '',
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  OrnateFrame(
                    key: const Key('m36_checkpoint_status'),
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _canEdit
                          ? 'SAFE CHECKPOINT - TRAY EDITING AVAILABLE'
                          : 'TRAY LOCKED - REACH A SAFE CHECKPOINT',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: MythicColors.brassBright,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${_draft.totalCount} / ${SuroyTraySnapshot.capacity} COINS',
                    key: const Key('m36_suroy_tray_count'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Cinzel', 
                      color: MythicColors.brassBright,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'This is the Suroy Adventure Tray. It is separate from the Dula Battle Tray.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFB8B1A0)),
                  ),
                  const SizedBox(height: 18),
                  for (final coin in _beingCoins)
                    _SuroyTrayCoinRow(
                      key: Key('m36_coin_${coin.$1}'),
                      name: coin.$2,
                      owned: app.ownedQty(coin.$1),
                      selected: _draft.quantityFor(coin.$1),
                      enabled: _canEdit,
                      onMinus: () => _changeQuantity(
                        key: coin.$1,
                        owned: app.ownedQty(coin.$1),
                        delta: -1,
                      ),
                      onPlus: () => _changeQuantity(
                        key: coin.$1,
                        owned: app.ownedQty(coin.$1),
                        delta: 1,
                      ),
                    ),
                  if (_feedback != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      _feedback!,
                      key: const Key('m36_tray_feedback'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFFFD38A),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  PisonetOrnateButton(
 key: const Key('m36_save_suroy_tray'), onPressed: _canEdit && !_saving ? _save : null,
 primary: true, label: _saving ? 'SAVING...' : 'SAVE SUROY TRAY',
),
                ],
              ),
            ),
    );
  }
}

class _SuroyTrayCoinRow extends StatelessWidget {
  const _SuroyTrayCoinRow({
    super.key,
    required this.name,
    required this.owned,
    required this.selected,
    required this.enabled,
    required this.onMinus,
    required this.onPlus,
  });

  final String name;
  final int owned;
  final int selected;
  final bool enabled;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OrnateFrame(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: const TextStyle(
                      color: MythicColors.brassBright,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'OWNED $owned',
                    style: const TextStyle(
                      color: MythicColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('m36_minus_$name'),
              onPressed: enabled && selected > 0 ? onMinus : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 30,
              child: Text(
                '$selected',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MythicColors.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            IconButton(
              key: Key('m36_plus_$name'),
              onPressed: enabled && selected < owned ? onPlus : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ));
}
