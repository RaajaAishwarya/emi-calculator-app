import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/emi_calculator.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  final _amount1 = TextEditingController(text: "1000000");
  final _rate1 = TextEditingController(text: "8.5");
  final _tenure1 = TextEditingController(text: "120");

  final _amount2 = TextEditingController(text: "1000000");
  final _rate2 = TextEditingController(text: "9.2");
  final _tenure2 = TextEditingController(text: "120");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("COMPARE LOANS", style: GoogleFonts.orbitron(fontSize: 18)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildLoanInput("OPTION A", _amount1, _rate1, _tenure1, const Color(0xFF00E5FF)),
            const SizedBox(height: 20),
            _buildLoanInput("OPTION B", _amount2, _rate2, _tenure2, const Color(0xFF9D00FF)),
            const SizedBox(height: 30),
            _buildComparisonResult(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanInput(String title, TextEditingController a, TextEditingController r, TextEditingController t, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.orbitron(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _miniField(a, "Amount")),
              const SizedBox(width: 10),
              Expanded(child: _miniField(r, "Rate %")),
              const SizedBox(width: 10),
              Expanded(child: _miniField(t, "Months")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniField(TextEditingController c, String label) {
    return TextField(
      controller: c,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildComparisonResult() {
    double emi1 = EMICalculator.calculateEMI(double.tryParse(_amount1.text) ?? 0, double.tryParse(_rate1.text) ?? 0, int.tryParse(_tenure1.text) ?? 0);
    double emi2 = EMICalculator.calculateEMI(double.tryParse(_amount2.text) ?? 0, double.tryParse(_rate2.text) ?? 0, int.tryParse(_tenure2.text) ?? 0);
    
    double total1 = emi1 * (int.tryParse(_tenure1.text) ?? 0);
    double total2 = emi2 * (int.tryParse(_tenure2.text) ?? 0);

    bool is1Better = total1 < total2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFF00FF9C).withValues(alpha: 0.1), const Color(0xFF00E5FF).withValues(alpha: 0.1)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00FF9C).withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text("ANALYSIS", style: GoogleFonts.orbitron(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF00FF9C))),
          const Divider(height: 30, color: Colors.white10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _summaryCol("OPT A", emi1, total1, const Color(0xFF00E5FF)),
              _summaryCol("OPT B", emi2, total2, const Color(0xFF9D00FF)),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              is1Better 
                ? "OPTION A saves you ₹${(total2 - total1).toStringAsFixed(0)}" 
                : "OPTION B saves you ₹${(total1 - total2).toStringAsFixed(0)}",
              style: const TextStyle(color: Color(0xFF00FF9C), fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  Widget _summaryCol(String title, double emi, double total, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text("EMI: ${emi.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white70)),
        Text("Total: ${total.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
