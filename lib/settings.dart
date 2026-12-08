import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;
import 'main.dart';

final dark = ValueNotifier<bool>(prefs.getBool('dark') ?? false);

AndroidFlutterLocalNotificationsPlugin? get android => notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

Future<void> cancelAdhan() async {
  for (var i = 1000; i < 1070; i++) {
    await notes.cancel(i);
  }
}

Future<bool> scheduleAdhan() async {
  try {
    const names = {'Fajr': 'الفجر', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء'};
    final now = DateTime.now();
    final list = <MapEntry<DateTime, String>>[];
    for (var m = 0; m < 2; m++) {
      final d = DateTime(now.year, now.month + m);
      final r = await http.get(Uri.https('api.aladhan.com', '/v1/calendarByAddress/${d.year}/${d.month}', {'address': prefs.getString('city') ?? 'Baghdad, Iraq', 'iso8601': 'true'})).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return false;
      for (final day in jsonDecode(r.body)['data']) {
        for (final e in names.entries) {
          final t = DateTime.parse((day['timings'][e.key] as String).split(' ').first);
          if (t.isAfter(now)) list.add(MapEntry(t, e.value));
        }
      }
    }
    final exact = await android?.canScheduleExactNotifications() ?? false;
    await cancelAdhan();
    var id = 1000;
    for (final p in list.take(70)) {
      await notes.zonedSchedule(id++, 'حان وقت صلاة ${p.value}', 'حي على الصلاة', tz.TZDateTime.from(p.key.toUtc(), tz.UTC),
          const NotificationDetails(android: AndroidNotificationDetails('adhan', 'الأذان', importance: Importance.max, priority: Priority.high)),
          androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
    }
    return true;
  } catch (_) {
    return false;
  }
}

class Settings extends StatefulWidget {
  const Settings({super.key});
  @override
  State<Settings> createState() => _Settings();
}

class _Settings extends State<Settings> {
  final city = TextEditingController(text: prefs.getString('city') ?? 'Baghdad, Iraq');
  bool busy = false;

  Future<void> adhan(bool v) async {
    setState(() => busy = true);
    var ok = true;
    if (v) {
      ok = await android?.requestNotificationsPermission() ?? false;
      if (ok) {
        if (!(await android?.canScheduleExactNotifications() ?? false)) await android?.requestExactAlarmsPermission();
        await prefs.setString('city', city.text);
        ok = await scheduleAdhan();
      }
    } else {
      await cancelAdhan();
    }
    await prefs.setBool('adhan', v && ok);
    if (!mounted) return;
    setState(() => busy = false);
    if (v) toast(context, ok ? 'تم تفعيل إشعارات الأذان' : 'تعذر التفعيل: تحقق من الإنترنت والإذن واسم المدينة');
  }

  @override
  Widget build(BuildContext c) => page('الإعدادات', ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: city, decoration: const InputDecoration(labelText: 'مدينتك، الدولة')),
        SwitchListTile(title: const Text('إشعارات الأذان'), subtitle: const Text('بعد تغيير المدينة أطفئه ثم شغله'), value: prefs.getBool('adhan') ?? false, onChanged: busy ? null : adhan),
        SwitchListTile(title: const Text('الوضع الليلي'), value: dark.value, onChanged: (v) {
          prefs.setBool('dark', v);
          setState(() => dark.value = v);
        }),
      ]));
}

class Zakaty extends StatefulWidget {
  const Zakaty({super.key});
  @override
  State<Zakaty> createState() => _Zakaty();
}

class _Zakaty extends State<Zakaty> {
  double v(String k) => double.tryParse(prefs.getString('z_$k') ?? '') ?? 0;
  Widget field(String k, String label) => TextFormField(
      initialValue: prefs.getString('z_$k'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (s) {
        prefs.setString('z_$k', s);
        setState(() {});
      });

  @override
  Widget build(BuildContext c) {
    final price = v('price');
    final total = v('cash') + v('trade') + v('grams') * price - v('debt');
    return page('زكاتي', ListView(padding: const EdgeInsets.all(16), children: [
      field('price', 'سعر غرام الذهب عيار 24'),
      field('cash', 'النقود والمدخرات'),
      field('grams', 'الذهب المدخر (غرام عيار 24)'),
      field('trade', 'قيمة بضائع التجارة'),
      field('debt', 'ديون مستحقة عليك الآن'),
      const SizedBox(height: 24),
      Text(price <= 0 ? 'أدخل سعر الذهب' : total < price * 85 ? 'لم يبلغ مالك النصاب' : 'زكاتك: ${(total * 0.025).toStringAsFixed(0)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26)),
      const Text('النصاب على 85 غرام ذهب، وتجب بعد مرور سنة هجرية. في حلي الزينة والديون خلاف، فراجع أهل العلم.'),
    ]));
  }
}
