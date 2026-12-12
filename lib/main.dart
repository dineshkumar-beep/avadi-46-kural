import 'package:flutter/material.dart';

void main() => runApp(const AvadiKuralApp());

class AvadiKuralApp extends StatelessWidget {
  const AvadiKuralApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Avadi 46 Kural',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF176B58),
            surface: const Color(0xFFF7F8F5),
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F8F5),
          fontFamily: 'Roboto',
        ),
        home: const HomePage(),
      );
}

class Grievance {
  Grievance({required this.title, required this.category, required this.area})
      : id = 'AV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        submittedAt = DateTime.now();

  final String id;
  final String title;
  final String category;
  final String area;
  final DateTime submittedAt;
  String status = 'Submitted';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  final List<Grievance> _reports = [
    Grievance(title: 'Street light not working', category: 'Street lights', area: 'Avadi, Ward 46')
      ..status = 'In progress',
    Grievance(title: 'Garbage collection request', category: 'Sanitation', area: 'Kamaraj Nagar')
      ..status = 'Submitted',
  ];

  Future<void> _newReport() async {
    final report = await showModalBottomSheet<Grievance>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const NewReportSheet(),
    );
    if (report != null && mounted) {
      setState(() => _reports.insert(0, report));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Report submitted • ${report.id}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _reportsPage(),
      const _InfoPage(
        icon: Icons.location_city_outlined,
        title: 'Avadi services',
        subtitle: 'Find civic services and useful local contacts.',
      ),
      const _InfoPage(
        icon: Icons.person_outline,
        title: 'Your profile',
        subtitle: 'Sign in will be available when account services are connected.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/wetheleaders.jpg',
              width: 68,
              height: 44,
              fit: BoxFit.cover,
              semanticLabel: 'We The Leaders — Lead The Change',
            ),
          ),
          const SizedBox(width: 11),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Avadi 46 Kural', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text('WE THE LEADER', style: TextStyle(fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w600)),
          ]),
        ]),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You’re all caught up.'))),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(child: pages[_tab]),
      floatingActionButton: _tab < 2
          ? FloatingActionButton.extended(
              onPressed: _newReport,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Report an issue'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment_rounded), label: 'My reports'),
          NavigationDestination(icon: Icon(Icons.apartment_outlined), selectedIcon: Icon(Icons.apartment_rounded), label: 'Services'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _dashboard() => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          _welcomeCard(),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Civic services', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            TextButton(onPressed: () => setState(() => _tab = 2), child: const Text('View all')),
          ]),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: const [
              _ServiceTile(icon: Icons.lightbulb_outline, title: 'Street lights', color: Color(0xFFFFF1D7)),
              _ServiceTile(icon: Icons.delete_outline, title: 'Sanitation', color: Color(0xFFE2F2EA)),
              _ServiceTile(icon: Icons.water_drop_outlined, title: 'Water supply', color: Color(0xFFE2F0FA)),
              _ServiceTile(icon: Icons.construction_outlined, title: 'Roads & drains', color: Color(0xFFF2E8FA)),
            ],
          ),
          const SizedBox(height: 25),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Recent reports', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('See all')),
          ]),
          const SizedBox(height: 4),
          if (_reports.isEmpty)
            const _EmptyReports()
          else
            ..._reports.take(2).map((report) => _ReportCard(report: report)),
        ],
      );

  Widget _welcomeCard() => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(colors: [Color(0xFF176B58), Color(0xFF23846B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(30)),
            child: const Text('AVADI • WARD 46', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          ),
          const SizedBox(height: 17),
          const Text('Your voice can\nmake a difference.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.2, fontWeight: FontWeight.w800)),
          const SizedBox(height: 9),
          const Text('Report a civic issue and follow its progress.', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 19),
          OutlinedButton.icon(
            onPressed: _newReport,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Submit a report'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
          ),
        ]),
      );

  Widget _reportsPage() => _reports.isEmpty
      ? const _EmptyReports()
      : ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 100), children: [
          const Text('My reports', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${_reports.length} reports submitted', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 18),
          ..._reports.map((report) => _ReportCard(report: report)),
        ]);
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.icon, required this.title, required this.color});
  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title reporting is available through “Report an issue”.'))),
          child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF176B58), size: 21)),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ])),
        ),
      );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});
  final Grievance report;

  @override
  Widget build(BuildContext context) {
    final active = report.status == 'In progress';
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: Padding(padding: const EdgeInsets.all(15), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFE8F3ED), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.assignment_outlined, color: Color(0xFF176B58))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(report.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 4),
          Text('${report.category} • ${report.area}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(height: 9),
          Row(children: [
            Container(width: 7, height: 7, decoration: BoxDecoration(color: active ? Colors.orange : const Color(0xFF176B58), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(report.status, style: TextStyle(fontSize: 11, color: active ? Colors.orange.shade800 : const Color(0xFF176B58), fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(report.id, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          ]),
        ])),
      ])),
    );
  }
}

class NewReportSheet extends StatefulWidget {
  const NewReportSheet({super.key});
  @override
  State<NewReportSheet> createState() => _NewReportSheetState();
}

class _NewReportSheetState extends State<NewReportSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _area = TextEditingController();
  String _category = 'Sanitation';
  static const _categories = ['Sanitation', 'Street lights', 'Water supply', 'Roads & drains', 'Other'];

  @override
  void dispose() {
    _title.dispose();
    _area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).viewInsets.bottom + 22),
        child: Form(key: _formKey, child: ListView(shrinkWrap: true, children: [
          Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 22),
          const Text('Report a civic issue', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Share a few details so the right team can follow up.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Issue category', border: OutlineInputBorder()),
            items: _categories.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
            onChanged: (value) => setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 14),
          TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'What is the issue?', hintText: 'Briefly describe the problem', border: OutlineInputBorder()), validator: (value) => value == null || value.trim().isEmpty ? 'Please describe the issue' : null),
          const SizedBox(height: 14),
          TextFormField(controller: _area, decoration: const InputDecoration(labelText: 'Location / area', hintText: 'Street, landmark or neighbourhood', border: OutlineInputBorder()), validator: (value) => value == null || value.trim().isEmpty ? 'Please add a location' : null),
          const SizedBox(height: 20),
          SizedBox(height: 52, child: FilledButton.icon(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                Navigator.pop(context, Grievance(title: _title.text.trim(), category: _category, area: _area.text.trim()));
              }
            },
            icon: const Icon(Icons.send_rounded),
            label: const Text('Submit report'),
          )),
          const SizedBox(height: 8),
          Text('Demo only: reports are stored on this device session and are not sent to a city service.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ])),
      );
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports();
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.assignment_outlined, size: 48, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        const Text('No reports yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        Text('Your submitted civic issues will show up here.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
      ])));
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, height: 1.4)),
      ])));
}
