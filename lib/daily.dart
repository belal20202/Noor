import 'package:flutter/material.dart';
import 'main.dart';

const life = <String, List<String>>{
  'بعد الصلاة': ['أستغفر الله (٣ مرات)', 'اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام', 'سبحان الله (٣٣)، الحمد لله (٣٣)، الله أكبر (٣٣)'],
  'النوم والاستيقاظ': ['عند النوم: باسمك اللهم أموت وأحيا', 'عند الاستيقاظ: الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور'],
  'الطعام': ['قبل الأكل: بسم الله', 'بعد الأكل: الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة'],
  'البيت والمسجد': ['عند الخروج: بسم الله، توكلت على الله، ولا حول ولا قوة إلا بالله', 'دخول المسجد: اللهم افتح لي أبواب رحمتك', 'الخروج من المسجد: اللهم إني أسألك من فضلك'],
  'السفر': ['سبحان الذي سخر لنا هذا وما كنا له مقرنين، وإنا إلى ربنا لمنقلبون'],
};

class Daily extends StatelessWidget {
  const Daily({super.key});
  @override
  Widget build(BuildContext c) {
    final d = DateTime.now();
    return page('يومي', ListView(children: [
      ListTile(leading: const Icon(Icons.mosque, color: gold), title: const Text('صلواتي اليوم'), onTap: () => go(c, Checks('صلواتي اليوم', 'pray_${d.year}-${d.month}-${d.day}', const ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']))),
      ListTile(leading: const Icon(Icons.menu_book, color: gold), title: const Text('ختمة القرآن'), onTap: () => go(c, Checks('ختمة القرآن', 'khatma', List.generate(30, (i) => 'الجزء ${i + 1}')))),
      const Divider(),
      for (final e in life.entries)
        ListTile(leading: const Icon(Icons.auto_awesome, color: gold), title: Text('أذكار ${e.key}'), onTap: () => go(c, Texts('أذكار ${e.key}', e.value))),
    ]));
  }
}

class Checks extends StatefulWidget {
  final String title, id;
  final List<String> items;
  const Checks(this.title, this.id, this.items, {super.key});
  @override
  State<Checks> createState() => _Checks();
}

class _Checks extends State<Checks> {
  late final done = (prefs.getStringList(widget.id) ?? []).toSet();
  void save() {
    prefs.setStringList(widget.id, done.toList());
    setState(() {});
  }

  @override
  Widget build(BuildContext c) => page(widget.title, ListView(children: [
        LinearProgressIndicator(value: done.length / widget.items.length, minHeight: 8),
        for (final s in widget.items)
          CheckboxListTile(title: Text(s), value: done.contains(s), onChanged: (v) {
            v! ? done.add(s) : done.remove(s);
            save();
          }),
        TextButton(onPressed: () { done.clear(); save(); }, child: const Text('البدء من جديد')),
      ]));
}
