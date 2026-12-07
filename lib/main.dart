import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const FactoryPulseApp());

const _ink = Color(0xFF172B4D);
const _muted = Color(0xFF718096);
const _canvas = Color(0xFFF4F7FB);
const _blue = Color(0xFF4776E6);
const _green = Color(0xFF17A673);
const _orange = Color(0xFFF59E0B);
const _red = Color(0xFFE45B63);

class FactoryPulseApp extends StatelessWidget {
  const FactoryPulseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FactoryPulse • Production KPIs',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: _canvas,
          colorScheme: ColorScheme.fromSeed(seedColor: _blue, surface: Colors.white),
          fontFamily: 'Roboto',
        ),
        home: const ProductionDashboard(),
      );
}

class ProductionDashboard extends StatefulWidget {
  const ProductionDashboard({super.key});

  @override
  State<ProductionDashboard> createState() => _ProductionDashboardState();
}

class _ProductionDashboardState extends State<ProductionDashboard> {
  String _selectedLine = 'Assembly line 01';
  String _period = 'Today';

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 1000;
              return Row(
                children: [
                  if (wide) const _SideRail(),
                  Expanded(
                    child: Column(
                      children: [
                        _TopBar(wide: wide),
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(wide ? 34 : 18, 24, wide ? 34 : 18, 36),
                            children: [
                              _pageHeading(wide),
                              const SizedBox(height: 22),
                              _filterBar(wide),
                              const SizedBox(height: 20),
                              _kpiGrid(constraints.maxWidth),
                              const SizedBox(height: 20),
                              _trendAndStatus(wide),
                              const SizedBox(height: 20),
                              _lowerPanels(wide),
                              const SizedBox(height: 18),
                              const _DataNote(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );

  Widget _pageHeading(bool wide) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Production overview', style: TextStyle(fontSize: wide ? 28 : 24, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 5),
              const Text('Monitor line performance and shift output.', style: TextStyle(color: _muted, fontSize: 13)),
            ]),
          ),
          if (wide)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5EAF1))),
              child: const Row(children: [Icon(Icons.calendar_today_outlined, size: 15, color: _muted), SizedBox(width: 8), Text('Monday, 24 June 2024', style: TextStyle(fontSize: 12, color: _ink, fontWeight: FontWeight.w600))]),
            ),
        ],
      );

  Widget _filterBar(bool wide) {
    final lineSelector = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5EAF1))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedLine,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _muted),
          items: const ['Assembly line 01', 'Assembly line 02', 'Packaging line 03']
              .map((line) => DropdownMenuItem(value: line, child: Text(line, style: const TextStyle(fontSize: 12, color: _ink, fontWeight: FontWeight.w600))))
              .toList(),
          onChanged: (value) => setState(() => _selectedLine = value ?? _selectedLine),
        ),
      ),
    );
    final periods = Row(mainAxisSize: MainAxisSize.min, children: ['Today', '7 days', '30 days'].map((period) {
      final active = _period == period;
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _period = period),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: active ? const Color(0xFFEAF0FF) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Text(period, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? _blue : _muted)),
          ),
        ),
      );
    }).toList());
    return wide
        ? Row(children: [lineSelector, const Spacer(), const Icon(Icons.sync_rounded, size: 15, color: _green), const SizedBox(width: 5), const Text('Live data', style: TextStyle(color: _green, fontSize: 12, fontWeight: FontWeight.w600)), const SizedBox(width: 18), periods])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: lineSelector), const SizedBox(width: 10), const _LiveBadge()]), const SizedBox(height: 10), Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5EAF1))), child: periods)]);
  }

  Widget _kpiGrid(double availableWidth) {
    final columns = availableWidth >= 1000 ? 3 : (availableWidth >= 640 ? 3 : 1);
    final aspect = columns == 1 ? 2.45 : (columns == 2 ? 1.75 : 1.47);
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: aspect,
      children: const [
        _KpiCard(title: 'OEE', value: '82.4%', change: '+3.2%', subtitle: 'vs. previous period', icon: Icons.settings_suggest_outlined, color: _blue, progress: .824, target: 'Target 85%'),
        _KpiCard(title: 'Productivity', value: '94.8%', change: '+1.8%', subtitle: 'vs. previous period', icon: Icons.bolt_rounded, color: _green, progress: .948, target: 'Target 95%'),
        _KpiCard(title: 'Downtime', value: '1h 24m', change: '-12.5%', subtitle: 'vs. previous period', icon: Icons.timer_outlined, color: _orange, progress: .70, target: 'Planned 30m'),
      ],
    );
  }

  Widget _trendAndStatus(bool wide) {
    final chart = _Panel(
      title: 'OEE trend',
      subtitle: 'Performance over the selected period',
      trailing: const _Legend(items: [(_blue, 'OEE'), (_green, 'Target')]),
      child: SizedBox(height: 240, child: _TrendChart(period: _period)),
    );
    final status = _LineStatusPanel(line: _selectedLine);
    return wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 7, child: chart), const SizedBox(width: 16), Expanded(flex: 3, child: status)]) : Column(children: [chart, const SizedBox(height: 16), status]);
  }

  Widget _lowerPanels(bool wide) {
    final output = _Panel(
      title: 'Hourly production',
      subtitle: 'Actual output against target',
      trailing: const _Legend(items: [(_blue, 'Actual'), (Color(0xFFDCE5F4), 'Target')]),
      child: SizedBox(height: 210, child: _OutputChart(period: _period)),
    );
    final downtime = _DowntimePanel();
    return wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: output), const SizedBox(width: 16), Expanded(child: downtime)]) : Column(children: [output, const SizedBox(height: 16), downtime]);
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) => Container(
        height: 68,
        padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 18),
        decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFE9EDF3)))),
        child: Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFEAF0FF), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.factory_outlined, color: _blue, size: 20)),
          const SizedBox(width: 10),
          const Text('FactoryPulse', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
          if (wide) ...[const SizedBox(width: 30), const Text('Overview', style: TextStyle(color: _blue, fontSize: 13, fontWeight: FontWeight.w700)), const SizedBox(width: 24), const Text('Reports', style: TextStyle(color: _muted, fontSize: 13)), const SizedBox(width: 24), const Text('設備', style: TextStyle(color: _muted, fontSize: 13))],
          const Spacer(),
          if (wide) const _LiveBadge(),
          IconButton(tooltip: 'Notifications', onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No new alerts.'))), icon: const Icon(Icons.notifications_none_rounded, color: _muted)),
          const SizedBox(width: 4),
          CircleAvatar(radius: 16, backgroundColor: const Color(0xFFE7ECF5), child: const Text('OP', style: TextStyle(fontSize: 10, color: _ink, fontWeight: FontWeight.w700))),
          if (wide) ...[const SizedBox(width: 8), const Text('Operator', style: TextStyle(fontSize: 12, color: _ink, fontWeight: FontWeight.w600))],
        ]),
      );
}

