import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/formatters.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  // Jangkar periode yang sedang dilihat.
  DateTime _weekAnchor = DateTime.now();
  DateTime _monthAnchor = DateTime.now();

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'Mingguan'), Tab(text: 'Bulanan')],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: TransactionRepository.instance,
          builder: (context, _) {
            return TabBarView(
              controller: _tab,
              children: [
                _WeeklyReport(
                  anchor: _weekAnchor,
                  onPrev: () => setState(() => _weekAnchor =
                      _weekAnchor.subtract(const Duration(days: 7))),
                  onNext: () => setState(() => _weekAnchor =
                      _weekAnchor.add(const Duration(days: 7))),
                ),
                _MonthlyReport(
                  anchor: _monthAnchor,
                  onPrev: () => setState(() => _monthAnchor = DateTime(
                      _monthAnchor.year, _monthAnchor.month - 1, 1)),
                  onNext: () => setState(() => _monthAnchor = DateTime(
                      _monthAnchor.year, _monthAnchor.month + 1, 1)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ringkasan total dari sekumpulan transaksi.
class _Totals {
  double income = 0;
  double expense = 0;
  double get net => income - expense;

  _Totals.from(Iterable<TransactionModel> txs) {
    for (final t in txs) {
      // Transfer diabaikan: bukan pemasukan maupun pengeluaran.
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else if (t.type == TransactionType.expense) {
        expense += t.amount;
      }
    }
  }
}

// ---------------- LAPORAN MINGGUAN ----------------

class _WeeklyReport extends StatelessWidget {
  final DateTime anchor;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _WeeklyReport({
    required this.anchor,
    required this.onPrev,
    required this.onNext,
  });

  bool get _isCurrentWeek {
    final now = AppDateUtils.week(DateTime.now());
    final cur = AppDateUtils.week(anchor);
    return now.start == cur.start;
  }

  @override
  Widget build(BuildContext context) {
    final range = AppDateUtils.week(anchor);
    final days = AppDateUtils.daysInWeek(anchor);
    final all = TransactionRepository.instance.items;
    final inRange = all
        .where((t) =>
            !t.date.isBefore(range.start) && t.date.isBefore(range.end))
        .toList();
    final totals = _Totals.from(inRange);

    // Hitung pemasukan & pengeluaran per hari.
    final dailyIncome = List<double>.filled(7, 0);
    final dailyExpense = List<double>.filled(7, 0);
    for (final t in inRange) {
      final idx = AppDateUtils.startOfDay(t.date)
          .difference(range.start)
          .inDays;
      if (idx < 0 || idx > 6) continue;
      if (t.type == TransactionType.income) {
        dailyIncome[idx] += t.amount;
      } else if (t.type == TransactionType.expense) {
        dailyExpense[idx] += t.amount;
      }
    }

    final label =
        '${Formatters.shortDate(range.start)} - ${Formatters.shortDate(range.end.subtract(const Duration(days: 1)))}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _PeriodSelector(
          label: label,
          subtitle: _isCurrentWeek ? 'Minggu ini' : null,
          onPrev: onPrev,
          onNext: _isCurrentWeek ? null : onNext,
        ),
        const SizedBox(height: 16),
        _SummaryRow(totals: totals),
        const SizedBox(height: 16),
        _ChartCard(
          title: 'Arus Kas Harian',
          child: inRange.isEmpty
              ? const _NoData()
              : _TrendLineChart(
                  labels: [for (final d in days) Formatters.dayShort(d)],
                  income: dailyIncome,
                  expense: dailyExpense,
                ),
        ),
        const SizedBox(height: 16),
        _CategoryBreakdown(transactions: inRange),
      ],
    );
  }
}

/// Grafik garis arus kas: dua garis (pemasukan & pengeluaran) dengan sumbu Y
/// berangka (nominal) di sisi kiri. Dipakai untuk laporan mingguan & bulanan.
class _TrendLineChart extends StatelessWidget {
  final List<String> labels;
  final List<double> income;
  final List<double> expense;

  const _TrendLineChart({
    required this.labels,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal =
        [...income, ...expense, 1.0].reduce((a, b) => a > b ? a : b);
    final maxY = maxVal * 1.25;
    final step = maxY / 4;
    final n = labels.length;

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (n - 1).toDouble(),
              minY: 0,
              maxY: maxY,
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => AppColors.textPrimary,
                  getTooltipItems: (spots) => spots
                      .map((s) => LineTooltipItem(
                            Formatters.compactCurrency(s.y),
                            const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          ))
                      .toList(),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: step,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppColors.border, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 46,
                    interval: step,
                    getTitlesWidget: (value, _) {
                      if (value < step / 2) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          Formatters.compactCurrency(value),
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.textTertiary),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 1,
                    getTitlesWidget: (value, _) {
                      final i = value.round();
                      if (i < 0 || i >= n) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[i],
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                _line(income, AppColors.income),
                _line(expense, AppColors.expense),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _Legend(),
      ],
    );
  }

  LineChartBarData _line(List<double> data, Color color) {
    return LineChartBarData(
      spots: [
        for (int i = 0; i < data.length; i++) FlSpot(i.toDouble(), data[i]),
      ],
      isCurved: true,
      curveSmoothness: 0.28,
      preventCurveOverShooting: true,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
          radius: 3.5,
          color: Colors.white,
          strokeWidth: 2,
          strokeColor: color,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.10),
      ),
    );
  }
}

