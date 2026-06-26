import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/loan_model.dart';

class StorageService {
  static const String _historyKey = 'emi_history';

  static Future<void> saveLoan(LoanDetails loan) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_historyKey) ?? [];
    
    final loanMap = {
      'principal': loan.principal,
      'annualRate': loan.annualRate,
      'tenureMonths': loan.tenureMonths,
      'startDate': loan.startDate.toIso8601String(),
      'currency': loan.currency,
    };
    
    history.insert(0, jsonEncode(loanMap));
    if (history.length > 10) history.removeLast(); // Keep last 10
    
    await prefs.setStringList(_historyKey, history);
  }

  static Future<List<LoanDetails>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_historyKey) ?? [];
    
    return history.map((e) {
      final map = jsonDecode(e);
      return LoanDetails(
        principal: map['principal'],
        annualRate: map['annualRate'],
        tenureMonths: map['tenureMonths'],
        startDate: DateTime.parse(map['startDate']),
        currency: map['currency'],
      );
    }).toList();
  }
}
