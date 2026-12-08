import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'data.dart';

late SharedPreferences prefs;
late Directory dir;
late AudioPlayer player;
final notes = FlutterLocalNotificationsPlugin();
const green = Color(0xFF12463B), gold = Color(0xFFC9A24B), mist = Color(0xFFEEF4EF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(androidNotificationChannelId: 'noor.audio', androidNotificationChannelName: 'التلاوة', androidNotificationOngoing: true);
  player = AudioPlayer();
  prefs = await SharedPreferences.getInstance();
  dir = await getApplicationDocumentsDirectory();
  await notes.initialize(const InitializationSettings(android: AndroidInitializationSettings('ic_stat')));
  if (prefs.getBool('notify') ?? false) schedule();
  runApp(MaterialApp(
    title: 'نور',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green, secondary: gold, surface: mist),
      appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white, centerTitle: true),
    ),
    builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const Home(),
  ));
}

Future<void> schedule() async {
  await notes.cancelAll();
  final now = DateTime.now();
  var t = DateTime(now.year, now.month, now.day, now.hour, now.minute < 30 ? 30 : 60);
  for (var i = 0; i < 336; i++) {
    final list = t.hour < 12 ? morning : evening;
    final body = list[i % list.length];
    await notes.zonedSchedule(i, t.hour < 12 ? 'أذكار الصباح' : 'أذكار المساء', body,
        tz.TZDateTime.from(t.toUtc(), tz.UTC),
        NotificationDetails(android: AndroidNotificationDetails('adhkar', 'الأذكار', styleInformation: BigTextStyleInformation(body))),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
    t = t.add(const Duration(minutes: 30));
  }
}

void go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
void toast(BuildContext c, String s) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));
Widget page(String title, Widget body) => Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: body), bottomNavigationBar: const MiniPlayer());

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  Widget tile(IconData i, String t, VoidCallback f) => Card(
      color: Colors.white,
      child: InkWell(onTap: f, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(i, size: 42, color: gold), const SizedBox(height: 8), Text(t, style: const TextStyle(fontSize: 17, color: green)),
      ])));

  @override
  Widget build(BuildContext c) => page('نور', ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(color: green, borderRadius: BorderRadius.vertical(top: Radius.circular(120), bottom: Radius.circular(16))),
          child: const Text('﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, height: 2)),
        ),
        GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.3, children: [
          tile(Icons.headphones, 'القرآن الكريم', () => go(c, const Reciters())),
          tile(Icons.wb_sunny, 'أذكار الصباح', () => go(c, const Texts('أذكار الصباح', morning))),
          tile(Icons.nights_stay, 'أذكار المساء', () => go(c, const Texts('أذكار المساء', evening))),
          tile(Icons.volunteer_activism, 'الأدعية', () => go(c, const Texts('الأدعية', duas))),
          tile(Icons.touch_app, 'التسبيح', () => go(c, const Tasbeeh())),
          tile(Icons.mosque, 'أوقات الصلاة', () => go(c, const Prayer())),
        ]),
        SwitchListTile(
          title: const Text('تذكير بالأذكار كل نصف ساعة'),
          value: prefs.getBool('notify') ?? false,
          onChanged: (v) async {
            if (v) {
              final ok = await notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
              if (ok == false) return;
            }
            await prefs.setBool('notify', v);
            setState(() {});
            v ? await schedule() : await notes.cancelAll();
          },
        ),
        TextButton(onPressed: () => go(c, page('سياسة الخصوصية', const SingleChildScrollView(padding: EdgeInsets.all(20), child: Text(privacy, style: TextStyle(fontSize: 17, height: 1.9))))), child: const Text('سياسة الخصوصية')),
        const Text('المطور: بلال 🇮🇶\nالإصدار 1.1', textAlign: TextAlign.center),
      ]));
}

class Texts extends StatelessWidget {
  final String title;
  final List<String> items;
  const Texts(this.title, this.items, {super.key});
  @override
  Widget build(BuildContext c) => page(title, ListView(padding: const EdgeInsets.all(12), children: [
        for (final s in items) Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(18), child: Text(s, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, height: 2))))
      ]));
}

class Reciters extends StatefulWidget {
  const Reciters({super.key});
  @override
  State<Reciters> createState() => _Reciters();
}

class _Reciters extends State<Reciters> {
  List items = [];
  String q = '';
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  void parse(String s) => items = [
        for (final r in jsonDecode(s)['reciters'])
          for (final m in r['moshaf'])
            {'id': m['id'], 'name': r['name'], 'type': m['name'], 'server': m['server'], 'list': (m['surah_list'] as String).split(',').map(int.parse).toList()}
      ];

