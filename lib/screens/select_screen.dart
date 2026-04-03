import 'dart:math';
import 'package:flutter/material.dart';
import '../game/streak_manager.dart';
import '../game/sound_manager.dart';
import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/pixel_widgets.dart';
import 'arena_screen.dart';

class SelectScreen extends StatefulWidget {
  final bool vsBot;
  final AppLanguage lang;
  const SelectScreen({super.key, required this.vsBot, required this.lang});

  @override
  State<SelectScreen> createState() => _SelectScreenState();
}

class _SelectScreenState extends State<SelectScreen> {
  int _s1 = 0, _w1 = 0, _s2 = 1, _w2 = 3;

  void _start() {
    if (widget.vsBot) {
      final r = Random();
      _s2 = r.nextInt(4);
      _w2 = r.nextInt(10);
    }
    final s = S(widget.lang);
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, __, ___) => ArenaScreen(
        config1: FighterConfig(
            name: s.player1,
            shape: kShapes[_s1],
            weapon: kWeapons[_w1]),
        config2: FighterConfig(
            name: widget.vsBot ? s.bot : s.player2,
            shape: kShapes[_s2],
            weapon: kWeapons[_w2],
            isBot: widget.vsBot),
        lang: widget.lang,
        vsBot: widget.vsBot,
      ),
      transitionsBuilder: (_, a, __, c) => SlideTransition(
        position: Tween(
                begin: const Offset(1, 0), end: Offset.zero)
            .animate(a),
        child: c,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: AppTheme.grey, size: 18),
          onPressed: () {
            SoundManager.playSelect();
            Navigator.pop(context);
          },
        ),
        title: Text(s.selectTitle,
          style: const TextStyle(color: AppTheme.white, fontSize: 15,
            letterSpacing: 3, fontFamily: 'Courier',
            fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Column(children: [

                // ── Стрики НАД карточками ──────────────────────────────
                Row(children: [
                  Expanded(child: _StreakBar(
                    name: s.player1,
                    val: StreakManager.streak1,
                    color: AppTheme.accent1,
                    streakLabel: s.streak,
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: _StreakBar(
                    name: widget.vsBot ? s.bot : s.player2,
                    val: StreakManager.streak2,
                    color: widget.vsBot
                        ? AppTheme.purple
                        : AppTheme.accent2,
                    streakLabel: s.streak,
                  )),
                ]),

                const SizedBox(height: 6),

                // ── Панели выбора ───────────────────────────────────────
                Row(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Panel(
                      title: '▶ ${s.player1}',
                      titleColor: AppTheme.accent1,
                      selShape: _s1, selWeapon: _w1,
                      isBot: false, lang: widget.lang,
                      onShape:  (i) { setState(() => _s1 = i); SoundManager.playSelect(); },
                      onWeapon: (i) { setState(() => _w1 = i); SoundManager.playSelect(); },
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: _Panel(
                      title: widget.vsBot
                          ? '🤖 ${s.bot}'
                          : '◀ ${s.player2}',
                      titleColor: widget.vsBot
                          ? AppTheme.purple
                          : AppTheme.accent2,
                      selShape: _s2, selWeapon: _w2,
                      isBot: widget.vsBot, lang: widget.lang,
                      onShape:  (i) { setState(() => _s2 = i); SoundManager.playSelect(); },
                      onWeapon: (i) { setState(() => _w2 = i); SoundManager.playSelect(); },
                    )),
                  ]),
              ]),
            ),
          ),

          // Превью арены
          Container(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 4),
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF0d0d1a),
              border: Border.all(
                  color: AppTheme.grey.withValues(alpha: 0.4), width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(width: 52, height: 52,
                  child: CustomPaint(painter: ShapePainter(
                    shape: kShapes[_s1].type,
                    color: kShapes[_s1].color,
                    weaponEmoji: kWeapons[_w1].emoji,
                    lookAngle: 0.0,
                  ))),
                const Text('VS',
                  style: TextStyle(color: AppTheme.grey,
                    fontFamily: 'Courier', fontSize: 18,
                    fontWeight: FontWeight.bold, letterSpacing: 3)),
                SizedBox(width: 52, height: 52,
                  child: CustomPaint(painter: ShapePainter(
                    shape: kShapes[_s2].type,
                    color: kShapes[_s2].color,
                    weaponEmoji: kWeapons[_w2].emoji,
                    lookAngle: pi,
                  ))),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: PixelButton(
                label: s.startFight,
                onPressed: _start,
                borderColor: AppTheme.gold,
                textColor: AppTheme.gold),
          ),
        ]),
      ),
    );
  }
}

