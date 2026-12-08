import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'content.dart';
import 'daily.dart';
import 'main.dart';
import 'settings.dart';

class Face extends StatelessWidget {
  final double r;
  const Face(this.r, {super.key});
  @override
  Widget build(BuildContext c) => CircleAvatar(
      radius: r + 2,
      backgroundColor: gold,
      child: CircleAvatar(radius: r, backgroundColor: green, child: Text('👳‍♂️', style: TextStyle(fontSize: r))));
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _Splash();
}

class _Splash extends State<Splash> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home2()));
    });
  }

  @override
  Widget build(BuildContext c) => Scaffold(
      body: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF06231D), green])),
          child: Center(
              child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1600),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, w) => Opacity(opacity: v, child: Transform.scale(scale: .7 + v * .3, child: w)),
                  child: const Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.mosque, size: 110, color: gold),
                    Text('نور', style: TextStyle(fontSize: 56, color: Colors.white)),
                    Text('رفيق المسلم اليومي', style: TextStyle(color: gold, fontSize: 18)),
                    SizedBox(height: 32),
                    CircularProgressIndicator(color: gold),
                  ])))));
}

class Home2 extends StatefulWidget {
  const Home2({super.key});
  @override
  State<Home2> createState() => _Home2();
}

class _Home2 extends State<Home2> with SingleTickerProviderStateMixin {
  final pages = PageController(viewportFraction: .92);
  late final shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  Timer? timer;
  int slide = 0;
  static const slides = [
    ('القرآن الكريم', 'قراء كثيرون مع التحميل داخل التطبيق', Icons.menu_book, Color(0xFF12463B)),
    ('أوقات الصلاة', 'مع إشعارات الأذان', Icons.mosque, Color(0xFF1F4E79)),
    ('الأذكار والأدعية', 'متاحة بدون إنترنت', Icons.auto_awesome, Color(0xFF5B3A70)),
    ('التسبيح', 'عدادك محفوظ دائماً', Icons.touch_app, Color(0xFF8A4B2A)),
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (pages.hasClients) pages.animateToPage((slide + 1) % slides.length, duration: const Duration(milliseconds: 700), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    pages.dispose();
    shine.dispose();
    super.dispose();
  }

  Future<void> askExit() async {
    final yes = await showDialog<bool>(context: context, builder: (d) => AlertDialog(
        icon: const Icon(Icons.exit_to_app, color: gold),
        title: const Text('هل أنت متأكد من الإغلاق؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('البقاء')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('إغلاق')),
        ]));
    if (yes == true) {
      await player.stop();
      SystemNavigator.pop();
    }
  }

  Widget tile(String t, IconData i, Color color, Widget to) => Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => go(context, to),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(i, size: 40, color: const Color(0xFFFFE3A1)),
            const SizedBox(height: 8),
            Text(t, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
          ])));

  @override
  Widget build(BuildContext c) {
    final h = hadiths[DateTime.now().toUtc().difference(DateTime.utc(2026)).inDays.abs() % hadiths.length];
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) {
          if (!did) askExit();
        },
        child: Scaffold(
            body: SafeArea(
                child: ListView(padding: const EdgeInsets.all(14), children: [
          StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (_, s) => (s.data?.playing ?? false)
                  ? Center(child: GestureDetector(onTap: () => go(c, const PlayerPage()), child: const Padding(padding: EdgeInsets.only(bottom: 12), child: Face(30))))
                  : const SizedBox.shrink()),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    const Text('حديث اليوم', style: TextStyle(color: gold, fontSize: 16)),
                    Text('قال رسول الله ﷺ: «${h[0]}»', textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, height: 1.8)),
                    Text(h[1]),
                  ]))),
          const SizedBox(height: 12),
          SizedBox(
              height: 160,
              child: PageView(controller: pages, onPageChanged: (i) => setState(() => slide = i), children: [
                for (final s in slides)
                  Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: LinearGradient(colors: [s.$4, Color.lerp(s.$4, gold, .55)!])),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(s.$3, color: Colors.white, size: 46),
                        Text(s.$1, style: const TextStyle(color: Colors.white, fontSize: 22)),
                        Text(s.$2, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                      ]))
              ])),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < slides.length; i++)
              AnimatedContainer(duration: const Duration(milliseconds: 300), margin: const EdgeInsets.all(4), width: i == slide ? 22 : 8, height: 8, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8)))
          ]),
          const SizedBox(height: 8),
          GridView.extent(maxCrossAxisExtent: 190, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.2, children: [
            tile('القرآن الكريم', Icons.headphones, green, const Reciters()),
            tile('أذكار الصباح', Icons.wb_sunny, const Color(0xFF9A6A18), const Texts('أذكار الصباح', allMorning)),
            tile('أذكار المساء', Icons.nights_stay, const Color(0xFF2E3A6E), const Texts('أذكار المساء', allEvening)),
            tile('الأدعية', Icons.volunteer_activism, const Color(0xFF5B3A70), const Texts('الأدعية', allDuas)),
            tile('التسبيح', Icons.touch_app, const Color(0xFF8A4B2A), const Tasbeeh2()),
            tile('أوقات الصلاة', Icons.mosque, const Color(0xFF1F4E79), const Prayer()),
            tile('يومي', Icons.today, const Color(0xFF1D6B6B), const Daily()),
            tile('الإعدادات', Icons.settings, const Color(0xFF4A5560), const Settings()),
          ]),
          SwitchListTile(
              title: const Text('تذكير بالأذكار كل نصف ساعة'),
              value: prefs.getBool('notify') ?? false,
              onChanged: (v) async {
                if (v && await android?.requestNotificationsPermission() == false) return;
                await prefs.setBool('notify', v);
                setState(() {});
                if (v) {
                  await schedule();
                } else {
                  for (var i = 0; i < 336; i++) {
                    await notes.cancel(i);
                  }
                }
              }),
          TextButton(onPressed: () => go(c, page('سياسة الخصوصية', const SingleChildScrollView(padding: EdgeInsets.all(20), child: Text(longPrivacy, style: TextStyle(fontSize: 17, height: 1.8))))), child: const Text('سياسة الخصوصية')),
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFF06231D), borderRadius: BorderRadius.circular(22)),
              child: Column(children: [
                const Text('تم إنشاء التطبيق ليكون ذا فائدة لجميع المسلمين، وهو مجاني بالكامل وبدون إعلانات\nصنع في العراق 🇮🇶', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, height: 1.8)),
                const SizedBox(height: 10),
                AnimatedBuilder(
                    animation: shine,
                    builder: (_, child) => ShaderMask(
                        shaderCallback: (r) => LinearGradient(begin: Alignment(shine.value * 4 - 3, 0), end: Alignment(shine.value * 4 - 1, 0), tileMode: TileMode.mirror, colors: const [gold, Color(0xFFFFF4C2), Color(0xFFE09F3E)]).createShader(r),
                        child: child),
                    child: const Text('تطوير وتصميم بلال', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
              ])),
        ]))));
  }
}

