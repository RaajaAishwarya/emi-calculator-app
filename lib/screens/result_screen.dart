import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/loan_model.dart';
import '../services/emi_calculator.dart';
import '../services/pdf_service.dart';
import '../widgets/chart_widget.dart';
import 'schedule_screen.dart';

class ResultScreen extends StatelessWidget {
  final LoanDetails loan;

  const ResultScreen({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    double emi = EMICalculator.calculateEMI(
      loan.principal,
      loan.annualRate,
      loan.tenureMonths,
    );
    double totalInterest = EMICalculator.calculateTotalInterest(
      loan.principal,
      emi,
      loan.tenureMonths,
    );
    double totalPayable = loan.principal + totalInterest;

    return Scaffold(
      appBar: AppBar(
        title: Text("LOAN ANALYSIS", style: GoogleFonts.orbitron(fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF00E5FF)),
            onPressed: () => PdfService.generateEmiReport(loan),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildResultCard(emi, totalInterest, totalPayable),
            const SizedBox(height: 30),
            _buildChartSection(totalInterest),
            const SizedBox(height: 30),
            _buildPrepaymentSection(context),
            const SizedBox(height: 30),
            _buildScheduleButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(double emi, double interest, double total) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF9D00FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D00FF).withValues(alpha: 0.2),
            blurRadius: 15,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          const Text("MONTHLY REPAYMENT", style: TextStyle(color: Colors.white54, letterSpacing: 2)),
          const SizedBox(height: 10),
          Text(
            "${loan.currency} ${emi.toStringAsFixed(2)}",
            style: GoogleFonts.orbitron(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF00FF9C),
              shadows: [const Shadow(color: Color(0xFF00FF9C), blurRadius: 10)],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(color: Colors.white10),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn("INTEREST PAYABLE", interest, const Color(0xFF9D00FF)),
              _buildInfoColumn("TOTAL PAYABLE", total, const Color(0xFF00E5FF)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 5),
        Text(
          "${loan.currency}${value.toStringAsFixed(0)}",
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildChartSection(double totalInterest) {
    return Column(
      children: [
        Text("LOAN DISTRIBUTION", style: GoogleFonts.orbitron(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 20),
        PrincipalInterestPieChart(
          principal: loan.principal,
          interest: totalInterest,
        ),
      ],
    );
  }

  Widget _buildPrepaymentSection(BuildContext context) {
    final controller = TextEditingController();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Text("PREPAYMENT CALCULATOR", style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 15),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: "Extra One-time Payment",
              labelStyle: TextStyle(color: Colors.white30),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () {
              double extra = double.tryParse(controller.text) ?? 0;
              if (extra > 0) {
                double newP = (loan.principal - extra).clamp(0, double.infinity);
                double newEmi = EMICalculator.calculateEMI(newP, loan.annualRate, loan.tenureMonths);
                _showPrepaymentDialog(context, extra, newEmi);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              side: const BorderSide(color: Color(0xFF00FF9C)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("SIMULATE REDUCTION", style: TextStyle(color: Color(0xFF00FF9C))),
          ),
        ],
      ),
    );
  }

  void _showPrepaymentDialog(BuildContext context, double extra, double newEmi) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        title: const Text("SIMULATION RESULT", style: TextStyle(color: Color(0xFF00FF9C))),
        content: Text(
          "By paying ${loan.currency}$extra now, your monthly EMI would drop to ${loan.currency}${newEmi.toStringAsFixed(2)}",
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE", style: TextStyle(color: Color(0xFF00E5FF)))),
        ],
      ),
    );
  }

  Widget _buildScheduleButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ScheduleScreen(loan: loan))),
      icon: const Icon(Icons.list_alt),
      label: const Text("AMORTIZATION SCHEDULE"),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF00E5FF),
        side: const BorderSide(color: Color(0xFF00E5FF)),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
