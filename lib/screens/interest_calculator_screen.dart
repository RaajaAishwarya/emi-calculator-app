import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

class InterestCalculatorScreen extends StatefulWidget {
  const InterestCalculatorScreen({super.key});

  @override
  State<InterestCalculatorScreen> createState() => _InterestCalculatorScreenState();
}

class _InterestCalculatorScreenState extends State<InterestCalculatorScreen> {
  final _pController = TextEditingController();
  final _rController = TextEditingController();
  final _tController = TextEditingController();
  bool _isCompound = false;

  double _interest = 0;
  double _total = 0;

  void _calculate() {
    double p = double.tryParse(_pController.text) ?? 0;
    double r = double.tryParse(_rController.text) ?? 0;
    double t = double.tryParse(_tController.text) ?? 0;

    if (p > 0 && r > 0 && t > 0) {
      setState(() {
        if (_isCompound) {
          _total = p * pow((1 + (r / 100)), t);
          _interest = _total - p;
        } else {
          _interest = (p * r * t) / 100;
          _total = p + _interest;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("INTEREST CALC", style: GoogleFonts.orbitron(fontSize: 18)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF00FF9C).withValues(alpha: 0.5)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _pController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Principal Amount"),
                    onChanged: (_) => _calculate(),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _rController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Rate of Interest (%)"),
                    onChanged: (_) => _calculate(),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _tController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Time (Years)"),
                    onChanged: (_) => _calculate(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Compound Interest", style: TextStyle(color: Colors.white70)),
                      Switch(
                        value: _isCompound,
                        onChanged: (v) {
                          setState(() => _isCompound = v);
                          _calculate();
                        },
                        activeThumbColor: const Color(0xFF00FF9C),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            if (_total > 0)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF00E5FF)),
                ),
                child: Column(
                  children: [
                    _row("Interest", _interest),
                    const Divider(color: Colors.white10, height: 20),
                    _row("Total Amount", _total),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54)),
        Text(val.toStringAsFixed(2), style: GoogleFonts.orbitron(color: const Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
      ],
    );
  }
}
