import 'package:flutter/material.dart';
import '../game/streak_manager.dart';
import '../game/sound_manager.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/pixel_widgets.dart';
import 'select_screen.dart';
import 'package:audioplayers/audioplayers.dart';

class MenuScreen extends StatefulWidget {
  final AppLanguage lang;
  const MenuScreen({super.key, required this.lang});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _float;

  @override
  void initState() {
    super.initState();
    StreakManager.load().then((_) => setState(() {}));
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -6, end: 6).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
        _testSound();}

    Future<void> _testSound() async {
      try {
        final player = AudioPlayer();
        await player.play(AssetSource('sounds/selection_sound.ogg'));
        print('ЗВУК СРАБОТАЛ');
      } catch (e) {
      print('ОШИБКА ЗВУКА: $e');
      }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _go(bool vsBot) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, __, ___) =>
          SelectScreen(vsBot: vsBot, lang: widget.lang),
      transitionsBuilder: (_, a, __, c) =>
          FadeTransition(opacity: a, child: c),
      transitionDuration: const Duration(milliseconds: 200),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(children: [
            SizedBox(height: h * 0.07),

            // Плавающие иконки
            AnimatedBuilder(
              animation: _float,
              builder: (_, __) => Transform.translate(
                offset: Offset(0, _float.value),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(Icons.circle_outlined),
                    Icon(Icons.hexagon_outlined),
                    Icon(Icons.square_outlined),
                    Icon(Icons.change_history_outlined)
                  ],
                )
              ),
            ),

            const SizedBox(height: 20),

            // Градиентный заголовок
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                  colors: [AppTheme.accent1, AppTheme.purple])
                  .createShader(b),
              child: const Text('FIGURE\nFIGHT',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold,
                  color: Colors.white, letterSpacing: 6,
                  height: 1.1, fontFamily: 'Courier')),
            ),

            const SizedBox(height: 6),
            Text(s.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.grey,
                letterSpacing: 2, fontFamily: 'Courier')),

            SizedBox(height: h * 0.04),

            // Стрики двух игроков
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _StreakChip(label: s.player1, val: StreakManager.streak1,
                  color: AppTheme.accent1),
              const SizedBox(width: 16),
              _StreakChip(label: s.player2, val: StreakManager.streak2,
                  color: AppTheme.accent2),
            ]),

            const SizedBox(height: 12),

            // Сброс стрика — прямо здесь, без настроек
            GestureDetector(
              onTap: () async {
                SoundManager.playSelect();
                await StreakManager.reset();
                setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 7),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppTheme.grey.withValues(alpha: 0.35)),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(s.resetStreak,
                  style: const TextStyle(color: AppTheme.grey,
                    fontSize: 11, fontFamily: 'Courier', letterSpacing: 1)),
              ),
            ),

            SizedBox(height: h * 0.04),

            // Кнопки игры
            PixelButton(
                label: s.play1v1,
                onPressed: () => _go(false),
                borderColor: AppTheme.accent1),
            const SizedBox(height: 12),
            PixelButton(
                label: s.playBot,
                onPressed: () => _go(true),
                borderColor: AppTheme.purple,
                textColor: AppTheme.purple),

            SizedBox(height: h * 0.04),

            // Выбор языка
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: AppLanguage.values.map((l) {
                final sel = widget.lang == l;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5),
                  child: GestureDetector(
                    onTap: () {
                      SoundManager.playSelect();
                      FigureFightApp.of(context)?.setLanguage(l);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: sel
                              ? AppTheme.accent1
                              : AppTheme.grey.withValues(alpha: 0.35),
                          width: sel ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(3),
                        color: sel
                            ? AppTheme.accent1.withValues(alpha: 0.12)
                            : Colors.transparent,
                      ),
                      child: Text(
                        l.name.toUpperCase(),
                        style: TextStyle(
                          color: sel
                              ? AppTheme.accent1
                              : AppTheme.grey,
                          fontFamily: 'Courier',
                          fontSize: 13,
                          fontWeight: sel
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),
          ]),
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  final String label;
  final int val;
  final Color color;
  const _StreakChip(
      {required this.label, required this.val, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding:
        const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
    decoration: BoxDecoration(
      border: Border.all(color: color.withValues(alpha: 0.5)),
      borderRadius: BorderRadius.circular(4),
      color: color.withValues(alpha: 0.07),
    ),
    child: Column(children: [
      Text(label,
        style: TextStyle(color: color, fontSize: 10,
          fontFamily: 'Courier', letterSpacing: 1)),
      const SizedBox(height: 3),
      Row(mainAxisSize: MainAxisSize.min, children: [
        const Text('🏆', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 5),
        Text('$val',
          style: TextStyle(color: color, fontSize: 20,
            fontWeight: FontWeight.bold, fontFamily: 'Courier')),
      ]),
    ]),
  );
}