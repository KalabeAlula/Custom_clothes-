class CurrencyFormatter {
  // Helper function to format currency as Ethiopian Birr
  static String formatCurrency(double amount) {
    return 'Br ${amount.toStringAsFixed(2)}';
  }
}
