import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../game/sound_manager.dart';

// ── КНОПКА ───────────────────────────────────────────────────────────────────

class PixelButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color borderColor;
  final Color textColor;

  const PixelButton({
    super.key, required this.label, required this.onPressed,
    this.borderColor = AppTheme.accent1, this.textColor = AppTheme.white,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) { setState(() => _pressed = false); SoundManager.playSelect(); widget.onPressed(); },
      onTapCancel: ()  => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: double.infinity,
        transform: _pressed ? (Matrix4.identity()..scaleByDouble(0.97, 0.97, 0.97, 1.0)) : Matrix4.identity(),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: _pressed ? AppTheme.bgLight : AppTheme.bgMid,
          border: Border.all(color: widget.borderColor, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(widget.label, textAlign: TextAlign.center,
          style: TextStyle(color: widget.textColor, fontSize: 15,
            fontWeight: FontWeight.bold, letterSpacing: 2, fontFamily: 'Courier')),
      ),
    );
  }
}

// ── РИСОВАЛЬЩИК ФИГУР ────────────────────────────────────────────────────────
// lookAngle: угол в радианах — направление к противнику (atan2)

class ShapePainter extends CustomPainter {
  final ShapeType shape;
  final Color color;
  final String weaponEmoji;
  final bool isAttacking;
  final bool isPoisoned;
  final double lookAngle; // 0 = смотрит вправо

  const ShapePainter({
    required this.shape,
    required this.color,
    required this.weaponEmoji,
    this.isAttacking = false,
    this.isPoisoned  = false,
    this.lookAngle   = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = min(cx, cy) * 0.72;

    final fillPaint = Paint()
      ..color = isPoisoned ? Color.lerp(color, Colors.green, 0.4)! : color
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = isAttacking ? Colors.white : Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAttacking ? 3.0 : 2.0;

    // Свечение при атаке
    if (isAttacking) {
      canvas.drawCircle(
        Offset(cx, cy), r + 9,
        Paint()
          ..color = color.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }

    // Форма тела
    switch (shape) {
      case ShapeType.circle:
        canvas.drawCircle(Offset(cx, cy), r, fillPaint);
        canvas.drawCircle(Offset(cx, cy), r, borderPaint);
        break;

      case ShapeType.square:
        final rect = Rect.fromCenter(
            center: Offset(cx, cy), width: r * 1.7, height: r * 1.7);
        canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)), fillPaint);
        canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)), borderPaint);
        break;

      case ShapeType.triangle:
        final path = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.9, cy + r * 0.6)
          ..lineTo(cx - r * 0.9, cy + r * 0.6)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, borderPaint);
        break;

      case ShapeType.hexagon:
        final path = Path();
        for (int i = 0; i < 6; i++) {
          final a  = pi / 180.0 * (60 * i - 30);
          final px = cx + r * cos(a);
          final py = cy + r * sin(a);
          i == 0 ? path.moveTo(px, py) : path.lineTo(px, py);
        }
        path.close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, borderPaint);
        break;
    }

    // ── Глаза: смотрят на противника через lookAngle ─────────────────────────
    //
    // Два глаза расположены перпендикулярно вектору взгляда.
    // Зрачки сдвинуты в сторону lookAngle — создаётся иллюзия взгляда.

    final eyeR    = r * 0.12;
    final pupilR  = r * 0.058;
    final eyeDist = r * 0.29; // расстояние от центра до каждого глаза
    final faceOff = r * 0.18; // смещение «лица» вперёд по направлению взгляда

    // Вектор направления взгляда
    final lookDx = cos(lookAngle);
    final lookDy = sin(lookAngle);
    // Перпендикуляр к вектору взгляда
    final perpX  = -lookDy;
    final perpY  =  lookDx;

    // Поправка для треугольника (глаза чуть выше)
    final triOff = shape == ShapeType.triangle ? -r * 0.14 : 0.0;

    // Базовый центр «лица»
    final faceCx = cx + lookDx * faceOff;
    final faceCy = cy + lookDy * faceOff + triOff;

    final eyeWhitePaint = Paint()..color = Colors.white;
    final pupilPaint    = Paint()..color = Colors.black;

    for (final side in [-1.0, 1.0]) {
      // Центр глазного белка
      final ex = faceCx + perpX * eyeDist * side;
      final ey = faceCy + perpY * eyeDist * side;

      // Зрачок смещён в сторону цели
      final px = ex + lookDx * eyeR * 0.42;
      final py = ey + lookDy * eyeR * 0.42;

      canvas.drawCircle(Offset(ex, ey), eyeR,   eyeWhitePaint);
      canvas.drawCircle(Offset(px, py), pupilR,  pupilPaint);
    }
  }

  @override
  bool shouldRepaint(ShapePainter old) =>
      old.isAttacking != isAttacking ||
      old.isPoisoned  != isPoisoned  ||
      old.lookAngle   != lookAngle   ||
      old.shape       != shape;
}

// ── HP BAR ───────────────────────────────────────────────────────────────────

class HpBar extends StatelessWidget {
  final double percent;
  final String label;
  final int current, max;
  final bool rightAlign;

  const HpBar({
    super.key, required this.percent, required this.label,
    required this.current, required this.max, this.rightAlign = false,
  });

  Color get _color {
    if (percent > 0.6) return AppTheme.hpGreen;
    if (percent > 0.3) return AppTheme.hpYellow;
    return AppTheme.hpRed;
  }

  @override
  Widget build(BuildContext context) {
    final nums = Text('$current/$max',
      style: const TextStyle(fontSize: 11, color: AppTheme.grey, fontFamily: 'Courier'));
    final lbl  = Text(label,
      style: const TextStyle(fontSize: 12, color: AppTheme.white,
        fontFamily: 'Courier', fontWeight: FontWeight.bold));

    return Column(
      crossAxisAlignment:
          rightAlign ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        rightAlign
            ? Row(mainAxisAlignment: MainAxisAlignment.end,
                children: [nums, const SizedBox(width: 6), lbl])
            : Row(children: [lbl, const SizedBox(width: 6), nums]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: percent.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppTheme.bgMid,
            color: _color,
          ),
        ),
      ],
    );
  }
}

// ── BADGE ────────────────────────────────────────────────────────────────────

class WeaponBadge extends StatelessWidget {
  final String label;
  final Color color;
  const WeaponBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.2),
      border: Border.all(color: color.withValues(alpha: 0.6)),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Text(label,
      style: TextStyle(fontSize: 10, color: color,
        fontFamily: 'Courier', fontWeight: FontWeight.bold)),
  );
}