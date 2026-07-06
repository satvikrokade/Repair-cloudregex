import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/repair_card.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.getRepairs();
      await ApiService.getEmployees();
      await ApiService.getCustomers();
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = AppData.allRepairs.length;
    final pending = AppData.allRepairs.where((r) => r.status == RepairStatus.pending).length;
    final working = AppData.allRepairs.where((r) => r.status == RepairStatus.working).length;
    final completed = AppData.allRepairs.where((r) => r.status == RepairStatus.completed).length;
    final dispatched = AppData.allRepairs.where((r) => r.status == RepairStatus.dispatched).length;

    final stats = [
      _S(LucideIcons.wrench,       'Total',      total.toString(), AppColors.textPrimary),
      _S(LucideIcons.clock,        'Pending',    pending.toString(),  AppColors.orange),
      _S(LucideIcons.loader,       'Working',    working.toString(),   AppColors.blue),
      _S(LucideIcons.checkCircle2, 'Completed',  completed.toString(),   AppColors.green),
      _S(LucideIcons.truck,        'Dispatched', dispatched.toString(), AppColors.purple),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final isMobile = w < 650;
      final pad = isMobile ? 12.0 : 24.0;

      return Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Welcome
            _WelcomeBanner(isMobile: isMobile),
            SizedBox(height: isMobile ? 12 : 20),

            // Stats grid — 2-col on mobile, 5-in-row on desktop (scrollable)
            isMobile
              ? GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    mainAxisExtent: 96,
                  ),
                  itemCount: stats.length,
                  itemBuilder: (_, i) => _StatCard(item: stats[i], compact: true),
                )
              : SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: stats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => SizedBox(width: 155, child: _StatCard(item: stats[i])),
                  ),
                ),

            SizedBox(height: isMobile ? 12 : 20),

            // Charts — stacked on mobile, side-by-side on desktop
            isMobile
              ? Column(children: [
                  _PieCard(),
                  const SizedBox(height: 12),
                  _LineCard(),
                ])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 2, child: _PieCard()),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: _LineCard()),
                ]),

            SizedBox(height: isMobile ? 16 : 24),

            // Recent Repairs header
            Row(children: [
              Icon(LucideIcons.clock, color: AppColors.primaryLight, size: 16),
              const SizedBox(width: 8),
              Flexible(child: Text('Recent Repairs', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
              const Spacer(),
              TextButton(onPressed: () {}, child: Text('View All', style: TextStyle(color: AppColors.primaryLight, fontSize: 12))),
            ]),
            const SizedBox(height: 10),

            // Repair cards: 1 col mobile, 2 col desktop
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 1 : 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: isMobile ? 445 : 425,
              ),
              itemCount: AppData.allRepairs.take(isMobile ? 2 : 4).length,
              itemBuilder: (_, i) => RepairCard(repair: AppData.allRepairs[i], onUpdate: () => setState(() {})),
            ),
          ]),
        ),
      );
    });
  }
}

class _S {
  final IconData icon; final String label, value; final Color color;
  const _S(this.icon, this.label, this.value, this.color);
}

class _StatCard extends StatelessWidget {
  final _S item;
  final bool compact;
  const _StatCard({required this.item, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: compact ? 10 : 12),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(item.icon, color: item.color, size: compact ? 16 : 20),
        SizedBox(height: compact ? 4 : 8),
        Text(item.value, style: TextStyle(fontSize: compact ? 18 : 22, fontWeight: FontWeight.bold, color: item.color)),
        Text(item.label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis, maxLines: 1),
      ]),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final bool isMobile;
  const _WelcomeBanner({this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final dateStr = '${days[now.weekday-1]}, ${months[now.month-1]} ${now.day}, ${now.year}';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: isMobile
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Hello, Admin 👋', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('Welcome to your dashboard', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.calendar, color: AppColors.primaryLight, size: 12),
                    const SizedBox(width: 4),
                    Text(dateStr, style: TextStyle(color: AppColors.primaryLight, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          )
        : Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hello, Admin 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('Today is $dateStr', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(LucideIcons.plus, color: AppColors.primaryLight, size: 14),
                const SizedBox(width: 6),
                Text('New Repair', style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.w600, fontSize: 13)),
              ]),
            ),
          ]),
    );
  }
}

