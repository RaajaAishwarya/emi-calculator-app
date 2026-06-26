import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/loan_model.dart';
import 'emi_calculator.dart';

class PdfService {
  static Future<void> generateEmiReport(LoanDetails loan) async {
    final pdf = pw.Document();
    final schedule = EMICalculator.calculateAmortizationSchedule(loan);
    final emi = EMICalculator.calculateEMI(loan.principal, loan.annualRate, loan.tenureMonths);

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text("EMI Loan Report")),
          pw.Paragraph(text: "Loan Amount: ${loan.currency}${loan.principal}"),
          pw.Paragraph(text: "Interest Rate: ${loan.annualRate}%"),
          pw.Paragraph(text: "Tenure: ${loan.tenureMonths} Months"),
          pw.Paragraph(text: "Monthly EMI: ${loan.currency}${emi.toStringAsFixed(2)}"),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Month', 'Principal Paid', 'Interest Paid', 'Balance'],
            data: schedule.map((row) => [
              row.month.toString(),
              row.principalPaid.toStringAsFixed(2),
              row.interestPaid.toStringAsFixed(2),
              row.remainingBalance.toStringAsFixed(2),
            ]).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
