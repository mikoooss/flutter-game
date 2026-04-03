import 'dart:math';
import 'package:flutter/material.dart';
import '../game/battle_controller.dart';
import '../game/streak_manager.dart';
import '../game/sound_manager.dart';
import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/pixel_widgets.dart';
import 'result_screen.dart';

class ArenaScreen extends StatefulWidget {
  final FighterConfig config1, config2;
  final AppLanguage lang;
  final bool vsBot;

  const ArenaScreen({
    super.key,
    required this.config1, required this.config2,
    required this.lang, required this.vsBot,
  });

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  late BattleController _battle;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _battle = BattleController();
    _battle.addListener(_onUpdate);
    _battle.startBattle(widget.config1, widget.config2,
        vsBot: widget.vsBot);
  }

  void _onUpdate() {
    if (!mounted) return;
    if (_battle.isFinished && !_navigated) {
      _navigated = true;
      _finish();
    }
    setState(() {});
  }

  Future<void> _finish() async {
    // Звуки по правилам:
    // - winner_sound: всегда (и в 1v1, и vs бот) при любом победителе
    // - game_over_sound: только vs бот И если проиграл (player1Won == false)
    if (widget.vsBot && !_battle.player1Won &&
        _battle.winnerName != 'НИЧЬЯ') {
      await SoundManager.playGameOver();
    } else if (_battle.winnerName != 'НИЧЬЯ') {
      await SoundManager.playWinner();
    }

    // Обновить стрики
    if (_battle.winnerName != 'НИЧЬЯ') {
      if (_battle.player1Won) {
        await StreakManager.player1Won();
      } else {
        await StreakManager.player2Won();
      }
    }

    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => ResultScreen(
        winnerName: _battle.winnerName ?? S(widget.lang).draw,
        player1Won: _battle.player1Won,
        config1: widget.config1, config2: widget.config2,
        lang: widget.lang, vsBot: widget.vsBot,
      ),
      transitionsBuilder: (_, a, __, c) =>
          FadeTransition(opacity: a, child: c),
    ));
  }

  @override
  void dispose() {
    _battle.removeListener(_onUpdate);
    _battle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final arenaSize = min(size.width - 32, size.height * 0.46);
    final f1 = _battle.fighter1;
    final f2 = _battle.fighter2;
    final s  = S(widget.lang);

    // Углы взгляда каждой фигуры на противника
    final angle1 = atan2(f2.posY - f1.posY, f2.posX - f1.posX);
    final angle2 = atan2(f1.posY - f2.posY, f1.posX - f2.posX);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(children: [

            // HP бары
            Row(children: [
              Expanded(child: HpBar(
                percent: f1.hpPercent,
                label: widget.config1.name,
                current: f1.hp.ceil().clamp(0, f1.maxHp.toInt()),
                max: f1.maxHp.toInt(),
              )),
              const SizedBox(width: 12),
              Expanded(child: HpBar(
                percent: f2.hpPercent,
                label: widget.config2.name,
                current: f2.hp.ceil().clamp(0, f2.maxHp.toInt()),
                max: f2.maxHp.toInt(),
                rightAlign: true,
              )),
            ]),

            const SizedBox(height: 7),

            // Строка со стриком и статусом
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🏆 И1:${StreakManager.streak1}  И2:${StreakManager.streak2}',
                  style: const TextStyle(color: AppTheme.gold,
                    fontSize: 11, fontFamily: 'Courier', letterSpacing: 1),
                ),
                GestureDetector(
                  onTap: () async {
                    SoundManager.playSelect();
                    await StreakManager.reset();
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: AppTheme.grey.withValues(alpha: 0.4)),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Icon(Icons.refresh,
                      color: AppTheme.grey, size: 16),
                  ),
                ),
                Text(
                  _battle.isPaused
                      ? s.pause
                      : (_battle.isFinished ? s.end : s.fighting),
                  style: TextStyle(
                    color: _battle.isPaused
                        ? AppTheme.gold
                        : AppTheme.grey,
                    fontSize: 11, fontFamily: 'Courier', letterSpacing: 1,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            // Арена
            Center(child: SizedBox(
              width: arenaSize, height: arenaSize,
              child: Stack(children: [

                // Фон + сетка
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0d0d1a),
                    border: Border.all(
                        color: AppTheme.white.withValues(alpha: 0.6),
                        width: 2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: CustomPaint(
                      size: Size(arenaSize, arenaSize),
                      painter: _GridPainter()),
                ),

                // Эффекты атаки
                if (f1.isAttacking)
                  CustomPaint(
                    size: Size(arenaSize, arenaSize),
                    painter: _AttackEffect(
                      x1: f1.posX, y1: f1.posY,
                      x2: f2.posX, y2: f2.posY,
                      color: f1.config.shape.color,
                      weapon: f1.config.weapon.type,
                    ),
                  ),
                if (f2.isAttacking)
                  CustomPaint(
                    size: Size(arenaSize, arenaSize),
                    painter: _AttackEffect(
                      x1: f2.posX, y1: f2.posY,
                      x2: f1.posX, y2: f1.posY,
                      color: f2.config.shape.color,
                      weapon: f2.config.weapon.type,
                    ),
                  ),

                // Фигуры
                _FigureWidget(state: f1, arenaSize: arenaSize,
                    lookAngle: angle1),
                _FigureWidget(state: f2, arenaSize: arenaSize,
                    lookAngle: angle2),

                // Оверлей конца боя
                if (_battle.isFinished)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _battle.winnerName ?? '',
                          style: const TextStyle(
                            color: AppTheme.gold, fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3, fontFamily: 'Courier'),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ArenaButton(
                              icon: Icons.replay,
                              label: s.playAgain,
                              color: AppTheme.gold,
                              onTap: () {
                                SoundManager.playSelect();
                                // Вернуться на SelectScreen (он в стеке)
                                Navigator.of(context).pop();
                              },
                            ),
                            const SizedBox(width: 14),
                            _ArenaButton(
                              icon: Icons.home,
                              label: s.mainMenu,
                              color: AppTheme.grey,
                              onTap: () {
                                SoundManager.playSelect();
                                // Вернуться на MenuScreen (убрать весь стек до него)
                                Navigator.of(context).popUntil((r) => r.isFirst);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ]),
            )),

            const SizedBox(height: 7),

            // Теги статуса
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatusTags(f1),
                _StatusTags(f2, right: true),
              ],
            ),

            const SizedBox(height: 5),

            // Лог боя
            Expanded(child: _BattleLog(log: _battle.log)),
          ]),
        ),
      ),
    );
  }
}

