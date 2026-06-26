import 'dart:math';
import '../models/loan_model.dart';

class EMICalculator {
  static double calculateEMI(double p, double annualRate, int n) {
    if (p <= 0 || n <= 0) return 0;
    double r = annualRate / 12 / 100;
    if (r == 0) return p / n;
    return (p * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
  }

  static List<AmortizationRow> calculateAmortizationSchedule(LoanDetails loan) {
    List<AmortizationRow> schedule = [];
    double balance = loan.principal;
    double r = loan.annualRate / 12 / 100;
    double emi = calculateEMI(loan.principal, loan.annualRate, loan.tenureMonths);

    for (int i = 1; i <= loan.tenureMonths; i++) {
      double interestPaid = balance * r;
      double principalPaid = emi - interestPaid;
      balance -= principalPaid;
      if (balance < 0) balance = 0;

      schedule.add(AmortizationRow(
        month: i,
        emi: emi,
        principalPaid: principalPaid,
        interestPaid: interestPaid,
        remainingBalance: balance,
        date: DateTime(loan.startDate.year, loan.startDate.month + i, loan.startDate.day),
      ));
    }
    return schedule;
  }

  static double calculateTotalInterest(double principal, double emi, int months) {
    return (emi * months) - principal;
  }
}
