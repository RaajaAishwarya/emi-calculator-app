import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

// Simplified calculation logic for testing
double calculateEMI(double p, double r, double n) {
  if (r == 0) return p / n;
  r = r / 12 / 100;
  return (p * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
}

void main() {
  group('EMI Calculation Logic Tests', () {
    test('Standard EMI Calculation', () {
      double principal = 1000000;
      double rate = 10.0;
      double tenureMonths = 60; // 5 years
      
      double emi = calculateEMI(principal, rate, tenureMonths);
      
      // Expected EMI for 10L @ 10% for 5 years is approx 21247
      expect(emi, closeTo(21247, 1));
    });

    test('Small Loan Amount EMI Calculation', () {
      double principal = 1000;
      double rate = 10.0;
      double tenureMonths = 12;
      
      double emi = calculateEMI(principal, rate, tenureMonths);
      
      expect(emi, closeTo(88, 1));
    });

    test('Zero Interest EMI Calculation', () {
      double principal = 120000;
      double rate = 0;
      double tenureMonths = 12;
      
      double emi = calculateEMI(principal, rate, tenureMonths);
      
      expect(emi, 10000);
    });

    test('Higher Interest EMI Calculation', () {
      double principal = 500000;
      double rate = 15.0;
      double tenureMonths = 24;
      
      double emi = calculateEMI(principal, rate, tenureMonths);
      
      expect(emi, closeTo(24243, 1));
    });
  });
}
