import 'package:flutter/foundation.dart';
import '../models/savings_goal.dart';
import '../services/database_service.dart';

class SavingsGoalProvider with ChangeNotifier {
  List<SavingsGoal> _goals = [];
  bool _isLoading = false;
  String? _error;

  List<SavingsGoal> get goals => _goals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<SavingsGoal> get activeGoals =>
      _goals.where((g) => g.isActive).toList();
  
  double getTotalSavings() {
    return _goals.fold(0.0, (sum, goal) => sum + goal.currentAmount);
  }

  double getTotalTargetAmount() {
    return _goals.fold(0.0, (sum, goal) => sum + goal.targetAmount);
  }

  double getOverallProgress() {
    final total = getTotalTargetAmount();
    if (total == 0) return 0.0;
    return getTotalSavings() / total;
  }

  Future<void> loadGoals() async {
    _setLoading(true);
    try {
      _goals = await DatabaseService.getAllSavingsGoals();
      _error = null;
    } catch (e) {
      _error = 'Failed to load goals: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addGoal(SavingsGoal goal) async {
    _setLoading(true);
    try {
      await DatabaseService.insertSavingsGoal(goal);
      _goals.insert(0, goal);
      _error = null;
    } catch (e) {
      _error = 'Failed to add goal: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    _setLoading(true);
    try {
      await DatabaseService.updateSavingsGoal(goal);
      final index = _goals.indexWhere((g) => g.id == goal.id);
      if (index != -1) {
        _goals[index] = goal;
      }
      _error = null;
    } catch (e) {
      _error = 'Failed to update goal: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteGoal(String id) async {
    _setLoading(true);
    try {
      await DatabaseService.deleteSavingsGoal(id);
      _goals.removeWhere((g) => g.id == id);
      _error = null;
    } catch (e) {
      _error = 'Failed to delete goal: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateGoalProgress(String goalId, double amountToAdd) async {
    final goal = _goals.firstWhere((g) => g.id == goalId);
    final updatedGoal = goal.copyWith(
      currentAmount: goal.currentAmount + amountToAdd,
    );
    await updateGoal(updatedGoal);
  }

  List<SavingsGoal> getGoalsNearDeadline({int daysThreshold = 30}) {
    final now = DateTime.now();
    final threshold = now.add(Duration(days: daysThreshold));
    
    return activeGoals.where((goal) {
      return goal.targetDate.isBefore(threshold) && goal.currentAmount < goal.targetAmount;
    }).toList();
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