class _SideRail extends StatelessWidget {
  const _SideRail();

  @override
  Widget build(BuildContext context) => Container(
        width: 70,
        color: const Color(0xFF172B4D),
        child: Column(children: [
          const SizedBox(height: 24),
          _railIcon(Icons.dashboard_rounded, selected: true),
          const SizedBox(height: 12),
          _railIcon(Icons.precision_manufacturing_outlined),
          const SizedBox(height: 12),
          _railIcon(Icons.bar_chart_rounded),
          const Spacer(),
          _railIcon(Icons.settings_outlined),
          const SizedBox(height: 20),
        ]),
      );

  Widget _railIcon(IconData icon, {bool selected = false}) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: selected ? const Color(0xFF2E4264) : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: selected ? Colors.white : const Color(0xFF9BAAC1)),
      );
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(color: const Color(0xFFEAF8F2), borderRadius: BorderRadius.circular(8)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, size: 7, color: _green), SizedBox(width: 6), Text('LIVE', style: TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5))]),
      );
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.title, required this.value, required this.change, required this.subtitle, required this.icon, required this.color, required this.progress, required this.target});
  final String title;
  final String value;
  final String change;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double progress;
  final String target;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE8EDF4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 19)), const SizedBox(width: 9), Expanded(child: Text(title, style: const TextStyle(color: _muted, fontWeight: FontWeight.w600, fontSize: 12))), const Icon(Icons.more_horiz, color: Color(0xFFA8B2C1), size: 20)]),
          const Spacer(),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(value, style: const TextStyle(fontSize: 25, height: 1, fontWeight: FontWeight.w800, color: _ink)), const SizedBox(width: 8), Container(margin: const EdgeInsets.only(bottom: 2), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFEAF8F2), borderRadius: BorderRadius.circular(5)), child: Text(change, style: const TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.w700)))]),
          const SizedBox(height: 7),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: const Color(0xFFF0F2F6), color: color)),
          const SizedBox(height: 6),
          Text(target, style: const TextStyle(color: _muted, fontSize: 10)),
        ]),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.subtitle, required this.child, this.trailing});
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(18, 17, 18, 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE8EDF4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10))])), if (trailing != null) trailing!]),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.items});
  final List<(Color, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 10, children: items.map((item) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 7, height: 7, decoration: BoxDecoration(color: item.$1, shape: BoxShape.circle)), const SizedBox(width: 4), Text(item.$2, style: const TextStyle(fontSize: 9, color: _muted))])).toList());
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.period});
  final String period;

  @override
  Widget build(BuildContext context) {
    final labels = period == 'Today' ? const ['06:00', '08:00', '10:00', '12:00', '14:00', '16:00', '18:00'] : (period == '7 days' ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] : const ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4', 'Wk 5', 'Wk 6', 'Wk 7']);
    return CustomPaint(painter: _TrendPainter(labels: labels), child: const SizedBox.expand());
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.labels});
  final List<String> labels;
  final _gridPaint = Paint()..color = const Color(0xFFEDF1F6)..strokeWidth = 1;
  final _linePaint = Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round;
  final _targetPaint = Paint()..color = _green..style = PaintingStyle.stroke..strokeWidth = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0, right = 5.0, top = 10.0, bottom = 24.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final labelStyle = const TextStyle(color: _muted, fontSize: 9);
    for (var i = 0; i < 5; i++) {
      final y = top + height * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), _gridPaint);
      final text = TextPainter(text: TextSpan(text: '${100 - i * 20}%', style: labelStyle), textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, Offset(0, y - 6));
    }
    final targetY = top + height * (100 - 85) / 100;
    canvas.drawLine(Offset(left, targetY), Offset(size.width - right, targetY), _targetPaint..strokeWidth = 1.3);
    const values = [73.0, 78, 76, 84, 81, 88, 82.4];
    final points = List.generate(values.length, (i) => Offset(left + width * i / (values.length - 1), top + height * (100 - values[i]) / 100));
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1], current = points[i];
      final midX = (previous.dx + current.dx) / 2;
      path.cubicTo(midX, previous.dy, midX, current.dy, current.dx, current.dy);
    }
    canvas.drawPath(path, _linePaint);
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 3.2, Paint()..color = Colors.white);
      canvas.drawCircle(points[i], 3.2, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 1.8);
      final text = TextPainter(text: TextSpan(text: labels[i], style: labelStyle), textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, Offset(points[i].dx - text.width / 2, size.height - 17));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) => oldDelegate.labels != labels;
}

