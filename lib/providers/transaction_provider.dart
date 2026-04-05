import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Transaction> get incomeTransactions =>
      _transactions.where((t) => t.type == TransactionType.income).toList();
  
  List<Transaction> get expenseTransactions =>
      _transactions.where((t) => t.type == TransactionType.expense).toList();

  double get totalIncome => incomeTransactions
      .fold(0.0, (sum, transaction) => sum + transaction.amount);
  
  double get totalExpenses => expenseTransactions
      .fold(0.0, (sum, transaction) => sum + transaction.amount);
  
  double get currentBalance => totalIncome - totalExpenses;

  Future<void> loadTransactions() async {
    _setLoading(true);
    try {
      _transactions = await DatabaseService.getAllTransactions();
      _error = null;
    } catch (e) {
      _error = 'Failed to load transactions: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    _setLoading(true);
    try {
      await DatabaseService.insertTransaction(transaction);
      _transactions.insert(0, transaction);
      _error = null;
    } catch (e) {
      _error = 'Failed to add transaction: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    _setLoading(true);
    try {
      await DatabaseService.updateTransaction(transaction);
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
      }
      _error = null;
    } catch (e) {
      _error = 'Failed to update transaction: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTransaction(String id) async {
    _setLoading(true);
    try {
      await DatabaseService.deleteTransaction(id);
      _transactions.removeWhere((t) => t.id == id);
      _error = null;
    } catch (e) {
      _error = 'Failed to delete transaction: $e';
    } finally {
      _setLoading(false);
    }
  }

  List<Transaction> getTransactionsByCategory(String category) {
    return _transactions
        .where((t) => t.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions
        .where((t) => t.date.isAfter(start.subtract(const Duration(days: 1))) &&
                     t.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  Map<String, double> getCategoryTotals(TransactionType type) {
    Map<String, double> categoryTotals = {};
    final filteredTransactions = _transactions.where((t) => t.type == type);
    
    for (var transaction in filteredTransactions) {
      categoryTotals[transaction.category] = 
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
    }
    
    return categoryTotals;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
