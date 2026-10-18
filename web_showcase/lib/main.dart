import 'package:flutter/material.dart';

void main() => runApp(const AllflowDemo());

const blue = Color(0xFF007AFF);
const ink = Color(0xFF1F1F26);
const muted = Color(0xFF626268);
const surface = Color(0xFFF2F2F7);

class DemoTask {
  DemoTask(this.name, this.category, this.due, {this.done = false});
  final String name;
  final String category;
  final String due;
  bool done;
}

class AllflowDemo extends StatelessWidget {
  const AllflowDemo({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ALLFLOW · Web Demo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: surface),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int currentTab = 0;
  int selectedDate = DateTime.now().day;
  String filter = '全部';
  final controller = TextEditingController();
  final tasks = <DemoTask>[
    DemoTask('完成数据结构实验报告', '学习', '今天 20:00'),
    DemoTask('给导师回邮件', '工作', '今天 16:00'),
    DemoTask('取快递（菜鸟驿站）', '生活', '今天 21:00'),
    DemoTask('晨跑 3 公里', '健康', '今天 07:30', done: true),
    DemoTask('英语四级模拟卷', '学习', '明天 09:00'),
    DemoTask('产品设计课小组汇报', '学习', '明天 14:00'),
    DemoTask('实习简历第二版', '工作', '周五 22:00'),
  ];

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  void capture() => showModalBottomSheet<void>(
    context: context, showDragHandle: true, isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.viewInsetsOf(sheet).bottom + 26),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('快速记录', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('演示模式不会调用真实 AI 或云同步。', style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 20),
        TextField(controller: controller, autofocus: true, maxLines: 3,
          decoration: InputDecoration(hintText: '写下接下来要做的事', filled: true,
            fillColor: surface, border: OutlineInputBorder(borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(12)))),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () {
          final title = controller.text.trim();
          if (title.isEmpty) return;
          setState(() { tasks.insert(0, DemoTask(title, '其他', '待安排')); currentTab = 0; filter = '全部'; });
          controller.clear();
          Navigator.pop(sheet);
        }, child: const Text('添加任务'))),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Column(children: [
        const SizedBox(height: 15),
        Container(width: 115, height: 5, decoration: BoxDecoration(color: Colors.black12,
          borderRadius: BorderRadius.circular(9))),
        Container(margin: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(color: const Color(0xFFE8F2FF),
            borderRadius: BorderRadius.circular(12)),
          child: const Row(children: [
            Icon(Icons.info_outline_rounded, color: blue, size: 17),
            SizedBox(width: 9),
            Expanded(child: Text('Flutter Web · 示例数据 · 无后端连接',
              style: TextStyle(color: Color(0xFF29639A), fontSize: 11))),
          ])),
        Expanded(child: switch(currentTab) {
          0 => inbox(),
          1 => calendar(),
          _ => spaces(),
        }),
        SafeArea(top: false, child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: const BoxDecoration(color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE5E5EA)))),
          child: Row(children: [
            nav(0, '收集箱', Icons.inbox_outlined),
            nav(1, '日历', Icons.calendar_month_outlined),
            nav(2, '空间', Icons.groups_outlined),
          ]),
        )),
      ]),
    )),
    floatingActionButton: currentTab == 0 ? FloatingActionButton.small(
      onPressed: capture, backgroundColor: blue,
      foregroundColor: Colors.white, child: const Icon(Icons.add)) : null,
  );

  Widget nav(int i, String label, IconData icon) => Expanded(child: InkWell(
    onTap: () => setState(() => currentTab = i),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: currentTab == i ? blue : muted),
      const SizedBox(height: 5),
      Text(label, style: TextStyle(fontSize: 11,
        color: currentTab == i ? blue : muted)),
    ]),
  ));

  Widget header(String code, String title) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(code, style: const TextStyle(color: blue, letterSpacing: 1.5,
        fontWeight: FontWeight.w700, fontSize: 10)),
      const SizedBox(height: 11),
      Text(title, style: const TextStyle(color: ink, fontSize: 31,
        fontWeight: FontWeight.w700)),
    ]);

  BoxDecoration panel() => BoxDecoration(color: Colors.white,
    borderRadius: BorderRadius.circular(18));

  Widget taskRow(DemoTask item) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: panel(),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => item.done = !item.done),
      child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        Icon(item.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: item.done ? const Color(0xFF34C759) : const Color(0xFFADB1B9)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name, style: TextStyle(fontSize: 14, color: item.done ? muted : ink,
            fontWeight: FontWeight.w500,
            decoration: item.done ? TextDecoration.lineThrough : null)),
          const SizedBox(height: 5),
          Text(item.category + ' · ' + item.due,
            style: const TextStyle(color: muted, fontSize: 11)),
        ])),
      ])),
    ),
  );

  Widget inbox() {
    final done = tasks.where((t) => t.done).length;
    final visible = tasks.where((t) => filter == '全部' ||
      (filter == '未完成' ? !t.done : t.done));
    return ListView(padding: const EdgeInsets.all(23), children: [
      header('ALLFLOW / INBOX', '你的收集箱'),
      const SizedBox(height: 8),
      const Text('把分散的计划，变成清晰的下一步。', style: TextStyle(color: muted, fontSize: 13)),
      const SizedBox(height: 25),
      Container(decoration: panel(), padding: const EdgeInsets.all(23),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('任务完成进度', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
          const SizedBox(height: 13),
          Text(done.toString() + ' / ' + tasks.length.toString(),
            style: const TextStyle(color: blue, fontSize: 39, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: done / tasks.length, color: blue,
            minHeight: 7, backgroundColor: surface, borderRadius: BorderRadius.circular(5)),
        ])),
      const SizedBox(height: 25),
      const Text('近期任务', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Wrap(spacing: 5, children: [
        for(final name in ['全部','未完成','已完成'])
          ChoiceChip(label: Text(name, style: const TextStyle(fontSize: 11)),
            showCheckmark: false, selected: filter == name,
            onSelected: (_) => setState(() => filter = name)),
      ]),
      const SizedBox(height: 13),
      for(final task in visible) taskRow(task),
      const SizedBox(height: 60),
    ]);
  }

  Widget calendar() {
    final now = DateTime.now();
    final offset = DateTime(now.year, now.month, 1).weekday - 1;
    final count = DateTime(now.year, now.month + 1, 0).day;
    return ListView(padding: const EdgeInsets.all(23), children: [
      header('ALLFLOW / CALENDAR',
        now.year.toString() + ' 年 ' + now.month.toString() + ' 月'),
      const SizedBox(height: 22),
      Container(decoration: panel(), padding: const EdgeInsets.all(18),
        child: Column(children: [
          const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for(final n in ['一','二','三','四','五','六','日'])
              Text(n, style: TextStyle(color: muted, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, mainAxisSpacing: 7),
            itemCount: offset + count,
            itemBuilder: (context, index) {
              if(index < offset) return const SizedBox.shrink();
              final d = index - offset + 1;
              final chosen = selectedDate == d;
              return InkWell(onTap: () => setState(() => selectedDate = d),
                child: Container(alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: chosen ? blue : Colors.transparent),
                  child: Text(d.toString(),
                    style: TextStyle(color: chosen ? Colors.white : ink))));
            }),
        ])),
      const SizedBox(height: 26),
      const Text('待办安排', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 15),
      for(final t in tasks.where((t) => !t.done).take(3)) taskRow(t),
    ]);
  }

  Widget spaces() => ListView(padding: const EdgeInsets.all(23), children: [
    header('ALLFLOW / SPACES', '协作空间'),
    const SizedBox(height: 8),
    const Text('团队与共享任务的演示界面', style: TextStyle(color: muted, fontSize: 13)),
    const SizedBox(height: 25),
    for(final entry in [('软件工程 2 班','42 位成员'),('毕设小组','4 位成员')])
      Container(margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(21),
        decoration: panel(), child: Row(children: [
          const Icon(Icons.groups_2_outlined, color: blue, size: 31),
          const SizedBox(width: 17),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.$1, style: const TextStyle(color: ink, fontSize: 16,
              fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(entry.$2, style: const TextStyle(color: muted, fontSize: 12)),
          ]),
        ])),
    const SizedBox(height: 14),
    const Text('不开放真实协作、账号或云同步。', style: TextStyle(color: muted, fontSize: 12)),
  ]);
}
