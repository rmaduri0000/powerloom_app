import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../widgets/summary_card.dart';
import 'textile_company_screen.dart';
import 'beam_screen.dart';
import 'employee_screen.dart';
import 'daily_entry_screen.dart';
import 'rate_master_screen.dart';
import 'reports_screen.dart';
import 'backup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int companies = 0, beams = 0, employees = 0, todayCount = 0;
  double todayWage = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayRows = await db.query('daily_entries', where: 'date = ?', whereArgs: [today]);
    if (!mounted) return;
    setState(() {
      Future.wait([
        db.count('textile_companies'),
        db.count('beams'),
        db.count('employees'),
      ]).then((values) {
        if (!mounted) return;
        setState(() {
          companies = values[0];
          beams = values[1];
          employees = values[2];
          todayCount = todayRows.fold<int>(0, (sum, row) => sum + (row['total_daily_count'] as int));
          todayWage = todayRows.fold<double>(0, (sum, row) => sum + (row['total_wage'] as num).toDouble());
        });
      });
    });
  }

  void _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now());
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900 ? 5 : width >= 600 ? 3 : 2;
    final tileHeight = width >= 600 ? 112.0 : 96.0;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, color: Color(0xFFF4A261)),
            SizedBox(width: 8),
            Text(
              'POWERLOOM',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF232B76), Color(0xFF5667C8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Business Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    now,
                    style: const TextStyle(
                      color: Color(0xFFDDE3FF),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: width >= 600 ? 1.25 : 1.05,
              children: [
                SummaryCard(
                  label: 'Textile Companies',
                  value: '$companies',
                  icon: Icons.factory_rounded,
                  color: const Color(0xFF5B5FC7),
                ),
                SummaryCard(
                  label: 'Beams',
                  value: '$beams',
                  icon: Icons.view_in_ar_rounded,
                  color: const Color(0xFF0A8F8F),
                ),
                SummaryCard(
                  label: 'Employees',
                  value: '$employees',
                  icon: Icons.groups_2_rounded,
                  color: const Color(0xFFE88D3A),
                ),
                SummaryCard(
                  label: "Today's Beam Count",
                  value: '$todayCount',
                  icon: Icons.format_list_numbered_rounded,
                  color: const Color(0xFFB45CC5),
                ),
                SummaryCard(
                  label: "Today's Wage",
                  value: '₹${todayWage.toStringAsFixed(0)}',
                  icon: Icons.currency_rupee_rounded,
                  color: const Color(0xFF2D9D62),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 800 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                  children: [
                    _actionTile('DAILY ENTRY', 'Add today’s work', Icons.add_circle_rounded, const Color(0xFFEF6C35), () => _open(const DailyEntryScreen()), highlight: true),
                    _actionTile('TEXTILE', 'Companies', Icons.factory_rounded, const Color(0xFF5B5FC7), () => _open(const TextileCompanyScreen())),
                    _actionTile('BEAM', 'Beam register', Icons.view_in_ar_rounded, const Color(0xFF0A8F8F), () => _open(const BeamScreen())),
                    _actionTile('EMPLOYEE', 'Worker details', Icons.groups_2_rounded, const Color(0xFFE88D3A), () => _open(const EmployeeScreen())),
                    _actionTile('RATE MASTER', 'Configure rates', Icons.currency_rupee_rounded, const Color(0xFFB45CC5), () => _open(const RateMasterScreen())),
                    _actionTile('REPORTS', 'View totals', Icons.bar_chart_rounded, const Color(0xFF3677C9), () => _open(const ReportsScreen())),
                    _actionTile('BACKUP', 'Excel backup', Icons.cloud_download_rounded, const Color(0xFF2D9D62), () => _open(const BackupScreen())),
                  ],
                );
              },
            ),
            SizedBox(height: tileHeight - 96),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool highlight = false,
  }) =>
      Material(
        color: highlight ? color : Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: highlight ? null : Border.all(color: color.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: highlight ? Colors.white : color, size: 28),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: highlight ? Colors.white : const Color(0xFF172033),
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: highlight ? const Color(0xFFFFE5D9) : const Color(0xFF68738A),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}
