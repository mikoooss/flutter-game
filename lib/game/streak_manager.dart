import 'package:shared_preferences/shared_preferences.dart';

class StreakManager {
  static const _k1 = 'streak_p1';
  static const _k2 = 'streak_p2';

  static int streak1 = 0;
  static int streak2 = 0;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    streak1 = p.getInt(_k1) ?? 0;
    streak2 = p.getInt(_k2) ?? 0;
  }

  static Future<void> player1Won() async {
    streak1++;
    streak2 = 0;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_k1, streak1);
    await p.setInt(_k2, 0);
  }

  static Future<void> player2Won() async {
    streak2++;
    streak1 = 0;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_k2, streak2);
    await p.setInt(_k1, 0);
  }

  static Future<void> reset() async {
    streak1 = 0;
    streak2 = 0;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_k1, 0);
    await p.setInt(_k2, 0);
  }
}