class _LineStatusPanel extends StatelessWidget {
  const _LineStatusPanel({required this.line});
  final String line;

  @override
  Widget build(BuildContext context) => _Panel(
        title: 'Line status',
        subtitle: line,
        child: Column(children: [
          Row(children: [Container(width: 9, height: 9, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle)), const SizedBox(width: 8), const Text('Running normally', style: TextStyle(fontSize: 12, color: _ink, fontWeight: FontWeight.w600)), const Spacer(), const Text('RUNNING', style: TextStyle(fontSize: 9, color: _green, fontWeight: FontWeight.w800, letterSpacing: .5))]),
          const SizedBox(height: 17),
          const _StatusValue(label: 'Current shift', value: 'Morning • A'),
          const SizedBox(height: 12),
          const _StatusValue(label: 'Units produced', value: '1,284 / 1,500'),
          const SizedBox(height: 12),
          const _StatusValue(label: 'Cycle time', value: '42 sec / unit'),
          const SizedBox(height: 15),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: const LinearProgressIndicator(value: .856, minHeight: 6, color: _green, backgroundColor: Color(0xFFEAF1EF))),
          const SizedBox(height: 7),
          const Row(children: [Text('Shift target progress', style: TextStyle(fontSize: 9, color: _muted)), Spacer(), Text('85.6%', style: TextStyle(fontSize: 10, color: _ink, fontWeight: FontWeight.w700))]),
        ]),
      );
}