// ── Фигура на арене ───────────────────────────────────────────────────────────

class _FigureWidget extends StatelessWidget {
  final FighterState state;
  final double arenaSize, lookAngle;

  const _FigureWidget({
    required this.state,
    required this.arenaSize,
    required this.lookAngle,
  });

  @override
  Widget build(BuildContext context) {
    final s    = arenaSize * 0.16;
    final left = (state.posX * arenaSize - s / 2)
        .clamp(0.0, arenaSize - s);
    final top  = (state.posY * arenaSize - s / 2)
        .clamp(0.0, arenaSize - s);

    return Positioned(
      left: left, top: top,
      child: AnimatedScale(
        scale: state.isAttacking ? 1.16 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: Opacity(
          opacity: state.isAlive ? 1.0 : 0.25,
          child: SizedBox(width: s, height: s,
            child: CustomPaint(painter: ShapePainter(
              shape: state.config.shape.type,
              color: state.config.shape.color,
              weaponEmoji: state.config.weapon.emoji,
              isAttacking: state.isAttacking,
              isPoisoned: state.isPoisoned,
              lookAngle: lookAngle,
            ))),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    for (double x = 0; x < s.width;  x += 30) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (double y = 0; y < s.height; y += 30) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }
  @override bool shouldRepaint(_) => false;
}

class _AttackEffect extends CustomPainter {
  final double x1, y1, x2, y2;
  final Color color;
  final WeaponType weapon;

  const _AttackEffect({
    required this.x1, required this.y1,
    required this.x2, required this.y2,
    required this.color, required this.weapon,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(x1 * size.width,  y1 * size.height);
    final p2 = Offset(x2 * size.width,  y2 * size.height);
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final dist = sqrt(dx * dx + dy * dy);
    if (dist < 1) return;
    final nx = dx / dist;
    final ny = dy / dist;

    switch (weapon) {
      // ── ЛАЗЕР: яркий толстый луч с glow ─────────────────────────────────
      case WeaponType.laser:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFF00cfff).withValues(alpha: 0.25)
            ..strokeWidth = 18
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFF00eeff)
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round);
        canvas.drawLine(p1, p2,
          Paint()
            ..color = Colors.white
            ..strokeWidth = 1.2
            ..strokeCap = StrokeCap.round);
        break;

      // ── ЛУК: стрела (линия + наконечник) ─────────────────────────────────
      case WeaponType.bow:
        final mid = Offset(p1.dx + dx * 0.5, p1.dy + dy * 0.5);
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFe67e22).withValues(alpha: 0.7)
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round);
        // Наконечник стрелы
        const arrowSize = 12.0;
        final perpX = -ny * arrowSize * 0.4;
        final perpY =  nx * arrowSize * 0.4;
        final tip = p2;
        final base = Offset(p2.dx - nx * arrowSize, p2.dy - ny * arrowSize);
        final path = Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(base.dx + perpX, base.dy + perpY)
          ..lineTo(base.dx - perpX, base.dy - perpY)
          ..close();
        canvas.drawPath(path, Paint()..color = const Color(0xFFe67e22));
        // Блик на стреле
        canvas.drawLine(mid, p2,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.5)
            ..strokeWidth = 1.0);
        break;

