import pathlib as p
f = p.Path('lib/main.dart'); s = f.read_text()
def rep(old, new):
    global s
    assert old in s, 'missing: ' + old
    s = s.replace(old, new, 1)
rep("import 'data.dart';", "import 'data.dart';\nimport 'ui.dart';")
rep('home: const Home(),', 'home: const Splash(),')
rep('MaterialPageRoute(builder: (_) => w)', 'PageRouteBuilder(pageBuilder: (_, __, ___) => w, transitionsBuilder: (_, a, __, ch) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .08), end: Offset.zero).animate(a), child: ch)))')
rep('leading: const Icon(Icons.mic, color: gold)', 'leading: const Face(22)')
rep("leading: CircleAvatar(backgroundColor: green, foregroundColor: Colors.white, child: Text('$n')),", 'leading: const CircleAvatar(backgroundColor: green, child: Icon(Icons.menu_book, color: gold)),')
rep('const Icon(Icons.menu_book, size: 120, color: gold),', 'const Face(70),')
f.write_text(s)
