class LoanDetails {
  final double principal;
  final double annualRate;
  final int tenureMonths;
  final DateTime startDate;
  final String currency;

  LoanDetails({
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
    required this.startDate,
    this.currency = '₹',
  });
}

class AmortizationRow {
  final int month;
  final double emi;
  final double principalPaid;
  final double interestPaid;
  final double remainingBalance;
  final DateTime date;

  AmortizationRow({
    required this.month,
    required this.emi,
    required this.principalPaid,
    required this.interestPaid,
    required this.remainingBalance,
    required this.date,
  });
}
