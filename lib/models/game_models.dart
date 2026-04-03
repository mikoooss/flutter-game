import 'package:flutter/material.dart';

enum ShapeType { circle, square, triangle, hexagon }

class ShapeInfo {
  final ShapeType type;
  final String label;
  final String name;
  final Color color;
  const ShapeInfo({required this.type, required this.label,
    required this.name, required this.color});
}

const List<ShapeInfo> kShapes = [
  ShapeInfo(type: ShapeType.circle,   label: '●', name: 'Круг',        color: Color(0xFF4a90d9)),
  ShapeInfo(type: ShapeType.square,   label: '■', name: 'Квадрат',     color: Color(0xFFe24b4a)),
  ShapeInfo(type: ShapeType.triangle, label: '▲', name: 'Треугольник', color: Color(0xFFf5a623)),
  ShapeInfo(type: ShapeType.hexagon,  label: '⬡', name: 'Шестиугол.',  color: Color(0xFF7ed321)),
];

enum WeaponType { sword, orbSword, scythPoison, bow, spear, hammer, laser, katana, touch, staff }

class WeaponInfo {
  final WeaponType type;
  final String name;
  final String emoji;
  final double baseDamage;
  final double attackSpeed;
  final int maxHp;
  final bool hasDot;
  final double dotDuration;
  final bool isAoe;
  final Color color;

  const WeaponInfo({
    required this.type, required this.name, required this.emoji,
    required this.baseDamage, required this.attackSpeed,
    this.maxHp = 100, this.hasDot = false, this.dotDuration = 0,
    this.isAoe = false, required this.color,
  });
}

// Урон откалиброван: бой длится ~30-45 секунд
const List<WeaponInfo> kWeapons = [
  WeaponInfo(type: WeaponType.sword,       name: 'Меч',      emoji: '⚔',  baseDamage: 8,  attackSpeed: 1.2, color: Color(0xFFaaaaaa)),
  WeaponInfo(type: WeaponType.orbSword,    name: 'Орб. меч', emoji: '🌀', baseDamage: 5,  attackSpeed: 0.8, color: Color(0xFF9b59b6)),
  WeaponInfo(type: WeaponType.scythPoison, name: 'Коса+яд',  emoji: '☠',  baseDamage: 6,  attackSpeed: 1.0, hasDot: true,  dotDuration: 3, color: Color(0xFF27ae60)),
  WeaponInfo(type: WeaponType.bow,         name: 'Лук',       emoji: '🏹', baseDamage: 4,  attackSpeed: 1.0, color: Color(0xFFe67e22)),
  WeaponInfo(type: WeaponType.spear,       name: 'Копьё',     emoji: '🗡', baseDamage: 7,  attackSpeed: 0.9, color: Color(0xFFc0392b)),
  WeaponInfo(type: WeaponType.hammer,      name: 'Молот',     emoji: '🔨', baseDamage: 12, attackSpeed: 0.5, isAoe: true,   color: Color(0xFFe74c3c)),
  WeaponInfo(type: WeaponType.laser,       name: 'Лазер',     emoji: '⚡', baseDamage: 5,  attackSpeed: 0.9, color: Color(0xFF3498db)),
  WeaponInfo(type: WeaponType.katana,      name: 'Катана',    emoji: '🗹', baseDamage: 7,  attackSpeed: 1.3, color: Color(0xFFe74c3c)),
  WeaponInfo(type: WeaponType.touch,       name: 'Касание',   emoji: '👊', baseDamage: 10, attackSpeed: 0.6, maxHp: 200,    color: Color(0xFF95a5a6)),
  WeaponInfo(type: WeaponType.staff,       name: 'Посох',     emoji: '🔥', baseDamage: 6,  attackSpeed: 0.9, hasDot: true,  dotDuration: 4, color: Color(0xFFe67e22)),
];

class FighterConfig {
  final String name;
  final ShapeInfo shape;
  final WeaponInfo weapon;
  final bool isBot;
  const FighterConfig({required this.name, required this.shape,
    required this.weapon, this.isBot = false});
}