// ---------------- LAPORAN BULANAN ----------------

class _MonthlyReport extends StatelessWidget {
  final DateTime anchor;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthlyReport({
    required this.anchor,
    required this.onPrev,
    required this.onNext,
  });

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return now.year == anchor.year && now.month == anchor.month;
  }

  @override
  Widget build(BuildContext context) {
    final range = AppDateUtils.month(anchor);
    final all = TransactionRepository.instance.items;
    final inRange = all
        .where((t) =>
            !t.date.isBefore(range.start) && t.date.isBefore(range.end))
        .toList();
    final totals = _Totals.from(inRange);

    // Bagi bulan menjadi maksimal 5 "minggu" (per 7 hari dari tanggal 1).
    final daysInMonth = range.end.difference(range.start).inDays;
    final weekCount = (daysInMonth / 7).ceil();
    final weekIncome = List<double>.filled(weekCount, 0);
    final weekExpense = List<double>.filled(weekCount, 0);
    for (final t in inRange) {
      final dayOfMonth = t.date.day - 1;
      final wi = (dayOfMonth ~/ 7).clamp(0, weekCount - 1);
      if (t.type == TransactionType.income) {
        weekIncome[wi] += t.amount;
      } else if (t.type == TransactionType.expense) {
        weekExpense[wi] += t.amount;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _PeriodSelector(
          label: Formatters.monthYear(anchor),
          subtitle: _isCurrentMonth ? 'Bulan ini' : null,
          onPrev: onPrev,
          onNext: _isCurrentMonth ? null : onNext,
        ),
        const SizedBox(height: 16),
        _SummaryRow(totals: totals),
        const SizedBox(height: 16),
        _ChartCard(
          title: 'Arus Kas per Minggu',
          child: inRange.isEmpty
              ? const _NoData()
              : _TrendLineChart(
                  labels: [
                    for (int i = 0; i < weekIncome.length; i++) 'Mg ${i + 1}',
                  ],
                  income: weekIncome,
                  expense: weekExpense,
                ),
        ),
        const SizedBox(height: 16),
        _CategoryBreakdown(transactions: inRange),
      ],
    );
  }
}

// ---------------- KOMPONEN BERSAMA ----------------

class _PeriodSelector extends StatelessWidget {
  final String label;
  final String? subtitle;
  final VoidCallback onPrev;
  final VoidCallback? onNext;

  const _PeriodSelector({
    required this.label,
    this.subtitle,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _navBtn(Icons.chevron_left, onPrev),
        Expanded(
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        _navBtn(Icons.chevron_right, onNext),
      ],
    );
  }

  Widget _navBtn(IconData icon, VoidCallback? onTap) {
    final enabled = onTap != null;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(
            icon,
            color: enabled ? AppColors.textPrimary : AppColors.border,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final _Totals totals;
  const _SummaryRow({required this.totals});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Pemasukan',
                value: totals.income,
                color: AppColors.income,
                icon: Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Pengeluaran',
                value: totals.expense,
                color: AppColors.expense,
                icon: Icons.arrow_upward,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(radius: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Selisih (Net)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '${totals.net >= 0 ? '+' : '-'} ${Formatters.currency(totals.net.abs())}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color:
                      totals.net >= 0 ? AppColors.income : AppColors.expense,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Formatters.currency(value),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(AppColors.income, 'Pemasukan'),
        const SizedBox(width: 20),
        _dot(AppColors.expense, 'Pengeluaran'),
      ],
    );
  }

  Widget _dot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Rincian pengeluaran per kategori dengan bar proporsi.
class _CategoryBreakdown extends StatelessWidget {
  final List<TransactionModel> transactions;
  const _CategoryBreakdown({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final expenses =
        transactions.where((t) => t.type == TransactionType.expense);
    final totalExpense =
        expenses.fold<double>(0, (s, t) => s + t.amount);

    if (totalExpense == 0) {
      return _ChartCard(
        title: 'Pengeluaran per Kategori',
        child: const _NoData(),
      );
    }

    final byCat = <String, double>{};
    for (final t in expenses) {
      byCat.update(t.category, (v) => v + t.amount,
          ifAbsent: () => t.amount);
    }
    final sorted = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _ChartCard(
      title: 'Pengeluaran per Kategori',
      child: Column(
        children: sorted.map((e) {
          final cat =
              CategoryRepository.instance.find(e.key, TransactionType.expense);
          final pct = e.value / totalExpense;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(cat.icon, size: 18, color: cat.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      Formatters.currency(e.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(cat.color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(pct * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 36, color: AppColors.border),
            SizedBox(height: 8),
            Text(
              'Belum ada data di periode ini',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