class Tasbeeh2 extends StatefulWidget {
  const Tasbeeh2({super.key});
  @override
  State<Tasbeeh2> createState() => _Tasbeeh2();
}

class _Tasbeeh2 extends State<Tasbeeh2> {
  static const words = ['سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله', 'أستغفر الله', 'اللهم صل على محمد'];
  int w = prefs.getInt('word') ?? 0;
  bool down = false;
  int get n => prefs.getInt('count$w') ?? 0;

  @override
  Widget build(BuildContext c) => page('التسبيح', Center(
      child: SingleChildScrollView(
          child: Column(children: [
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          for (var i = 0; i < words.length; i++)
            ChoiceChip(label: Text(words[i]), selected: i == w, onSelected: (_) {
              prefs.setInt('word', i);
              setState(() => w = i);
            })
        ]),
        const SizedBox(height: 32),
        GestureDetector(
            onTapDown: (_) => setState(() => down = true),
            onTapCancel: () => setState(() => down = false),
            onTapUp: (_) {
              (n + 1) % 33 == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
              prefs.setInt('count$w', n + 1);
              setState(() => down = false);
            },
            child: AnimatedScale(
                scale: down ? .94 : 1,
                duration: const Duration(milliseconds: 90),
                child: SizedBox.square(
                    dimension: 260,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(value: (n % 33) / 33, strokeWidth: 12, color: gold, backgroundColor: gold.withAlpha(50)),
                      Container(
                          margin: const EdgeInsets.all(20),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFF1D7A66), green])),
                          child: Text('$n', style: const TextStyle(fontSize: 64, color: Colors.white))),
                    ])))),
        const SizedBox(height: 20),
        Text('الدورات: ${n ~/ 33}', style: const TextStyle(fontSize: 20)),
        TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('تصفير'),
            onPressed: () => showDialog(context: c, builder: (d) => AlertDialog(title: const Text('تصفير العداد؟'), actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: const Text('إلغاء')),
                  TextButton(onPressed: () {
                    Navigator.pop(d);
                    prefs.setInt('count$w', 0);
                    setState(() {});
                  }, child: const Text('تصفير')),
                ]))),
      ]))));
}
