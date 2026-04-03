import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  static final AudioPlayer _attack   = AudioPlayer();
  static final AudioPlayer _winner   = AudioPlayer();
  static final AudioPlayer _gameOver = AudioPlayer();
  static final AudioPlayer _select   = AudioPlayer();

  static Future<void> playAttack()   async {
    await _attack.stop();
    await _attack.play(AssetSource('sounds/attack_sound.ogg'));
  }

  static Future<void> playWinner()   async =>
      _winner.play(AssetSource('sounds/winner_sound.ogg'));

  static Future<void> playGameOver() async {
    await _gameOver.play(AssetSource('sounds/game_over_sound.ogg'),
        position: const Duration(seconds: 4));
    Future.delayed(const Duration(seconds: 3), () => _gameOver.stop());
  }

  static Future<void> playSelect()   async {
    await _select.stop();
    await _select.play(AssetSource('sounds/selection_sound.ogg'));
  }
}