  Future<void> load() async {
    final old = prefs.getString('reciters');
    if (old != null) parse(old);
    try {
      final r = await http.get(Uri.parse('https://mp3quran.net/api/v3/reciters?language=ar')).timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) {
        parse(utf8.decode(r.bodyBytes));
        await prefs.setString('reciters', utf8.decode(r.bodyBytes));
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext c) {
    final f = items.where((e) => e['name'].contains(q)).toList();
    return page('القراء', Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'ابحث عن قارئ', prefixIcon: Icon(Icons.search)))),
      Expanded(
          child: items.isEmpty
              ? Center(child: loading ? const CircularProgressIndicator() : TextButton(onPressed: () { setState(() => loading = true); load(); }, child: const Text('تحقق من الإنترنت ثم اضغط للمحاولة')))
              : ListView.builder(itemCount: f.length, itemBuilder: (_, i) => ListTile(title: Text(f[i]['name']), subtitle: Text(f[i]['type']), leading: const Icon(Icons.mic, color: gold), onTap: () => go(c, Surahs(f[i]))))),
    ]));
  }
}

class Surahs extends StatefulWidget {
  final Map r;
  const Surahs(this.r, {super.key});
  @override
  State<Surahs> createState() => _Surahs();
}

class _Surahs extends State<Surahs> {
  final busy = <int, double?>{};
  List<int> get list => widget.r['list'];
  File file(int n) => File('${dir.path}/${widget.r['id']}_$n.mp3');
  String url(int n) => '${widget.r['server']}${'$n'.padLeft(3, '0')}.mp3';

  Future<void> download(int n) async {
    setState(() => busy[n] = null);
    final part = File('${file(n).path}.part');
    final client = http.Client();
    try {
      final res = await client.send(http.Request('GET', Uri.parse(url(n))));
      if (res.statusCode != 200) throw Exception();
      final out = part.openWrite();
      var got = 0;
      try {
        await for (final chunk in res.stream.timeout(const Duration(seconds: 30))) {
          out.add(chunk);
          got += chunk.length;
          final total = res.contentLength;
          if (mounted && total != null) setState(() => busy[n] = got / total);
        }
      } finally {
        await out.close();
      }
      if (res.contentLength != null && got != res.contentLength) throw Exception();
      await part.rename(file(n).path);
    } catch (_) {
      if (await part.exists()) await part.delete();
      if (mounted) toast(context, 'تعذر التحميل، حاول مرة أخرى');
    }
    client.close();
    if (mounted) setState(() => busy.remove(n));
  }

  Future<void> play(int n) async {
    try {
      final sources = [
        for (final s in list)
          AudioSource.uri(file(s).existsSync() ? file(s).uri : Uri.parse(url(s)),
              tag: MediaItem(id: '${widget.r['id']}_$s', title: 'سورة ${surahs[s - 1]}', artist: widget.r['name']))
      ];
      await player.setAudioSource(ConcatenatingAudioSource(children: sources), initialIndex: list.indexOf(n));
      player.play();
    } catch (_) {
      if (mounted) toast(context, 'تعذر التشغيل، تحقق من الإنترنت');
    }
  }

  @override
  Widget build(BuildContext c) => page(widget.r['name'], ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final n = list[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: green, foregroundColor: Colors.white, child: Text('$n')),
          title: Text('سورة ${surahs[n - 1]}'),
          onTap: () {
            play(n);
            go(c, const PlayerPage());
          },
          trailing: busy.containsKey(n)
              ? CircularProgressIndicator(value: busy[n])
              : file(n).existsSync()
                  ? IconButton(tooltip: 'حذف التحميل', icon: const Icon(Icons.download_done, color: gold), onPressed: () => setState(() => file(n).deleteSync()))
                  : IconButton(tooltip: 'تحميل', icon: const Icon(Icons.download), onPressed: () => download(n)),
        );
      }));
}

