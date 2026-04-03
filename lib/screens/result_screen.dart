import 'package:flutter/material.dart';
import '../game/streak_manager.dart';
import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/pixel_widgets.dart';
import 'select_screen.dart';
import 'menu_screen.dart';

class ResultScreen extends StatefulWidget {
  final String winnerName;
  final bool player1Won, vsBot;
  final FighterConfig config1, config2;
  final AppLanguage lang;

  const ResultScreen({
    super.key,
    required this.winnerName, required this.player1Won,
    required this.config1,   required this.config2,
    required this.lang,      required this.vsBot,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scale =
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  bool get _draw => widget.winnerName == S(widget.lang).draw ||
                    widget.winnerName == 'НИЧЬЯ';

  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    final wColor = _draw
        ? AppTheme.grey
        : (widget.player1Won
            ? AppTheme.accent1
            : AppTheme.accent2);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              ScaleTransition(scale: _scale,
                child: Text(_draw ? '🤝' : (widget.vsBot && !widget.player1Won ? '💀' : '🏆'),
                  style: const TextStyle(fontSize: 72),
                  textAlign: TextAlign.center)),

              const SizedBox(height: 14),

              ScaleTransition(scale: _scale,
                child: Text(_draw ? s.draw : (widget.vsBot && !widget.player1Won ? s.defeat : s.victory),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.gold, fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 6, fontFamily: 'Courier'))),

              const SizedBox(height: 7),

              Text(widget.winnerName,
                textAlign: TextAlign.center,
                style: TextStyle(color: wColor, fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3, fontFamily: 'Courier')),

              const SizedBox(height: 18),

              // Карточка с фигурами
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.bgMid,
                  border: Border.all(
                      color: AppTheme.grey.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                  children: [
                    _Summary(config: widget.config1,
                        winner: !_draw && widget.player1Won),
                    Text('VS',
                      style: TextStyle(
                        color: AppTheme.grey.withValues(alpha: 0.5),
                        fontSize: 18, fontFamily: 'Courier',
                        fontWeight: FontWeight.bold)),
                    _Summary(config: widget.config2,
                        winner: !_draw && !widget.player1Won),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Стрики
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Chip(name: s.player1,
                      val: StreakManager.streak1,
                      color: AppTheme.accent1),
                  const SizedBox(width: 12),
                  _Chip(
                      name: widget.vsBot ? s.bot : s.player2,
                      val: StreakManager.streak2,
                      color: widget.vsBot
                          ? AppTheme.purple
                          : AppTheme.accent2),
                ],
              ),

              const Spacer(),

              PixelButton(
                  label: s.playAgain,
                  onPressed: () =>
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) =>
                            SelectScreen(vsBot: widget.vsBot,
                                lang: widget.lang)),
                      ),
                  borderColor: AppTheme.gold,
                  textColor: AppTheme.gold),
              const SizedBox(height: 12),
              PixelButton(
                  label: s.mainMenu,
                  onPressed: () =>
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) =>
                            MenuScreen(lang: widget.lang)),
                        (_) => false,
                      ),
                  borderColor: AppTheme.grey,
                  textColor: AppTheme.grey),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String name;
  final int val;
  final Color color;
  const _Chip(
      {required this.name, required this.val, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      border: Border.all(color: color.withValues(alpha: 0.4)),
      borderRadius: BorderRadius.circular(4),
      color: color.withValues(alpha: 0.07),
    ),
    child: Column(children: [
      Text(name,
        style: TextStyle(color: color, fontSize: 10,
          fontFamily: 'Courier', letterSpacing: 1)),
      const SizedBox(height: 2),
      Text('🏆 $val',
        style: TextStyle(color: color, fontSize: 17,
          fontWeight: FontWeight.bold, fontFamily: 'Courier')),
    ]),
  );
}

class _Summary extends StatelessWidget {
  final FighterConfig config;
  final bool winner;
  const _Summary(
      {required this.config, required this.winner});

  @override
  Widget build(BuildContext context) => Column(children: [
    SizedBox(width: 54, height: 54,
      child: CustomPaint(painter: ShapePainter(
        shape: config.shape.type,
        color: config.shape.color,
        weaponEmoji: config.weapon.emoji,
        isAttacking: winner,
        lookAngle: 0.0,
      ))),
    const SizedBox(height: 5),
    Text(config.name,
      style: TextStyle(
        color: winner ? AppTheme.gold : AppTheme.grey,
        fontSize: 11, fontFamily: 'Courier',
        fontWeight: winner
            ? FontWeight.bold
            : FontWeight.normal,
        letterSpacing: 1)),
    const SizedBox(height: 2),
    Text('${config.weapon.emoji} ${config.weapon.name}',
      style: TextStyle(
        color: config.weapon.color.withValues(alpha: 0.8),
        fontSize: 10, fontFamily: 'Courier')),
    if (winner)
      const Padding(
        padding: EdgeInsets.only(top: 3),
        child: Text('ПОБЕДА',
          style: TextStyle(color: AppTheme.gold,
            fontSize: 9, fontFamily: 'Courier',
            letterSpacing: 1))),
  ]);
}