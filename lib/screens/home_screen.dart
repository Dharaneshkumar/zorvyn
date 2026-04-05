import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/transaction_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../models/transaction.dart';
import '../constants/app_constants.dart';
import '../utils/app_utils.dart';
import '../widgets/transaction_chart.dart';
import '../widgets/balance_card.dart';
import '../widgets/quick_actions.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<TransactionProvider>().loadTransactions(),
      context.read<SavingsGoalProvider>().loadGoals(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: Consumer2<TransactionProvider, SavingsGoalProvider>(
            builder: (context, transactionProvider, goalProvider, child) {
              if (transactionProvider.isLoading || goalProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: AppConstants.largePadding),
                    BalanceCard(
                      balance: transactionProvider.currentBalance,
                      income: transactionProvider.totalIncome,
                      expenses: transactionProvider.totalExpenses,
                    ),
                    const SizedBox(height: AppConstants.largePadding),
                    _buildSavingsProgress(goalProvider),
                    const SizedBox(height: AppConstants.largePadding),
                    TransactionChart(
                      transactions: transactionProvider.transactions,
                    ),
                    const SizedBox(height: AppConstants.largePadding),
                    const QuickActions(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust font sizes based on screen width
        double greetingFontSize = 24;
        double subtitleFontSize = 16;
        bool useShortGreeting = false;

        if (constraints.maxWidth < 360) {
          // Small screens
          greetingFontSize = 20;
          subtitleFontSize = 14;
          useShortGreeting = true;
        } else if (constraints.maxWidth < 400) {
          // Medium screens
          greetingFontSize = 22;
          subtitleFontSize = 15;
        } else if (constraints.maxWidth > 600) {
          // Large screens/tablets
          greetingFontSize = 28;
          subtitleFontSize = 18;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppUtils.getGreeting(useShortGreeting: useShortGreeting),
              style: GoogleFonts.poppins(
                fontSize: greetingFontSize,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: constraints.maxWidth < 360 ? 2 : 4),
            Text(
              'Here\'s your financial overview',
              style: GoogleFonts.poppins(
                fontSize: subtitleFontSize,
                color: AppColors.textSecondary,
              ),
              maxLines: constraints.maxWidth < 360 ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSavingsProgress(SavingsGoalProvider goalProvider) {
    final activeGoals = goalProvider.activeGoals;
    if (activeGoals.isEmpty) {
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
                AppStrings.savingsProgress,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                'No active savings goals. Start by creating a new goal!',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
              AppStrings.savingsProgress,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            LinearProgressIndicator(
              value: goalProvider.getOverallProgress(),
              backgroundColor: AppColors.textTertiary.withValues(alpha: 0.3),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppUtils.formatCurrency(goalProvider.getTotalSavings()),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'of ${AppUtils.formatCurrency(goalProvider.getTotalTargetAmount())}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
