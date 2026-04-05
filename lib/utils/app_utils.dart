import 'package:intl/intl.dart';

class AppUtils {
  static String formatCurrency(double amount) {
    return NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(amount);
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('MMM dd').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  static DateTime getStartOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  static DateTime getEndOfWeek(DateTime date) {
    return date.add(Duration(days: DateTime.daysPerWeek - date.weekday));
  }

  static DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime getEndOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  static List<DateTime> getLast7Days() {
    final now = DateTime.now();
    return List.generate(7, (index) => now.subtract(Duration(days: 6 - index)));
  }

  static List<DateTime> getLast30Days() {
    final now = DateTime.now();
    return List.generate(
      30,
      (index) => now.subtract(Duration(days: 29 - index)),
    );
  }

  static String getGreeting({bool useShortGreeting = false}) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return useShortGreeting ? 'Morning' : 'Good Morning';
    } else if (hour < 17) {
      return useShortGreeting ? 'Afternoon' : 'Good Afternoon';
    } else {
      return useShortGreeting ? 'Evening' : 'Good Evening';
    }
  }
}
