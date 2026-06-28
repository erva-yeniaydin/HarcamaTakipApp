
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/expense_provider.dart';
import '../widgets/month_selector.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, double> _categoryTotals = {};
  Map<int, double> _yearlyTotals = {};
  bool _isLoadingCharts = false;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadChartData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadChartData() async {
    setState(() => _isLoadingCharts = true);
    final provider = context.read<ExpenseProvider>();
    final catTotals = await provider.getCategoryTotals();
    final yearlyTotals = await provider.getYearlyMonthlyTotals();
    if (mounted) {
      setState(() {
        _categoryTotals = catTotals;
        _yearlyTotals = yearlyTotals;
        _isLoadingCharts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapor'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.pie_chart_outline), text: 'Aylık'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Yıllık'),
          ],
        ),
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: MonthSelector(
                  label: provider.selectedMonthLabel,
                  onPrevious: () {
                    provider.goToPreviousMonth();
                    _loadChartData();
                  },
                  onNext: () {
                    provider.goToNextMonth();
                    _loadChartData();
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _SummaryRow(
                      total: provider.monthlyTotal,
                      count: provider.expenses.length,
                    ),
                    const SizedBox(height: 10),
                    _BudgetCard(provider: provider),
                  ],
                ),
              ),
              Expanded(
                child: _isLoadingCharts
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                  controller: _tabController,
                  children: [
                    _PieChartTab(
                      categoryTotals: _categoryTotals,
                      provider: provider,
                      touchedIndex: _touchedIndex,
                      onTouch: (i) => setState(() => _touchedIndex = i),
                    ),
                    _YearlyBarTab(
                      yearlyTotals: _yearlyTotals,
                      selectedYear: provider.selectedYear,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final ExpenseProvider provider;
  const _BudgetCard({required this.provider});

  void _showBudgetDialog(BuildContext context) {
    final ctrl = TextEditingController(
      text: provider.hasBudget ? provider.monthlyBudget.toStringAsFixed(0) : '',
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aylık Bütçe'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Bu ay için bütçe (₺)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (val != null && val > 0) {
                context.read<ExpenseProvider>().setBudget(val);
              }
              Navigator.pop(context);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!provider.hasBudget) {
      return OutlinedButton.icon(
        onPressed: () => _showBudgetDialog(context),
        icon: const Icon(Icons.savings_outlined),
        label: const Text('Bu ay için bütçe gir'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }

    final budget = provider.monthlyBudget;
    final spent = provider.monthlyTotal;
    final remaining = provider.remainingBudget;
    final progress = (spent / budget).clamp(0.0, 1.0);
    final isOver = remaining < 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOver
            ? Colors.red.shade50
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isOver ? Icons.warning_amber_rounded : Icons.savings_outlined,
                color: isOver ? Colors.red : Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                'Aylık Bütçe: ₺${budget.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showBudgetDialog(context),
                child: Icon(Icons.edit_outlined,
                    size: 18, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: isOver ? Colors.red : Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Harcanan: ₺${spent.toStringAsFixed(2)}',
                style: TextStyle(
                    fontSize: 12,
                    color: isOver ? Colors.red.shade700 : Colors.grey.shade700),
              ),
              Text(
                isOver
                    ? '⚠ ₺${remaining.abs().toStringAsFixed(2)} aşıldı!'
                    : 'Kalan: ₺${remaining.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isOver ? Colors.red.shade700 : Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final double total;
  final int count;
  const _SummaryRow({required this.total, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Toplam Harcama',
            value: '₺${total.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'İşlem Sayısı',
            value: count.toString(),
            icon: Icons.receipt_long_outlined,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                    const TextStyle(fontSize: 11, color: Colors.grey)),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PieChartTab extends StatelessWidget {
  final Map<String, double> categoryTotals;
  final ExpenseProvider provider;
  final int? touchedIndex;
  final ValueChanged<int?> onTouch;

  const _PieChartTab({
    required this.categoryTotals,
    required this.provider,
    required this.touchedIndex,
    required this.onTouch,
  });

  static const List<Color> _colors = [
    Color(0xFF1D9E75), Color(0xFF378ADD), Color(0xFF7F77DD),
    Color(0xFFD4537E), Color(0xFFBA7517), Color(0xFFE24B4A),
    Color(0xFF639922), Color(0xFF888780),
  ];

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const Center(
          child: Text('Bu ay için veri yok',
              style: TextStyle(color: Colors.grey)));
    }

    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (ev, res) {
                  if (!ev.isInterestedForInteractions ||
                      res == null ||
                      res.touchedSection == null) {
                    onTouch(null);
                  } else {
                    onTouch(res.touchedSection!.touchedSectionIndex);
                  }
                },
              ),
              sections: List.generate(entries.length, (i) {
                final isTouched = i == touchedIndex;
                final pct = (entries[i].value / total * 100);
                final cat = provider.getCategoryById(entries[i].key);
                return PieChartSectionData(
                  color: _colors[i % _colors.length],
                  value: entries[i].value,
                  title: isTouched
                      ? '${pct.toStringAsFixed(1)}%'
                      : (pct >= 8 ? '${pct.round()}%' : ''),
                  radius: isTouched ? 72 : 60,
                  titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                  badgeWidget: isTouched
                      ? Text(cat?.icon ?? '',
                      style: const TextStyle(fontSize: 20))
                      : null,
                  badgePositionPercentageOffset: 1.3,
                );
              }),
              centerSpaceRadius: 44,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '🏆 En çok: ${() {
              final cat = provider.getCategoryById(entries.first.key);
              return '${cat?.icon ?? ''} ${cat?.name ?? entries.first.key}';
            }()}  ₺${entries.first.value.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(entries.length, (i) {
          final cat = provider.getCategoryById(entries[i].key);
          final pct = entries[i].value / total * 100;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _colors[i % _colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(cat?.icon ?? '', style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(cat?.name ?? entries[i].key,
                        style: const TextStyle(fontSize: 13))),
                Text(
                  '₺${entries[i].value.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(width: 6),
                Text(
                  '(${pct.toStringAsFixed(1)}%)',
                  style:
                  const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _YearlyBarTab extends StatelessWidget {
  final Map<int, double> yearlyTotals;
  final int selectedYear;

  const _YearlyBarTab({
    required this.yearlyTotals,
    required this.selectedYear,
  });

  static const _monthLabels = [
    'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
    'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
  ];

  @override
  Widget build(BuildContext context) {
    final values =
    List.generate(12, (i) => yearlyTotals[i + 1] ?? 0.0);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final totalYear = values.reduce((a, b) => a + b);

    int? minMonth;
    double minVal = double.infinity;
    for (int i = 0; i < 12; i++) {
      if (values[i] > 0 && values[i] < minVal) {
        minVal = values[i];
        minMonth = i;
      }
    }

    final primaryColor = Theme.of(context).colorScheme.primary;

    if (totalYear == 0) {
      return const Center(
          child: Text('Bu yıl için veri yok',
              style: TextStyle(color: Colors.grey)));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Text(
            '$selectedYear Yıllık Harcama',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'Toplam: ₺${totalYear.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ),
        if (minMonth != null) ...[
          const SizedBox(height: 6),
          Center(
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '💚 En az harcama: ${_monthLabels[minMonth]}  ₺${minVal.toStringAsFixed(2)}'
                    '  (${(minVal / totalYear * 100).toStringAsFixed(1)}%)',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maxVal * 1.25,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, _, rod, __) {
                    final month = _monthLabels[group.x];
                    final pct = totalYear > 0
                        ? (rod.toY / totalYear * 100).toStringAsFixed(1)
                        : '0';
                    return BarTooltipItem(
                      '$month\n₺${rod.toY.toStringAsFixed(0)}\n$pct%',
                      const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    getTitlesWidget: (val, _) => Text(
                      _monthLabels[val.toInt()],
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    getTitlesWidget: (val, _) => Text(
                      '₺${val.toInt()}',
                      style: const TextStyle(
                          fontSize: 9, color: Colors.grey),
                    ),
                  ),
                ),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (v) => FlLine(
                  color: Colors.grey.shade200,
                  strokeWidth: 1,
                ),
              ),
              barGroups: List.generate(12, (i) {
                final isMin = i == minMonth;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      color: isMin
                          ? Colors.green.shade400
                          : (values[i] == 0
                          ? Colors.grey.shade200
                          : primaryColor),
                      width: 16,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5)),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Aylık Dağılım',
            style:
            TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 10),
        ...List.generate(12, (i) {
          final val = values[i];
          if (val == 0) return const SizedBox.shrink();
          final pct = val / totalYear * 100;
          final isMin = i == minMonth;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 32,
                  child: Text(_monthLabels[i],
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      color: isMin
                          ? Colors.green.shade400
                          : primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isMin
                        ? Colors.green.shade700
                        : Colors.grey.shade700,
                  ),
                ),
                if (isMin)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text('💚', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}