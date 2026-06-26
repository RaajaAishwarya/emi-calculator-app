import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/loan_model.dart';
import '../services/emi_calculator.dart';

class ScheduleScreen extends StatelessWidget {
  final LoanDetails loan;

  const ScheduleScreen({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final schedule = EMICalculator.calculateAmortizationSchedule(loan);

    return Scaffold(
      appBar: AppBar(
        title: Text("PAYMENT SCHEDULE", style: GoogleFonts.orbitron(fontSize: 18)),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
            color: const Color(0xFF121212),
            child: Row(
              children: [
                _hCell("Date", 2),
                _hCell("Principal", 2),
                _hCell("Interest", 2),
                _hCell("Balance", 3),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: schedule.length,
              itemBuilder: (context, index) {
                final row = schedule[index];
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    children: [
                      _dCell(DateFormat('MMM yy').format(row.date), 2, Colors.white54),
                      _dCell("${loan.currency}${row.principalPaid.toStringAsFixed(0)}", 2, const Color(0xFF00E5FF)),
                      _dCell("${loan.currency}${row.interestPaid.toStringAsFixed(0)}", 2, const Color(0xFF9D00FF)),
                      _dCell("${loan.currency}${row.remainingBalance.toStringAsFixed(0)}", 3, const Color(0xFF00FF9C)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _hCell(String text, int flex) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _dCell(String text, int flex, Color color) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
