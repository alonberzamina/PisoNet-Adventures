import '../core/models/being.dart';
import '../core/models/being_attack.dart';
import '../core/models/being_combat_profile.dart';
import 'prototype_beings.dart';

Being _being(String id) => prototypeBeings.firstWhere((b) => b.id == id);

final List<BeingCombatProfile> prototypeCombatProfiles = [
  BeingCombatProfile(
    being: _being('kapre'),
    role: CombatRole.tank,
    maxHp: 150,
    move: 1,
    attacks: const [
      BeingAttack(
        id: 'kapre_heavy_strike',
        name: 'Hampas',
        range: AttackRange.melee,
        area: AreaPattern.zone,
        effectType: AttackEffectType.damage,
        damage: 32,
        playerReach: true,
        description:
            'Hampas ng Sanga — deals 32 damage simultaneously to every enemy '
            'Being in a directional three-hex sweep: the selected adjacent '
            'hex and the two flank hexes connected to both it and Kapre. '
            'Allies are unaffected. At '
            'the opposing Court edge it can also remove 1 Heart from the ALN user.',
      ),
      BeingAttack(
        id: 'kapre_smoke_burst',
        name: 'Usok',
        range: AttackRange.range2,
        area: AreaPattern.zone,
        effectType: AttackEffectType.terrain,
        damage: 0,
        description:
            'Creates a complete 7-hex Usok cloud for 2 rounds. Enemy non-Kapre '
            'inside cannot use Range 1 or Range 2 attacks. One active Usok cloud '
            'per player; opposing clouds and Flash Flood may overlap.',
      ),
    ],
    balanceNote:
        '150 HP Move +1 tank/controller. Hampas ng Sanga is a selectable '
        'three-hex directional '
        '32-damage arc. Usok supplies owner-scoped ranged suppression. Nakaugat '
        'replaces generic affinity healing on Forest: +8 HP each new round and '
        'immunity to forced movement. All Kapre are immune to Usok.',
  ),
  BeingCombatProfile(
    being: _being('tiyanak'),
    role: CombatRole.controller,
    maxHp: 39,
    move: 1,
    attacks: const [
      BeingAttack(id: 'tiyanak_kagat', name: 'Kagat', range: AttackRange.melee, area: AreaPattern.single, effectType: AttackEffectType.damage, damage: 10),
      BeingAttack(id: 'tiyanak_tae_throw', name: 'Tae Throw', range: AttackRange.range1, area: AreaPattern.single, effectType: AttackEffectType.control, damage: 0, description: '0 damage. The affected Being cannot ATTACK during its next turn.'),
      BeingAttack(id: 'tiyanak_cry', name: 'Bakho', range: AttackRange.melee, area: AreaPattern.zone, effectType: AttackEffectType.buff, damage: 0, description: 'Unnatural weeping. Allied Beings may MOVE to any available legal hex in Tiyanak\'s current zone this turn.'),
    ],
    balanceNote: 'Fragile 39 HP Move +1 disruptor; Kagat 10 damage, Ally-Zone Movement, Tae Throw control, and Bakho team mobility.',
  ),
  BeingCombatProfile(
    being: _being('aswang'),
    role: CombatRole.bruiser,
    maxHp: 125,
    move: 2,
    attacks: const [
      BeingAttack(
        id: 'aswang_claw',
        name: 'Kalmot',
        range: AttackRange.melee,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 36,
        playerReach: true,
        description:
            'Kalmot ng Aswang — a savage close-range raking strike. Deals '
            '36 damage to one adjacent target with no additional status or '
            'forced movement. Amoy Dugo adds 8 damage against an already '
            'wounded enemy Being while Aswang occupies Village or Forest '
            'affinity.',
      ),
      BeingAttack(
        id: 'aswang_pounce',
        name: 'Tik-tik',
        range: AttackRange.range1,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 27,
        playerReach: true,
        description:
            'Tik-tik — Aswang releases its deceptive hunting call and follows '
            'it with a sudden strike against one target within Range 1. Deals '
            '27 damage. After a successful hit, Aswang restores 8 HP up to its '
            'maximum HP. Amoy Dugo adds 8 damage against an already wounded '
            'enemy Being while Aswang occupies Village or Forest affinity. '
            'It spends '
            'Aswang\'s ATTACK but leaves MOVE available.',
      ),
      BeingAttack(
        id: 'aswang_balat_kayo',
        name: 'Balat-Kayo',
        range: AttackRange.melee,
        area: AreaPattern.zone,
        effectType: AttackEffectType.buff,
        damage: 0,
        description:
            'Balat-Kayo — Aswang assumes the guise of a beautiful woman until '
            'the start of its next turn. It cannot voluntarily MOVE or ATTACK '
            'and cannot be selected by direct attacks or hostile targeted '
            'skills. AOE, traps, terrain, push, and pull still affect it. '
            'Flash Flood immediately reveals it. Used in Round R, blocked in '
            'R+1, and available again in R+2.',
      ),
    ],
    balanceNote:
        'Move +2 fast bruiser; Kalmot supplies heavy melee pressure while '
        'Tik-tik supplies a Range 1 strike, restores 8 HP on a successful hit, '
        'and preserves MOVE after the attack. Passive Amoy Dugo replaces '
        'generic affinity healing: on Village or Forest affinity, attacks '
        'against an already wounded enemy Being deal +8 damage; Players are '
        'excluded and dual affinity never doubles the bonus. Balat-Kayo is a '
        'stationary one-round disguise countered by Flash Flood.',
  ),
  BeingCombatProfile(
    being: _being('tikbalang'),
    role: CombatRole.controller,
    maxHp: 110,
    move: 2,
    attacks: const [
      BeingAttack(
        id: 'tikbalang_wild_kick',
        name: 'Sipa',
        range: AttackRange.melee,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 28,
        description:
            '28 damage. Pushes the enemy Being exactly one legal connected '
            'hex away. A blocked push still deals full damage. On Forest '
            'affinity, Ligaw na Landas adds 12 damage when the target was '
            'already under Paikot-ikot before Sipa.',
      ),
      BeingAttack(
        id: 'tikbalang_lost_trail',
        name: 'Ikot-Ikot',
        range: AttackRange.range1,
        area: AreaPattern.zone,
        effectType: AttackEffectType.control,
        damage: 0,
        description:
            '0 damage. Enemy Beings in the 7-hex area gain Paikot-ikot: '
            'their next MOVE goes to one random legal connected hex. They '
            'may still ATTACK or decline to MOVE. Used in Round R, Ikot-Ikot '
            'is available again in R+2.',
      ),
      BeingAttack(
        id: 'tikbalang_branch_throw',
        name: 'Hagis-Sanga',
        range: AttackRange.range2,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 20,
        description:
            'Hagis-Sanga — Tikbalang hurls the wooden branch in its hand at one '
            'enemy Being within Range 2 for 20 damage. The attack is single-target '
            'and causes no forced movement or additional status effect. The branch '
            'returns to Tikbalang after the strike.',
      ),
    ],
    balanceNote:
        'Move +2 controller. Sipa deals 28 melee damage and pushes one legal '
        'connected hex; on Forest, Ligaw na Landas raises Sipa to 40 damage '
        'against a Being already under Paikot-ikot. Ikot-Ikot applies '
        'temporary forced-direction movement control to enemies in a 7-hex '
        'area, deals 0 damage, and has a one-round cooldown.',
  ),
  BeingCombatProfile(
    being: _being('manananggal'),
    role: CombatRole.skirmisher,
    maxHp: 100,
    move: 3,
    attacks: const [
      BeingAttack(
        id: 'manananggal_talon_slash',
        name: 'Dagit',
        range: AttackRange.melee,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 31,
        playerReach: true,
        description:
            'Dagit — Manananggal Upper swoops into one adjacent target for '
            '31 damage. It may directly attack the Player from the opponent '
            'Home, subject to normal Home Guard rules.',
      ),
      BeingAttack(
        id: 'manananggal_viscera_lash',
        name: 'Hagupit',
        range: AttackRange.range1,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 25,
        description:
            'Hagupit ng Dila — Manananggal Upper lashes one enemy Being at '
            'Range 1 for 25 damage. It has no knockback and cannot directly '
            'attack the Player.',
      ),
      BeingAttack(
        id: 'manananggal_pagaspas',
        name: 'Pagaspas',
        range: AttackRange.melee,
        area: AreaPattern.zone,
        effectType: AttackEffectType.control,
        damage: 0,
        description:
            '0 damage. A self-centered wind burst affects Manananggal and '
            'all adjacent valid hexes. It disperses any overlapping Usok or '
            'Flash Flood completely and pushes enemy Beings one legal hex '
            'outward. Blocked enemies stay in place. Used in Round R, '
            'Pagaspas is available again in R+2.',
      ),
    ],
    balanceNote:
        'Split-body Move +3 skirmisher. Upper-only Dagit is 31 melee damage '
        'with Home-edge Player reach; Upper-only Hagupit is 25 Range 1 damage '
        'against Beings only. Pagaspas is a self-centered, '
        '0-damage wind counter with enemy knockback and a one-round cooldown.',
  ),
  BeingCombatProfile(
    being: _being('duwende'),
    role: CombatRole.support,
    maxHp: 105,
    move: 1,
    attacks: const [
      BeingAttack(
        id: 'duwende_stone_toss',
        name: 'Pitik-Bato',
        range: AttackRange.range1,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 16,
        description:
            'Pitik-Bato Mula sa Punso. Strike one enemy Being within Range 1 '
            'for 16 damage. Damage becomes 22 while Duwende stands on a '
            'Village- or Forest-affinity hex. Dual affinity does not stack. '
            'Cannot target a Player.',
      ),
      BeingAttack(
        id: 'duwende_earth_ripple',
        name: 'Punso',
        range: AttackRange.range1,
        area: AreaPattern.zone,
        effectType: AttackEffectType.control,
        damage: 0,
        description:
            'Galit ng Punso. Choose an in-range hex; that hex and two '
            'connected adjacent hexes affect enemy Beings for 0 damage. '
            'Affected enemies cannot MOVE during their next turn but may '
            'still attack. Court-edge footprints are clipped. Used in Round '
            'R, blocked in R+1, and available again in R+2.',
      ),
      BeingAttack(
        id: 'duwende_tabi_tabi_po',
        name: 'Tabi-Tabi Po',
        range: AttackRange.melee,
        area: AreaPattern.zone,
        effectType: AttackEffectType.buff,
        damage: 0,
        description:
            'Basbas ng Tabi-Tabi Po. Duwende and allied Beings on its six '
            'adjacent hexes receive an 8-damage shield against the next '
            'successful damaging attack. It never protects a Player, does '
            'not stack, and expires at the beginning of Duwende\'s owner\'s '
            'next turn. Used in Round R, blocked in R+1, and available again '
            'in R+2.',
      ),
    ],
    balanceNote:
        'Move +1 territorial support. Pitik-Bato deals 16 damage or 22 from '
        'Village/Forest; Punso denies enemy MOVE; Tabi-Tabi Po grants one '
        'non-stacking 8-damage Being shield. Both control/support actions use '
        'a two-round reuse cycle.',
  ),
  BeingCombatProfile(
    being: _being('sirena'),
    role: CombatRole.ranged,
    maxHp: 85,
    move: 1,
    attacks: const [
      BeingAttack(
        id: 'sirena_claw',
        name: 'Buntot-Hampas',
        range: AttackRange.melee,
        area: AreaPattern.single,
        effectType: AttackEffectType.damage,
        damage: 28,
        description:
            'Sirena twists low and strikes one adjacent Being with a heavy '
            'sweep of her tail. A direct 28-damage melee attack with no '
            'knockback or additional status effect.',
      ),
      BeingAttack(
        id: 'sirena_water_lash',
        name: 'Flash Flood',
        range: AttackRange.range1,
        area: AreaPattern.zone,
        effectType: AttackEffectType.terrain,
        damage: 0,
        description:
            'Floods the target hex and its six adjacent hexes. The affected '
            'hexes gain Water affinity for 2 rounds. One active Flash Flood '
            'per Sirena.',
      ),
      BeingAttack(
        id: 'sirena_luring_song',
        name: 'Luring Song',
        range: AttackRange.range2,
        area: AreaPattern.single,
        effectType: AttackEffectType.control,
        damage: 0,
        description:
            'Choose one enemy Being within Range 2 and pull it exactly one '
            'connected hex toward Sirena. The destination must be legal and '
            'unoccupied. An already adjacent enemy cannot be targeted. Forced '
            'movement does not spend the target\'s MOVE and activates entry '
            'Traps normally. Luring Song has a 2-round reuse cycle.',
      ),
    ],
    balanceNote:
        'Aquatic controller with Buntot-Hampas melee pressure and a temporary '
        'seven-hex Water field. Luring Song pulls one enemy toward Sirena on a '
        '2-round reuse cycle.',
  ),
];

BeingCombatProfile combatProfileFor(String beingId) =>
    prototypeCombatProfiles.firstWhere((p) => p.being.id == beingId);