class _StatusValue extends StatelessWidget {
  const _StatusValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [Text(label, style: const TextStyle(color: _muted, fontSize: 10)), const Spacer(), Text(value, style: const TextStyle(color: _ink, fontSize: 10, fontWeight: FontWeight.w600))]);
}

class _OutputChart extends StatelessWidget {
  const _OutputChart({required this.period});
  final String period;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _OutputPainter(compact: period != 'Today'), child: const SizedBox.expand());
}

class _OutputPainter extends CustomPainter {
  _OutputPainter({required this.compact});
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 28.0, right = 4.0, top = 8.0, bottom = 23.0;
    final height = size.height - top - bottom;
    final width = size.width - left - right;
    final grid = Paint()..color = const Color(0xFFEDF1F6)..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = top + height * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
      final label = TextPainter(text: TextSpan(text: '${(3 - i) * 100}', style: const TextStyle(color: _muted, fontSize: 8)), textDirection: TextDirection.ltr)..layout();
      label.paint(canvas, Offset(0, y - 5));
    }
    final actual = compact ? [70, 76, 82, 91, 87, 94, 89] : [58, 78, 67, 91, 82, 96, 73];
    const labels = ['06', '08', '10', '12', '14', '16', '18'];
    final group = width / actual.length;
    for (var i = 0; i < actual.length; i++) {
      final x = left + group * i + group * .2;
      final barWidth = group * .25;
      final targetHeight = height * .78;
      final actualHeight = height * actual[i] / 100;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, top + height - targetHeight, barWidth, targetHeight), const Radius.circular(3)), Paint()..color = const Color(0xFFDCE5F4));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + barWidth + 3, top + height - actualHeight, barWidth, actualHeight), const Radius.circular(3)), Paint()..color = _blue);
      final text = TextPainter(text: TextSpan(text: labels[i], style: const TextStyle(color: _muted, fontSize: 8)), textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, Offset(left + group * i + (group - text.width) / 2, size.height - 15));
    }
  }

  @override
  bool shouldRepaint(covariant _OutputPainter oldDelegate) => oldDelegate.compact != compact;
}

class _DowntimePanel extends StatelessWidget {
  const _DowntimePanel();

  @override
  Widget build(BuildContext context) => _Panel(
        title: 'Downtime breakdown',
        subtitle: 'Total downtime  •  1h 24m',
        trailing: const Text('Today', style: TextStyle(color: _muted, fontSize: 10)),
        child: Column(children: const [
          _DowntimeRow(label: 'Machine fault', duration: '42 min', share: .50, color: _red),
          SizedBox(height: 15),
          _DowntimeRow(label: 'Changeover', duration: '24 min', share: .29, color: _orange),
          SizedBox(height: 15),
          _DowntimeRow(label: 'Material wait', duration: '18 min', share: .21, color: _blue),
          SizedBox(height: 14),
          Divider(height: 1, color: Color(0xFFEDF1F6)),
          SizedBox(height: 11),
          Row(children: [Icon(Icons.info_outline, size: 13, color: _muted), SizedBox(width: 6), Expanded(child: Text('Unplanned downtime is 54 minutes above target.', style: TextStyle(fontSize: 9, color: _muted)))]),
        ]),
      );
}

class _DowntimeRow extends StatelessWidget {
  const _DowntimeRow({required this.label, required this.duration, required this.share, required this.color});
  final String label;
  final String duration;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(children: [Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 7), Expanded(child: Text(label, style: const TextStyle(fontSize: 10, color: _ink, fontWeight: FontWeight.w500))), Text(duration, style: const TextStyle(fontSize: 10, color: _ink, fontWeight: FontWeight.w700))]), const SizedBox(height: 7), ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: share, minHeight: 5, color: color, backgroundColor: const Color(0xFFF0F2F6)))]);
}

class _DataNote extends StatelessWidget {
  const _DataNote();

  @override
  Widget build(BuildContext context) => const Row(children: [Icon(Icons.info_outline, size: 13, color: _muted), SizedBox(width: 6), Expanded(child: Text('Dashboard preview uses sample production data. Connect a plant data source to display live KPIs.', style: TextStyle(fontSize: 10, color: _muted)))]);
}