      // ── КОПЬЁ: толстая линия с острым концом ─────────────────────────────
      case WeaponType.spear:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFc0392b).withValues(alpha: 0.5)
            ..strokeWidth = 8
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFe74c3c)
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round);
        // Наконечник
        const spearSize = 14.0;
        final spearPerpX = -ny * spearSize * 0.35;
        final spearPerpY =  nx * spearSize * 0.35;
        final spearBase = Offset(p2.dx - nx * spearSize, p2.dy - ny * spearSize);
        final spearPath = Path()
          ..moveTo(p2.dx, p2.dy)
          ..lineTo(spearBase.dx + spearPerpX, spearBase.dy + spearPerpY)
          ..lineTo(spearBase.dx - spearPerpX, spearBase.dy - spearPerpY)
          ..close();
        canvas.drawPath(spearPath, Paint()..color = Colors.white.withValues(alpha: 0.9));
        break;

      // ── МЕЧ / КАТАНА: дуговой замах ──────────────────────────────────────
      case WeaponType.sword:
      case WeaponType.katana:
        final slashColor = weapon == WeaponType.katana
            ? const Color(0xFFe74c3c)
            : const Color(0xFFaaaaaa);
        // Главная линия удара
        canvas.drawLine(p1, p2,
          Paint()
            ..color = slashColor.withValues(alpha: 0.6)
            ..strokeWidth = 6
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        canvas.drawLine(p1, p2,
          Paint()
            ..color = slashColor
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round);
        // Блик
        canvas.drawLine(p1, p2,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.6)
            ..strokeWidth = 1.0);
        break;

      // ── МОЛОТ: ударная волна (круг на цели) ───────────────────────────────
      case WeaponType.hammer:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFe74c3c).withValues(alpha: 0.4)
            ..strokeWidth = 10
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
        // Ударная волна на цели
        for (final r in [14.0, 22.0, 32.0]) {
          canvas.drawCircle(p2, r,
            Paint()
              ..color = const Color(0xFFe74c3c).withValues(alpha: 0.5 - r * 0.012)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5);
        }
        break;

      // ── ПОСОХ: огненный луч ───────────────────────────────────────────────
      case WeaponType.staff:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFe67e22).withValues(alpha: 0.3)
            ..strokeWidth = 20
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFe67e22)
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round);
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFFffcc00)
            ..strokeWidth = 1.5);
        break;

      // ── КОСА+ЯД: зелёный луч ─────────────────────────────────────────────
      case WeaponType.scythPoison:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFF27ae60).withValues(alpha: 0.3)
            ..strokeWidth = 16
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFF2ecc71)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round);
        break;

      // ── ОРБ. МЕЧ: фиолетовые шары ────────────────────────────────────────
      case WeaponType.orbSword:
        canvas.drawLine(p1, p2,
          Paint()
            ..color = const Color(0xFF9b59b6).withValues(alpha: 0.25)
            ..strokeWidth = 12
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
        // Шары вдоль линии
        for (int i = 1; i <= 3; i++) {
          final t = i / 4.0;
          final orbPos = Offset(p1.dx + dx * t, p1.dy + dy * t);
          canvas.drawCircle(orbPos, 5,
            Paint()
              ..color = const Color(0xFF9b59b6).withValues(alpha: 0.4)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
          canvas.drawCircle(orbPos, 3.5,
            Paint()..color = const Color(0xFFce93d8));
        }
        break;

      // ── КАСАНИЕ: вспышка ──────────────────────────────────────────────────
      case WeaponType.touch:
        canvas.drawCircle(p2, 20,
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
        canvas.drawCircle(p2, 10,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.7)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        break;
    }
  }

  @override bool shouldRepaint(_) => true;
}

