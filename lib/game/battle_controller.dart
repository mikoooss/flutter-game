import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/game_models.dart';
import 'sound_manager.dart';

class FighterState {
  final FighterConfig config;
  double hp;
  double maxHp;

  // Состояние эффектов
  double dotTimeLeft = 0;
  double attackCooldown = 0;
  double shurikenCooldown = 0;

  // Масштабируемые механики
  int arrowCount = 1;
  double spearMult = 1.0;
  double laserMult = 1.0;

  // Физика (нормализованные координаты 0..1)
  double posX = 0.2;
  double posY = 0.5;
  double velX = 0.0;
  double velY = 0.0;

  // Физические константы попрыгунчика
  static const double gravity = 3.8; // ускорение вниз (арена-ед/с²)
  static const double bounceDamp = 0.58; // гашение при отскоке от пола/потолка
  static const double wallDamp = 0.70; // гашение при отскоке от стен
  static const double groundFriction = 0.88; // трение по полу
  static const double groundY = 0.88; // Y-координата пола
  static const double ceilY = 0.08; // Y-координата потолка
  static const double radius = 0.072; // радиус фигуры

  // Анимация
  bool isAttacking = false;
  double attackAnimTime = 0;

  FighterState(this.config)
      : hp = config.weapon.maxHp.toDouble(),
        maxHp = config.weapon.maxHp.toDouble();

  double get hpPercent => (hp / maxHp).clamp(0.0, 1.0);
  bool get isAlive => hp > 0;
  bool get isPoisoned => dotTimeLeft > 0;
}

class BattleLogEntry {
  final String message;
  final bool isDamage, isDot;
  const BattleLogEntry(this.message,
      {this.isDamage = false, this.isDot = false});
}

class BattleController extends ChangeNotifier {
  late FighterState fighter1;
  late FighterState fighter2;

  final List<BattleLogEntry> log = [];
  bool isPaused = false;
  bool isFinished = false;
  String? winnerName;
  bool player1Won = false;
  bool isVsBot = false;

  Timer? _gameTimer;
  Timer? _pauseTimer;
  final Random _rng = Random();
  double _accumulator = 0;
  DateTime? _lastTick;

  static const double _dt = 1.0 / 60.0;

