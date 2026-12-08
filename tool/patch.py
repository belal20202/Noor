import pathlib as p, re
f = p.Path('lib/main.dart'); s = f.read_text()
def rep(old, new, count=1):
    global s
    assert s.count(old) >= 1, 'missing: ' + old
    s = s.replace(old, new, count)
if "import 'settings.dart';" not in s:
    rep("import 'data.dart';", "import 'data.dart';\nimport 'settings.dart';")
    rep('runApp(MaterialApp(', 'runApp(ValueListenableBuilder<bool>(valueListenable: dark, builder: (_, night, __) => MaterialApp(\n    themeMode: night ? ThemeMode.dark : ThemeMode.light,\n    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: Brightness.dark, secondary: gold)),')
    rep('home: const Home(),\n  ));', 'home: const Home(),\n  )));\n  if (prefs.getBool(\'adhan\') ?? false) scheduleAdhan();')
    rep('surface: mist)', 'surface: mist, surfaceContainerLow: Colors.white)')
    rep('await notes.cancelAll();\n  final now', 'for (var i = 0; i < 336; i++) {\n    await notes.cancel(i);\n  }\n  final now')
    rep('v ? await schedule() : await notes.cancelAll();', 'if (v) {\n              await schedule();\n            } else {\n              for (var i = 0; i < 336; i++) {\n                await notes.cancel(i);\n              }\n            }')
    rep('Card(\n      color: Colors.white,', 'Card(')
    rep('Card(color: Colors.white, ', 'Card(', -1)
    rep('Material(color: Colors.white, ', 'Material(')
    rep('fontSize: 17, color: green', 'fontSize: 17')
    rep('fontSize: 28, color: green', 'fontSize: 28')
    rep('color: green, icon:', 'color: gold, icon:')
    rep('go(c, const Prayer())),\n', "go(c, const Prayer())),\n          tile(Icons.savings, 'زكاتي', () => go(c, const Zakaty())),\n          tile(Icons.settings, 'الإعدادات', () => go(c, const Settings())),\n")
d = p.Path('lib/daily.dart')
if d.exists():
    d.write_text(re.sub(r".*Text\('حاسبة الزكاة'\), onTap.*\n", '', d.read_text()))
    if "import 'daily.dart';" not in s:
        rep("import 'data.dart';", "import 'data.dart';\nimport 'daily.dart';")
        rep("go(c, const Prayer())),\n", "go(c, const Prayer())),\n          tile(Icons.today, 'يومي', () => go(c, const Daily())),\n")
f.write_text(s)
m = p.Path('tool/setup.py'); t = m.read_text()
if 'SCHEDULE_EXACT_ALARM' not in t:
    m.write_text(t.replace("'RECEIVE_BOOT_COMPLETED'", "'RECEIVE_BOOT_COMPLETED','SCHEDULE_EXACT_ALARM'"))
