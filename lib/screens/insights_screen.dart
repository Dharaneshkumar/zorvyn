import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../constants/app_constants.dart';
import '../utils/app_utils.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  String _selectedPeriod = 'This Month';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<TransactionProvider>().loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.insights,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              'This Week',
              'This Month',
              'Last Month',
              'This Year',
            ].map((period) {
              return PopupMenuItem(
                value: period,
                child: Text(period),
              );
            }).toList(),
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.transactions.isEmpty) {
            return _buildEmptyState();
          }

          final filteredTransactions = _getFilteredTransactions(provider.transactions);
          final categoryTotals = provider.getCategoryTotals(TransactionType.expense);
          final highestSpendingCategory = _getHighestSpendingCategory(categoryTotals);
          final monthlyComparison = _getMonthlyComparison(provider.transactions);

          return RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPeriodSelector(),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildSummaryCards(filteredTransactions),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildCategoryChart(categoryTotals),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildSpendingTrends(filteredTransactions),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildTopInsights(
                    filteredTransactions,
                    highestSpendingCategory,
                    monthlyComparison,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FontAwesomeIcons.chartLine,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'No data available',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start adding transactions to see insights',
            style: GoogleFonts.poppins(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.smallPadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Row(
        children: [
          Icon(
            Icons.date_range,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Period: $_selectedPeriod',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(List<Transaction> transactions) {
    final income = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final balance = income - expenses;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Income',
            AppUtils.formatCurrency(income),
            AppColors.income,
            FontAwesomeIcons.arrowDown,
          ),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Expanded(
          child: _buildSummaryCard(
            'Expenses',
            AppUtils.formatCurrency(expenses),
            AppColors.expense,
            FontAwesomeIcons.arrowUp,
          ),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Expanded(
          child: _buildSummaryCard(
            'Balance',
            AppUtils.formatCurrency(balance),
            balance >= 0 ? AppColors.success : AppColors.error,
            FontAwesomeIcons.wallet,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(Map<String, double> categoryTotals) {
    if (categoryTotals.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalSpending = categoryTotals.values.fold(0.0, (sum, amount) => sum + amount);
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.categoryBreakdown,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sortedCategories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final category = entry.value;
                    final percentage = (category.value / totalSpending * 100);
                    final color = _getCategoryColor(index);
                    
                    return PieChartSectionData(
                      value: category.value,
                      title: '${percentage.toStringAsFixed(1)}%',
                      color: color,
                      titleStyle: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      radius: 60,
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  centerSpaceColor: AppColors.background,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            ...sortedCategories.take(5).map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(sortedCategories.indexOf(entry)),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      AppUtils.formatCurrency(entry.value),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingTrends(List<Transaction> transactions) {
    final expenseTransactions = transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();
    
    if (expenseTransactions.isEmpty) {
      return const SizedBox.shrink();
    }

    final dailyData = _getDailySpendingData(expenseTransactions);
    final maxAmount = dailyData.isNotEmpty 
        ? dailyData.reduce((a, b) => a > b ? a : b)
        : 0.0;

    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.weeklySpending,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxAmount * 1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.textPrimary,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final day = _getDayLabel(group.x.toInt());
                        final amount = AppUtils.formatCurrency(rod.toY);
                        return BarTooltipItem(
                          '$day\n$amount',
                          GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: bottomTitleWidgets,
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: leftTitleWidgets,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: dailyData.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value,
                          color: AppColors.primary,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopInsights(
    List<Transaction> transactions,
    String highestSpendingCategory,
    Map<String, double> monthlyComparison,
  ) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Insights',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildInsightItem(
              FontAwesomeIcons.trophy,
              AppStrings.highestSpending,
              highestSpendingCategory.isNotEmpty ? highestSpendingCategory : 'No data',
              AppColors.accent,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildInsightItem(
              FontAwesomeIcons.calendarCheck,
              'Transaction Count',
              '${transactions.length} transactions',
              AppColors.info,
            ),
            if (monthlyComparison.isNotEmpty) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              _buildInsightItem(
                FontAwesomeIcons.chartLine,
                'Monthly Change',
                _getMonthlyChangeText(monthlyComparison),
                _getMonthlyChangeColor(monthlyComparison),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String title, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case 'This Week':
        startDate = AppUtils.getStartOfWeek(now);
        break;
      case 'This Month':
        startDate = AppUtils.getStartOfMonth(now);
        break;
      case 'Last Month':
        startDate = DateTime(now.year, now.month - 1, 1);
        break;
      case 'This Year':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        startDate = AppUtils.getStartOfMonth(now);
    }

    DateTime endDate;
    if (_selectedPeriod == 'Last Month') {
      endDate = DateTime(now.year, now.month, 0);
    } else {
      endDate = now;
    }

    return transactions.where((t) {
      return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             t.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  String _getHighestSpendingCategory(Map<String, double> categoryTotals) {
    if (categoryTotals.isEmpty) return '';
    return categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Map<String, double> _getMonthlyComparison(List<Transaction> transactions) {
    final now = DateTime.now();
    final thisMonth = transactions.where((t) =>
        t.date.year == now.year && t.date.month == now.month);
    final lastMonth = transactions.where((t) =>
        t.date.year == (now.month == 1 ? now.year - 1 : now.year) &&
        t.date.month == (now.month == 1 ? 12 : now.month - 1));

    final thisMonthTotal = thisMonth
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final lastMonthTotal = lastMonth
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return {
      'thisMonth': thisMonthTotal,
      'lastMonth': lastMonthTotal,
    };
  }

  String _getMonthlyChangeText(Map<String, double> comparison) {
    final thisMonth = comparison['thisMonth'] ?? 0;
    final lastMonth = comparison['lastMonth'] ?? 0;
    
    if (lastMonth == 0) return 'No previous data';
    
    final change = ((thisMonth - lastMonth) / lastMonth * 100);
    final sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(1)}%';
  }

  Color _getMonthlyChangeColor(Map<String, double> comparison) {
    final thisMonth = comparison['thisMonth'] ?? 0;
    final lastMonth = comparison['lastMonth'] ?? 0;
    
    if (lastMonth == 0) return AppColors.textSecondary;
    
    final change = ((thisMonth - lastMonth) / lastMonth * 100);
    return change >= 0 ? AppColors.expense : AppColors.income;
  }

  List<double> _getDailySpendingData(List<Transaction> expenseTransactions) {
    final last7Days = AppUtils.getLast7Days();
    return last7Days.map((day) {
      final dayTransactions = expenseTransactions.where((t) {
        return t.date.year == day.year &&
               t.date.month == day.month &&
               t.date.day == day.day;
      }).toList();
      return dayTransactions.fold(0.0, (sum, t) => sum + t.amount);
    }).toList();
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    const style = TextStyle(
      fontSize: 10,
      color: AppColors.textSecondary,
    );
    
    final last7Days = AppUtils.getLast7Days();
    if (value.toInt() >= 0 && value.toInt() < last7Days.length) {
      final day = last7Days[value.toInt()];
      return SideTitleWidget(
        axisSide: meta.axisSide,
        child: Text(
          day.day.toString(),
          style: style,
        ),
      );
    }
    return const Text('');
  }

  Widget leftTitleWidgets(double value, TitleMeta meta) {
    const style = TextStyle(
      fontSize: 10,
      color: AppColors.textSecondary,
    );
    
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(
        value >= 1000 ? '${(value / 1000).toStringAsFixed(1)}k' : value.toInt().toString(),
        style: style,
      ),
    );
  }

  String _getDayLabel(int index) {
    final last7Days = AppUtils.getLast7Days();
    if (index >= 0 && index < last7Days.length) {
      return AppUtils.formatShortDate(last7Days[index]);
    }
    return '';
  }

  Color _getCategoryColor(int index) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.info,
      AppColors.warning,
      AppColors.success,
      AppColors.error,
    ];
    return colors[index % colors.length];
  }
}