Widget playButton(double size) => StreamBuilder<PlayerState>(
    stream: player.playerStateStream,
    builder: (_, s) {
      final on = s.data?.playing ?? false;
      return IconButton(iconSize: size, color: green, icon: Icon(on ? Icons.pause_circle : Icons.play_circle), onPressed: () => on ? player.pause() : player.play());
    });

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext c) => StreamBuilder<SequenceState?>(
      stream: player.sequenceStateStream,
      builder: (_, s) {
        final m = s.data?.currentSource?.tag as MediaItem?;
        if (m == null) return const SizedBox.shrink();
        return Material(color: Colors.white, child: SafeArea(child: ListTile(title: Text(m.title), subtitle: Text(m.artist ?? ''), trailing: playButton(36), onTap: () => go(c, const PlayerPage()))));
      });
}

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
      appBar: AppBar(title: const Text('المشغل')),
      body: StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (_, s) {
            final m = player.sequenceState?.currentSource?.tag as MediaItem?;
            final total = player.duration ?? Duration.zero;
            final pos = s.data ?? Duration.zero;
            String f(Duration d) => d.toString().split('.').first;
            return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.menu_book, size: 120, color: gold),
              Text(m?.title ?? '...', style: const TextStyle(fontSize: 28, color: green)),
              Text(m?.artist ?? ''),
              Slider(max: total.inMilliseconds.toDouble() + 1, value: pos.inMilliseconds.clamp(0, total.inMilliseconds).toDouble(), onChanged: (v) => player.seek(Duration(milliseconds: v.toInt()))),
              Text('${f(total)} / ${f(pos)}'),
              Row(textDirection: TextDirection.ltr, mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(iconSize: 42, icon: const Icon(Icons.skip_previous), onPressed: player.seekToPrevious),
                playButton(72),
                IconButton(iconSize: 42, icon: const Icon(Icons.skip_next), onPressed: player.seekToNext),
              ]),
            ]);
          }));
}

class Tasbeeh extends StatefulWidget {
  const Tasbeeh({super.key});
  @override
  State<Tasbeeh> createState() => _Tasbeeh();
}

class _Tasbeeh extends State<Tasbeeh> {
  static const words = ['سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله', 'أستغفر الله', 'اللهم صل على محمد'];
  int w = prefs.getInt('word') ?? 0;
  int get n => prefs.getInt('count$w') ?? 0;
  Future<void> set(int v) async {
    final saving = prefs.setInt('count$w', v);
    setState(() {});
    await saving;
  }

  @override
  Widget build(BuildContext c) => page('التسبيح', Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        DropdownButton<int>(value: w, items: [for (var i = 0; i < words.length; i++) DropdownMenuItem(value: i, child: Text(words[i]))], onChanged: (v) { prefs.setInt('word', v!); setState(() => w = v); }),
        GestureDetector(
          onTap: () {
            (n + 1) % 33 == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
            set(n + 1);
          },
          child: CircleAvatar(radius: 115, backgroundColor: gold, child: CircleAvatar(radius: 107, backgroundColor: green, child: Text('$n', style: const TextStyle(fontSize: 64, color: Colors.white)))),
        ),
        Text('الدورات (٣٣): ${n ~/ 33}'),
        OutlinedButton(onPressed: () => showDialog(context: c, builder: (d) => AlertDialog(title: const Text('تصفير العداد؟'), actions: [
              TextButton(onPressed: () => Navigator.pop(d), child: const Text('إلغاء')),
              TextButton(onPressed: () { Navigator.pop(d); set(0); }, child: const Text('تصفير')),
            ])), child: const Text('تصفير')),
      ]));
}

class Prayer extends StatefulWidget {
  const Prayer({super.key});
  @override
  State<Prayer> createState() => _Prayer();
}

class _Prayer extends State<Prayer> {
  final city = TextEditingController(text: prefs.getString('city') ?? 'Baghdad, Iraq');
  Map? times;
  String info = '';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { times = null; info = 'جارٍ التحميل...'; });
    try {
      final d = DateTime.now();
      final r = await http.get(Uri.https('api.aladhan.com', '/v1/timingsByAddress/${d.day}-${d.month}-${d.year}', {'address': city.text})).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) throw Exception();
      times = jsonDecode(r.body)['data']['timings'];
      info = '';
      await prefs.setString('city', city.text);
    } catch (_) {
      info = 'تعذر جلب الأوقات. تحقق من الإنترنت واسم المدينة.';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) => page('أوقات الصلاة', ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: city, onSubmitted: (_) => load(), decoration: InputDecoration(labelText: 'المدينة، الدولة', suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: load))),
        Text(info),
        if (times != null)
          for (final e in {'Fajr': 'الفجر', 'Sunrise': 'الشروق', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء'}.entries)
            Card(color: Colors.white, child: ListTile(title: Text(e.value), trailing: Text('${times![e.key]}', style: const TextStyle(fontSize: 20)))),
      ]));
}
