enum AppLanguage { ru, kz, en }

class S {
  final AppLanguage lang;
  const S(this.lang);

  static const _t = {
    'play1v1':    {'ru': 'ИГРАТЬ 1 НА 1',       'kz': '1-ге 1 ОЙЫН',         'en': 'PLAY 1v1'},
    'playBot':    {'ru': 'ПРОТИВ БОТА',      'kz': 'БОТҚА ҚАРСЫ',     'en': 'VS BOT'},
    'resetStreak':{'ru': 'СБРОС СТРИКА',          'kz': 'ЖОЛДЫ ТАСТАУ',         'en': 'RESET STREAK'},
    'streak':     {'ru': 'СТРИК',                 'kz': 'ЖОЛДАР',               'en': 'STREAK'},
    'selectTitle':{'ru': 'ВЫБОР БОЙЦОВ',          'kz': 'ЖАУЫНГЕР ТАҢДАУ',     'en': 'SELECT FIGHTERS'},
    'shape':      {'ru': 'ФОРМА:',                'kz': 'ПІШІН:',               'en': 'SHAPE:'},
    'weapon':     {'ru': 'ОРУЖИЕ:',               'kz': 'ҚАРУ:',                'en': 'WEAPON:'},
    'startFight': {'ru': 'НАЧАТЬ БОЙ',        'kz': 'СОҒЫСТЫ БАСТАУ',  'en': 'START FIGHT'},
    'player1':    {'ru': 'ИГРОК 1',               'kz': 'ОЙЫНШЫ 1',             'en': 'PLAYER 1'},
    'player2':    {'ru': 'ИГРОК 2',               'kz': 'ОЙЫНШЫ 2',             'en': 'PLAYER 2'},
    'bot':        {'ru': 'БОТ',                   'kz': 'БОТ',                  'en': 'BOT'},
    'victory':    {'ru': 'ПОБЕДА!',               'kz': 'ЖЕҢ!',                'en': 'VICTORY!'},
    'defeat':     {'ru': 'ВЫ ПРОИГРАЛИ!',         'kz': 'СІЗ ЖЕҢІЛДІҢІЗ!',     'en': 'YOU LOST!'},
    'playAgain':  {'ru': 'СЫГРАТЬ СНОВА',      'kz': 'ҚАЙТА ОЙНА',       'en': 'PLAY AGAIN'},
    'mainMenu':   {'ru': 'ГЛАВНОЕ МЕНЮ',      'kz': 'БАС МӘЗІР',       'en': 'MAIN MENU'},
    'fightStart': {'ru': 'БОЙ НАЧАЛСЯ!',       'kz': 'ШАЙ БАСТАЛДЫ!',    'en': 'FIGHT START!'},
    'draw':       {'ru': 'НИЧЬЯ',                 'kz': 'ТЕҢ',                 'en': 'DRAW'},
    'reset':      {'ru': 'СБРОС',                 'kz': 'ТАСТАУ',               'en': 'RESET'},
    'pause':      {'ru': 'ПАУЗА',              'kz': 'ҮЗІЛІС',            'en': 'PAUSE'},
    'fighting':   {'ru': 'БОЙ',               'kz': 'ШАЙ',               'en': 'FIGHT'},
    'end':        {'ru': 'КОНЕЦ',             'kz': 'СОҢЫ',              'en': 'END'},
    'won':        {'ru': 'ПОБЕДИЛ!',              'kz': 'ЖЕҢДІ!',               'en': 'WON!'},
    'subtitle':   {'ru': 'авто-бои пиксельных фигур', 'kz': 'пиксельді фигуралар шайы', 'en': 'pixel figure auto-battles'},
  };

  String get play1v1     => _t['play1v1']![lang.name]!;
  String get playBot     => _t['playBot']![lang.name]!;
  String get resetStreak => _t['resetStreak']![lang.name]!;
  String get streak      => _t['streak']![lang.name]!;
  String get selectTitle => _t['selectTitle']![lang.name]!;
  String get shape       => _t['shape']![lang.name]!;
  String get weapon      => _t['weapon']![lang.name]!;
  String get startFight  => _t['startFight']![lang.name]!;
  String get player1     => _t['player1']![lang.name]!;
  String get player2     => _t['player2']![lang.name]!;
  String get bot         => _t['bot']![lang.name]!;
  String get victory     => _t['victory']![lang.name]!;
  String get defeat      => _t['defeat']![lang.name]!;
  String get playAgain   => _t['playAgain']![lang.name]!;
  String get mainMenu    => _t['mainMenu']![lang.name]!;
  String get fightStart  => _t['fightStart']![lang.name]!;
  String get draw        => _t['draw']![lang.name]!;
  String get reset       => _t['reset']![lang.name]!;
  String get pause       => _t['pause']![lang.name]!;
  String get fighting    => _t['fighting']![lang.name]!;
  String get end         => _t['end']![lang.name]!;
  String get subtitle    => _t['subtitle']![lang.name]!;
  String won(String name) => '$name ${_t['won']![lang.name]!}';
}