class _StatusTags extends StatelessWidget {
  final FighterState state;
  final bool right;
  const _StatusTags(this.state, {this.right = false});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4, runSpacing: 4,
    alignment: right ? WrapAlignment.end : WrapAlignment.start,
    children: [
      if (state.isPoisoned)
        const WeaponBadge(label: '☠ яд',
            color: Color(0xFF27ae60)),
      if (state.config.weapon.maxHp == 200)
        const WeaponBadge(label: '🛡 танк',
            color: Color(0xFF95a5a6)),
      if (state.arrowCount > 1)
        WeaponBadge(label: '🏹×${state.arrowCount}',
            color: const Color(0xFFe67e22)),
      if (state.laserMult > 1.3)
        WeaponBadge(
            label: '⚡×${state.laserMult.toStringAsFixed(1)}',
            color: const Color(0xFF3498db)),
      if (!state.isPoisoned &&
          state.config.weapon.maxHp != 200 &&
          state.arrowCount <= 1 &&
          state.laserMult <= 1.3)
        WeaponBadge(
            label: '${state.config.weapon.emoji} '
                '${state.config.weapon.name}',
            color: state.config.weapon.color),
    ],
  );
}

class _BattleLog extends StatefulWidget {
  final List<BattleLogEntry> log;
  const _BattleLog({required this.log});
  @override State<_BattleLog> createState() => _BattleLogState();
}

class _BattleLogState extends State<_BattleLog> {
  final _scroll = ScrollController();
  @override
  void didUpdateWidget(_BattleLog old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }
  @override void dispose() { _scroll.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: AppTheme.bgMid,
      border:
          Border.all(color: AppTheme.grey.withValues(alpha: 0.2)),
      borderRadius: BorderRadius.circular(4),
    ),
    child: ListView.builder(
      controller: _scroll,
      itemCount: widget.log.length,
      itemBuilder: (_, i) {
        final e = widget.log[i];
        final col = e.isDot
            ? const Color(0xFF27ae60)
            : e.isDamage
                ? const Color(0xFFff9999)
                : AppTheme.grey;
        return Text(e.message,
          style: TextStyle(color: col, fontSize: 11,
            fontFamily: 'Courier'));
      },
    ),
  );
}

class _ArenaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ArenaButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(label,
            style: TextStyle(color: color, fontSize: 10,
              fontFamily: 'Courier', fontWeight: FontWeight.bold,
              letterSpacing: 1)),
        ],
      ),
    ),
  );
}