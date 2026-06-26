import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/loan_model.dart';
import '../services/storage_service.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("LOGS", style: GoogleFonts.orbitron(fontSize: 18)),
        backgroundColor: Colors.transparent,
      ),
      body: FutureBuilder<List<LoanDetails>>(
        future: StorageService.getHistory(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)));
          final history = snapshot.data!;
          if (history.isEmpty) return const Center(child: Text("NO DATA", style: TextStyle(color: Colors.white24)));

          return ListView.builder(
            itemCount: history.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final loan = history[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: ListTile(
                  leading: const Icon(Icons.bolt, color: Color(0xFF00E5FF)),
                  title: Text(
                    "${loan.currency}${loan.principal.toStringAsFixed(0)}",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${loan.annualRate}% • ${loan.tenureMonths} mo",
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white24),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ResultScreen(loan: loan))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