  void startBattle(FighterConfig cfg1, FighterConfig cfg2,
      {bool vsBot = false}) {
    isVsBot = vsBot;

    fighter1 = FighterState(cfg1);
    fighter2 = FighterState(cfg2);

    // Начальные позиции по центру, летят навстречу друг другу
    fighter1.posX = 0.18;
    fighter1.posY = 0.45;
    fighter1.velX = 1.4;
    fighter1.velY = 0.6;

    fighter2.posX = 0.78;
    fighter2.posY = 0.55;
    fighter2.velX = -1.4;
    fighter2.velY = -0.6;

    log.clear();
    isFinished = false;
    winnerName = null;
    isPaused = false;
    _lastTick = DateTime.now();
    _accumulator = 0;

    _addLog('⚔ БОЙ НАЧАЛСЯ!');
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), _onTick);
  }

  void _onTick(Timer t) {
    if (isPaused || isFinished) return;
    final now = DateTime.now();
    _accumulator += now.difference(_lastTick!).inMicroseconds / 1000000.0;
    _lastTick = now;
    while (_accumulator >= _dt) {
      _simulate(_dt);
      _accumulator -= _dt;
    }
    notifyListeners();
  }

  void _simulate(double dt) {
    _physicsStep(fighter1, fighter2, dt);
    _physicsStep(fighter2, fighter1, dt);
    _updateDot(fighter1, dt);
    _updateDot(fighter2, dt);
    _tryAttack(fighter1, fighter2, dt);
    _tryAttack(fighter2, fighter1, dt);
    _updateAnim(fighter1, dt);
    _updateAnim(fighter2, dt);
    _checkEnd();
  }

  // ── ФИЗИКА ПОПРЫГУНЧИКА ──────────────────────────────────────────────────

  void _physicsStep(FighterState self, FighterState target, double dt) {
    const r = FighterState.radius;

    // 1. Двигаемся с текущей скоростью (гравитации нет)
    self.posX += self.velX * dt;
    self.posY += self.velY * dt;

    // 2. Отскок от стен — угол отражения сохраняется (зеркальный отскок)
    if (self.posX - r < 0) {
      self.posX = r;
      self.velX = self.velX.abs(); // отразить по X
    }
    if (self.posX + r > 1.0) {
      self.posX = 1.0 - r;
      self.velX = -self.velX.abs();
    }
    if (self.posY - r < 0) {
      self.posY = r;
      self.velY = self.velY.abs(); // отразить по Y
    }
    if (self.posY + r > 1.0) {
      self.posY = 1.0 - r;
      self.velY = -self.velY.abs();
    }

    // 3. Столкновение двух фигур — упругий отскок
    final dx = target.posX - self.posX;
    final dy = target.posY - self.posY;
    final dist = sqrt(dx * dx + dy * dy);
    if (dist < r * 2.0 && dist > 0.001) {
      // Раздвигаем чтобы не перекрывались
      final overlap = r * 2.0 - dist;
      self.posX -= (dx / dist) * overlap * 0.5;
      self.posY -= (dy / dist) * overlap * 0.5;

      // Отражаем скорость по нормали столкновения
      final dot = self.velX * (dx / dist) + self.velY * (dy / dist);
      if (dot > 0) { // только если летят навстречу
        self.velX -= 2 * dot * (dx / dist);
        self.velY -= 2 * dot * (dy / dist);
      }
    }

    // 4. Лёгкое случайное дрожание чтобы не зависали на одной траектории
    self.velX += (_rng.nextDouble() - 0.5) * 0.08 * dt;
    self.velY += (_rng.nextDouble() - 0.5) * 0.08 * dt;

    // 5. Ограничение скорости
    final speed = sqrt(self.velX * self.velX + self.velY * self.velY);
    const maxSpeed = 2.0;
    const minSpeed = 0.8;
    if (speed > maxSpeed) {
      self.velX = self.velX / speed * maxSpeed;
      self.velY = self.velY / speed * maxSpeed;
    } else if (speed < minSpeed && speed > 0.001) {
      self.velX = self.velX / speed * minSpeed;
      self.velY = self.velY / speed * minSpeed;
    }
  }

  // ── АТАКА ────────────────────────────────────────────────────────────────

  void _tryAttack(FighterState attacker, FighterState target, double dt) {
    if (attacker.attackCooldown > 0) {
      attacker.attackCooldown -= dt;
      return;
    }
    final dx = target.posX - attacker.posX;
    final dy = target.posY - attacker.posY;
    final dist = sqrt(dx * dx + dy * dy);
    if (dist > _getRange(attacker)) return;

    _doAttack(attacker, target);
    attacker.attackCooldown = 1.0 / attacker.config.weapon.attackSpeed;
    attacker.isAttacking = true;
    attacker.attackAnimTime = 0.22;

    SoundManager.playAttack();
  }

  double _getRange(FighterState f) {
    switch (f.config.weapon.type) {
      case WeaponType.bow:
        return 0.65;
      case WeaponType.spear:
        return 0.35 * f.spearMult;
      case WeaponType.laser:
        return 0.70;
      case WeaponType.staff:
        return 0.55;
      case WeaponType.touch:
        return FighterState.radius * 2.4;
      default:
        return 0.30;
    }
  }

  void _doAttack(FighterState attacker, FighterState target) {
    final wp = attacker.config.weapon;
    double dmg = wp.baseDamage;

    switch (wp.type) {
      case WeaponType.bow:
        dmg *= attacker.arrowCount;
        attacker.arrowCount = min(5, attacker.arrowCount + 1);
        break;
      case WeaponType.spear:
        dmg *= attacker.spearMult;
        attacker.spearMult = min(2.0, attacker.spearMult + 0.15);
        break;
      case WeaponType.laser:
        dmg *= attacker.laserMult;
        attacker.laserMult = min(2.5, attacker.laserMult + 0.25);
        break;
      case WeaponType.katana:
        if (attacker.shurikenCooldown <= 0) {
          dmg += 6;
          attacker.shurikenCooldown = 2.0;
          _addLog('✦ ${attacker.config.name} сюрикены! +6');
        } else {
          attacker.shurikenCooldown -= 1.0 / wp.attackSpeed;
        }
        break;
      default:
        break;
    }

    dmg = max(1.0, dmg + _rng.nextDouble() * 1.5 - 0.75);
    target.hp = max(0.0, target.hp - dmg);

    if (wp.hasDot) {
      target.dotTimeLeft = wp.dotDuration;
      _addLog(
        '${wp.emoji} ${attacker.config.name}→${target.config.name}: '
        '-${dmg.round()} ${wp.type == WeaponType.staff ? "🔥" : "☠"}',
        isDamage: true,
        isDot: true,
      );
    } else {
      _addLog(
        '${wp.emoji} ${attacker.config.name}→${target.config.name}: -${dmg.round()} HP',
        isDamage: true,
      );
    }
  }

  void _updateDot(FighterState f, double dt) {
    if (f.dotTimeLeft <= 0) return;
    f.dotTimeLeft -= dt;
    f.hp = max(0.0, f.hp - 1.8 * dt);
  }

  void _updateAnim(FighterState f, double dt) {
    if (!f.isAttacking) return;
    f.attackAnimTime -= dt;
    if (f.attackAnimTime <= 0) f.isAttacking = false;
  }

  void _checkEnd() {
    if (fighter1.isAlive && fighter2.isAlive) return;
    if (isFinished) return;

    isFinished = true;
    _gameTimer?.cancel();

    if (!fighter1.isAlive && !fighter2.isAlive) {
      winnerName = 'НИЧЬЯ';
      player1Won = false;
    } else if (!fighter1.isAlive) {
      winnerName = fighter2.config.name;
      player1Won = false;
      _addLog('🏆 ${fighter2.config.name} ПОБЕДИЛ!');
    } else {
      winnerName = fighter1.config.name;
      player1Won = true;
      _addLog('🏆 ${fighter1.config.name} ПОБЕДИЛ!');
    }
  }

  void _addLog(String msg, {bool isDamage = false, bool isDot = false}) {
    log.add(BattleLogEntry(msg, isDamage: isDamage, isDot: isDot));
    if (log.length > 40) log.removeAt(0);
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _pauseTimer?.cancel();
    super.dispose();
  }
}
