import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const primaryDark = Color(0xFF3730A3);
  static const secondary = Color(0xFF10B981);
  static const accent = Color(0xFFF59E0B);
  static const background = Color(0xFFF9FAFB);
  static const surface = Color(0xFFFFFFFF);
  static const error = Color(0xFFEF4444);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);
  
  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFEF4444);
  
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

class AppStrings {
  static const appName = 'Personal Finance';
  static const home = 'Home';
  static const transactions = 'Transactions';
  static const goals = 'Goals';
  static const insights = 'Insights';
  
  static const currentBalance = 'Current Balance';
  static const totalIncome = 'Total Income';
  static const totalExpenses = 'Total Expenses';
  static const savingsProgress = 'Savings Progress';
  
  static const addTransaction = 'Add Transaction';
  static const editTransaction = 'Edit Transaction';
  static const deleteTransaction = 'Delete Transaction';
  static const amount = 'Amount';
  static const category = 'Category';
  static const description = 'Description';
  static const date = 'Date';
  static const type = 'Type';
  static const income = 'Income';
  static const expense = 'Expense';
  
  static const addGoal = 'Add Goal';
  static const editGoal = 'Edit Goal';
  static const goalName = 'Goal Name';
  static const targetAmount = 'Target Amount';
  static const currentAmount = 'Current Amount';
  static const targetDate = 'Target Date';
  
  static const weeklySpending = 'Weekly Spending';
  static const categoryBreakdown = 'Category Breakdown';
  static const monthlyTrend = 'Monthly Trend';
  static const highestSpending = 'Highest Spending';
  
  static const cancel = 'Cancel';
  static const save = 'Save';
  static const delete = 'Delete';
  static const confirm = 'Confirm';
  static const areYouSure = 'Are you sure?';
  static const thisActionCannotBeUndone = 'This action cannot be undone.';
}

class AppConstants {
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;
  
  static const List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Other Income',
  ];
  
  static const List<String> expenseCategories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Entertainment',
    'Bills & Utilities',
    'Healthcare',
    'Education',
    'Other',
  ];
}