class _PieCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final pending = AppData.allRepairs.where((r) => r.status == RepairStatus.pending).length.toDouble();
    final working = AppData.allRepairs.where((r) => r.status == RepairStatus.working).length.toDouble();
    final completed = AppData.allRepairs.where((r) => r.status == RepairStatus.completed).length.toDouble();
    final dispatched = AppData.allRepairs.where((r) => r.status == RepairStatus.dispatched).length.toDouble();

    final total = pending + working + completed + dispatched;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Status Overview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 14),
        SizedBox(height: 180, child: PieChart(PieChartData(
          sections: total > 0 ? [
            PieChartSectionData(color: AppColors.orange, value: pending, title: pending.toInt().toString(), radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.blue,   value: working,  title: working.toInt().toString(),  radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.green,  value: completed,  title: completed.toInt().toString(),  radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.purple, value: dispatched, title: dispatched.toInt().toString(), radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
          ] : [
            PieChartSectionData(color: AppColors.orange, value: 55, title: '55', radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.blue,   value: 3,  title: '3',  radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.green,  value: 4,  title: '4',  radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
            PieChartSectionData(color: AppColors.purple, value: 556, title: '556', radius: 70, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
          ],
          centerSpaceRadius: 0, sectionsSpace: 2,
        ))),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 6, children: [
          _Leg(AppColors.orange, 'Pending'),
          _Leg(AppColors.blue,   'Working'),
          _Leg(AppColors.green,  'Completed'),
          _Leg(AppColors.purple, 'Dispatched'),
        ]),
      ]),
    );
  }
}

class _Leg extends StatelessWidget {
  final Color color; final String label;
  const _Leg(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 5),
    Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
  ]);
}

class _LineCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final monthlyCounts = List<double>.filled(12, 0.0);
    for (var repair in AppData.allRepairs) {
      if (repair.status == RepairStatus.completed || repair.status == RepairStatus.dispatched) {
        final parts = repair.deliveryDate.split(' ');
        if (parts.length >= 2) {
          final monthStr = parts[1].toLowerCase();
          int? monthIndex;
          if (monthStr.startsWith('jan')) monthIndex = 0;
          else if (monthStr.startsWith('feb')) monthIndex = 1;
          else if (monthStr.startsWith('mar')) monthIndex = 2;
          else if (monthStr.startsWith('apr')) monthIndex = 3;
          else if (monthStr.startsWith('may')) monthIndex = 4;
          else if (monthStr.startsWith('jun')) monthIndex = 5;
          else if (monthStr.startsWith('jul')) monthIndex = 6;
          else if (monthStr.startsWith('aug')) monthIndex = 7;
          else if (monthStr.startsWith('sep')) monthIndex = 8;
          else if (monthStr.startsWith('oct')) monthIndex = 9;
          else if (monthStr.startsWith('nov')) monthIndex = 10;
          else if (monthStr.startsWith('dec')) monthIndex = 11;
          
          if (monthIndex != null) {
            monthlyCounts[monthIndex] += 1.0;
          }
        }
      }
    }

    final spots = List<FlSpot>.generate(12, (index) => FlSpot(index.toDouble(), monthlyCounts[index]));
    final totalCalculated = monthlyCounts.reduce((a, b) => a + b);
    final finalSpots = totalCalculated > 0 
        ? spots 
        : const [FlSpot(0,45),FlSpot(1,52),FlSpot(2,48),FlSpot(3,61),FlSpot(4,55),FlSpot(5,67),FlSpot(6,70),FlSpot(7,58),FlSpot(8,62),FlSpot(9,71),FlSpot(10,65),FlSpot(11,73)];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Monthly Completed Repairs', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 14),
        SizedBox(height: 220, child: LineChart(LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.border, strokeWidth: 1)),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 22,
              getTitlesWidget: (v, _) {
                const m = ['J','F','M','A','M','J','J','A','S','O','N','D'];
                final i = v.toInt();
                return i >= 0 && i < 12 ? Text(m[i], style: TextStyle(color: AppColors.textSecondary, fontSize: 10)) : const SizedBox.shrink();
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 30,
              getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
            )),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [LineChartBarData(
            spots: finalSpots,
            isCurved: true, color: AppColors.chartAccent, barWidth: 3, isStrokeCapRound: true,
            dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 3, color: AppColors.chartAccent, strokeWidth: 2, strokeColor: AppColors.background)),
            belowBarData: BarAreaData(show: true, color: AppColors.chartAccent.withOpacity(0.08)),
          )],
        ))),
      ]),
    );
  }
}