// ── Стрик-бар над карточкой ───────────────────────────────────────────────────

class _StreakBar extends StatelessWidget {
  final String name, streakLabel;
  final int val;
  final Color color;
  const _StreakBar({required this.name, required this.val,
    required this.color, required this.streakLabel});

  @override
  Widget build(BuildContext context) => Container(
    padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.07),
      border: Border.all(color: color.withValues(alpha: 0.4)),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🏆', style: TextStyle(fontSize: 12)),
        const SizedBox(width: 5),
        Text('$name  $streakLabel: $val',
          style: TextStyle(color: color, fontSize: 11,
            fontFamily: 'Courier',
            fontWeight: FontWeight.bold, letterSpacing: 1)),
      ]),
  );
}

// ── Панель выбора бойца ───────────────────────────────────────────────────────

class _Panel extends StatelessWidget {
  final String title;
  final Color titleColor;
  final int selShape, selWeapon;
  final bool isBot;
  final AppLanguage lang;
  final void Function(int) onShape, onWeapon;

  const _Panel({
    required this.title, required this.titleColor,
    required this.selShape, required this.selWeapon,
    required this.isBot, required this.lang,
    required this.onShape, required this.onWeapon,
  });

  @override
  Widget build(BuildContext context) {
    final s = S(lang);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppTheme.bgMid,
        border: Border.all(
            color: titleColor.withValues(alpha: 0.4), width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
            style: TextStyle(color: titleColor, fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2, fontFamily: 'Courier')),
          const SizedBox(height: 7),

          // Превью фигуры с оружием
          Center(child: SizedBox(width: 58, height: 58,
            child: CustomPaint(painter: ShapePainter(
              shape: kShapes[selShape].type,
              color: kShapes[selShape].color,
              weaponEmoji: kWeapons[selWeapon].emoji,
              lookAngle: 0.0,
            )))),
          const SizedBox(height: 7),

          Text(s.shape,
            style: const TextStyle(fontSize: 10,
              color: AppTheme.grey,
              letterSpacing: 1, fontFamily: 'Courier')),
          const SizedBox(height: 3),

          // Сетка форм
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 3,
            crossAxisSpacing: 3,
            childAspectRatio: 1,
            children: List.generate(kShapes.length, (i) {
              final sel = selShape == i;
              return GestureDetector(
                onTap: isBot ? null : () => onShape(i),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: sel
                          ? kShapes[i].color
                          : AppTheme.grey.withValues(alpha: 0.3),
                      width: sel ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(3),
                    color: sel
                        ? kShapes[i].color.withValues(alpha: 0.15)
                        : Colors.transparent,
                  ),
                  child: Center(child: Text(kShapes[i].label,
                    style: TextStyle(fontSize: 17,
                      color: sel
                          ? kShapes[i].color
                          : AppTheme.grey))),
                ),
              );
            }),
          ),

          const SizedBox(height: 8),
          Text(s.weapon,
            style: const TextStyle(fontSize: 10,
              color: AppTheme.grey,
              letterSpacing: 1, fontFamily: 'Courier')),
          const SizedBox(height: 3),

          // Список оружий
          ...List.generate(kWeapons.length, (i) {
            final sel = selWeapon == i;
            final wp  = kWeapons[i];
            return GestureDetector(
              onTap: isBot ? null : () => onWeapon(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 3),
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: sel
                        ? wp.color
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(3),
                  color: sel
                      ? wp.color.withValues(alpha: 0.13)
                      : Colors.transparent,
                ),
                child: Row(children: [
                  Text(wp.emoji,
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Expanded(child: Text(wp.name,
                    style: TextStyle(fontSize: 10,
                      color: sel ? wp.color : AppTheme.grey,
                      fontFamily: 'Courier',
                      fontWeight: sel
                          ? FontWeight.bold
                          : FontWeight.normal))),
                  if (wp.hasDot)
                    const WeaponBadge(
                        label: '☠ яд',
                        color: Color(0xFF27ae60)),
                  if (wp.isAoe)
                    const WeaponBadge(
                        label: '💥 AoE',
                        color: Color(0xFFe74c3c)),
                  if (wp.maxHp == 200)
                    const WeaponBadge(
                        label: '🛡 2×HP',
                        color: Color(0xFF95a5a6)),
                ]),
              ),
            );
          }),
        ]),
    );
  }
}