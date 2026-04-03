import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'l10n/app_strings.dart';
import 'screens/menu_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const FigureFightApp());
}

class FigureFightApp extends StatefulWidget {
  const FigureFightApp({super.key});

  static FigureFightAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<FigureFightAppState>();

  @override
  State<FigureFightApp> createState() => FigureFightAppState();
}

class FigureFightAppState extends State<FigureFightApp> {
  AppLanguage _lang = AppLanguage.ru;
  AppLanguage get lang => _lang;

  void setLanguage(AppLanguage l) => setState(() => _lang = l);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Figure Fight',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: MenuScreen(lang: _lang),
    );
  }
}