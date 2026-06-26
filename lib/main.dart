import 'package:flutter/material.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const EMIApp());
}

class EMIApp extends StatelessWidget {
  const EMIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: ' EMI ProCalc ',
      theme: ThemeData(
        primaryColor: const Color(0xFF007BFF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007BFF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      ),
      home: const EMIScreen(),
    );
  }
}

enum CalculatorMode { emi, loanAmount, tenure, interestRate }

class EMIScreen extends StatefulWidget {
  const EMIScreen({super.key});

  @override
  State<EMIScreen> createState() => _EMIScreenState();
}

class _EMIScreenState extends State<EMIScreen> {
  String? _loanError, _rateError, _tenureError, _emiError, _prepayError;

  void _validateAndCalculate() {
    setState(() {
      _loanError = null;
      _rateError = null;
      _tenureError = null;
      _emiError = null;
    });
    calculate();
  }
  // Localization Map with 9 languages and 6 FAQs
  final Map<String, Map<String, String>> _translations = const {
    "English": {
      "app_title": "EMI ProCalc",
      "menu_emi": "EMI Calculator",
      "menu_amount": "Loan Amount Calculator",
      "menu_tenure": "Loan Tenure Calculator",
      "menu_rate": "Interest Rate Calculator",
      "menu_comp": "Loan Comparison",
      "menu_faq": "FAQ",
      "menu_lang": "Change Language",
      "loan_amount": "Loan Amount",
      "interest_rate": "Interest Rate (%)",
      "loan_tenure": "Loan Tenure",
      "desired_emi": "Desired EMI",
      "years": "Yr",
      "months": "Mo",
      "result_emi": "Monthly EMI",
      "result_amount": "Affordable Loan Amount",
      "result_tenure": "Required Tenure",
      "result_rate": "Actual Interest Rate",
      "total_interest": "Total Interest",
      "total_payment": "Total Payment",
      "breakup_title": "Payment Breakup",
      "view_amort": "View Amortization Schedule",
      "prepayment_title": "Prepayment Calculator",
      "extra_pay": "Extra One-time Payment",
      "calc_new_emi": "Calculate New EMI",
      "download_pdf": "Download PDF Report",
      "month": "Month",
      "principal": "Principal",
      "interest": "Interest",
      "balance": "Balance",
      "faq_q1": "What is EMI?",
      "faq_a1": "EMI stands for Equated Monthly Installment. It is a fixed payment amount made by a borrower to a lender at a specified date each calendar month.",
      "faq_q2": "How is EMI calculated?",
      "faq_a2": "The EMI formula is: [P x R x (1+R)^N]/[(1+R)^N-1], where P is Principal, R is monthly interest rate, and N is the number of months.",
      "faq_q3": "What is an Amortization Schedule?",
      "faq_a3": "It is a table detailing each periodic payment on a loan. It shows the amount of principal and interest that make up each payment.",
      "faq_q4": "What is a Loan Prepayment?",
      "faq_a4": "Prepayment is the payment of a loan before its due date. This reduces the outstanding principal amount and saves on total interest.",
      "faq_q5": "How does interest rate affect EMI?",
      "faq_a5": "Higher interest rates lead to higher EMI amounts for the same principal and tenure, as the cost of borrowing increases.",
      "faq_q6": "Can I change loan tenure later?",
      "faq_a6": "Tenure can sometimes be changed through loan restructuring or refinancing, though banks may charge fees for this process.",
    },
    "Hindi": {
      "app_title": "वित्त कैलकुलेटर",
      "menu_emi": "ईएमआई कैलकुलेटर",
      "menu_amount": "ऋण राशि कैलकुलेटर",
      "menu_tenure": "ऋण अवधि कैलकुलेटर",
      "menu_rate": "ब्याज दर कैलकुलेटर",
      "menu_comp": "ऋण तुलना",
      "menu_faq": "सामान्य प्रश्न",
      "menu_lang": "भाषा बदलें",
      "loan_amount": "ऋण राशि",
      "interest_rate": "ब्याज दर (%)",
      "loan_tenure": "ऋण अवधि",
      "desired_emi": "वांछित ईएमआई",
      "years": "वर्ष",
      "months": "माह",
      "result_emi": "मासिक ईएमआई",
      "result_amount": "किफायती ऋण राशि",
      "result_tenure": "आवश्यक अवधि",
      "result_rate": "वास्तविक ब्याज दर",
      "total_interest": "कुल ब्याज",
      "total_payment": "कुल भुगतान",
      "breakup_title": "भुगतान विवरण",
      "view_amort": "परिशोधन अनुसूची देखें",
      "prepayment_title": "पूर्व भुगतान कैलकुलेटर",
      "extra_pay": "अतिरिक्त एकमुश्त भुगतान",
      "calc_new_emi": "नई ईएमआई की गणना करें",
      "download_pdf": "पीडीएफ रिपोर्ट डाउनलोड करें",
      "month": "माह",
      "principal": "मूलधन",
      "interest": "ब्याज",
      "balance": "शेष",
      "faq_q1": "ईएमआई क्या है?",
      "faq_a1": "ईएमआई का मतलब 'समान मासिक किस्त' है। यह उधारकर्ता द्वारा ऋणदाता को हर महीने एक निश्चित तिथि पर दी जाने वाली राशि है।",
      "faq_q2": "ईएमआई की गणना कैसे की जाती है?",
      "faq_a2": "ईएमआई फॉर्मूला है: [P x R x (1+R)^N]/[(1+R)^N-1], जहां P मूलधन है, R मासिक ब्याज दर है, और N महीनों की संख्या है।",
      "faq_q3": "परिशोधन अनुसूची (Amortization Schedule) क्या है?",
      "faq_a3": "यह एक तालिका है जो ऋण पर प्रत्येक भुगतान का विवरण देती है। यह प्रत्येक किस्त में मूलधन और ब्याज की राशि दिखाती है।",
      "faq_q4": "ऋण पूर्व भुगतान (Prepayment) क्या है?",
      "faq_a4": "पूर्व भुगतान नियत तारीख से पहले ऋण का भुगतान करना है। इससे बकाया मूलधन कम हो जाता है और कुल ब्याज की बचत होती है।",
      "faq_q5": "ब्याज दर ईएमआई को कैसे प्रभावित करती है?",
      "faq_a5": "उच्च ब्याज दरों के कारण समान मूलधन और अवधि के लिए ईएमआई राशि बढ़ जाती है, क्योंकि उधार लेने की लागत बढ़ जाती है।",
      "faq_q6": "क्या मैं बाद में ऋण अवधि बदल सकता हूँ?",
      "faq_a6": "ऋण पुनर्गठन या पुनर्वित्त के माध्यम से अवधि बदली जा सकती है, हालांकि बैंक इसके लिए शुल्क ले सकते हैं।",
    },
    "Tamil": {
      "app_title": "நிதி கால்குலேட்டர்",
      "menu_emi": "ஈஎம்ஐ கால்குலேட்டர்",
      "menu_amount": "கடன் தொகை கால்குலேட்டர்",
      "menu_tenure": "கடன் கால கால்குலேட்டர்",
      "menu_rate": "வட்டி விகித கால்குலேட்டர்",
      "menu_comp": "கடன் ஒப்பீடு",
      "menu_faq": "கேள்வி பதில்",
      "menu_lang": "மொழியை மாற்றவும்",
      "loan_amount": "கடன் தொகை",
      "interest_rate": "வட்டி விகிதம் (%)",
      "loan_tenure": "கடன் காலம்",
      "desired_emi": "விரும்பிய ஈஎம்ஐ",
      "years": "ஆண்டு",
      "months": "மாதம்",
      "result_emi": "மாதாந்திர ஈஎம்ஐ",
      "result_amount": "மலிவு கடன் தொகை",
      "result_tenure": "தேவைப்படும் காலம்",
      "result_rate": "உண்மையான வட்டி விகிதம்",
      "total_interest": "மொத்த வட்டி",
      "total_payment": "மொத்தத் தொகை",
      "breakup_title": "மொத்தக் கொடுப்பனவு விவரம்",
      "view_amort": "தவணை அட்டவணையைப் பார்க்கவும்",
      "prepayment_title": "முன்பணம் செலுத்தும் கால்குலேட்டர்",
      "extra_pay": "கூடுதல் ஒருமுறை கட்டணம்",
      "calc_new_emi": "புதிய ஈஎம்ஐ கணக்கிடுக",
      "download_pdf": "PDF அறிக்கையை பதிவிறக்கவும்",
      "faq_q1": "ஈஎம்ஐ என்றால் என்ன?",
      "faq_a1": "ஈஎம்ஐ என்பது சமமான மாதாந்திர தவணை ஆகும். இது கடனைத் திருப்பிச் செலுத்தும் நிலையான தொகையாகும்.",
      "faq_q2": "ஈஎம்ஐ எவ்வாறு கணக்கிடப்படுகிறது?",
      "faq_a2": "சூத்திரம்: [P x R x (1+R)^N]/[(1+R)^N-1]. இதில் P அசல், R மாத வட்டி, N மாதங்களின் எண்ணிக்கை.",
      "faq_q3": "தவணை அட்டவணை என்றால் என்ன?",
      "faq_a3": "இது ஒவ்வொரு மாதமும் நீங்கள் செலுத்தும் அசல் மற்றும் வட்டி விவரங்களைக் காட்டும் ஒரு அட்டவணை ஆகும்.",
      "faq_q4": "முன்பணம் செலுத்துதல் (Prepayment) என்றால் என்ன?",
      "faq_a4": "கடனை அதன் காலத்திற்கு முன்பே திருப்பிச் செலுத்துவது முன்பணம் செலுத்துதல் எனப்படும். இது வட்டியை மிச்சப்படுத்தும்.",
      "faq_q5": "வட்டி விகிதம் ஈஎம்ஐ-யை எவ்வாறு பாதிக்கும்?",
      "faq_a5": "வட்டி விகிதம் அதிகரித்தால், உங்கள் மாத ஈஎம்ஐ தொகையும் அதிகரிக்கும்.",
      "faq_q6": "கடன் காலத்தை மாற்ற முடியுமா?",
      "faq_a6": "வங்கியின் நிபந்தனைகளுக்கு உட்பட்டு கடன் காலத்தை மாற்றியமைக்க முடியும்.",
    },
    "Telugu": {
      "app_title": "ఫైనాన్స్ కాలిక్యులేటర్",
      "menu_emi": "EMI కాలిక్యులేటర్",
      "menu_amount": "రుణ మొత్తం కాలిక్యులేటర్",
      "menu_tenure": "రుణ కాలపరిమితి కాలిక్యులేటర్",
      "menu_rate": "వడ్డీ రేటు కాలిక్యులేటర్",
      "menu_comp": "రుణ పోలిక",
      "menu_faq": "ప్రశ్నలు",
      "menu_lang": "భాష మార్చండి",
      "loan_amount": "రుణ మొత్తం",
      "interest_rate": "వడ్డీ రేటు (%)",
      "loan_tenure": "రుణ కాలపరిమితి",
      "desired_emi": "కావలసిన EMI",
      "years": "సంవత్సరాలు",
      "months": "నెలలు",
      "result_emi": "నెలవారీ EMI",
      "result_amount": "సరసమైన రుణ మొత్తం",
      "result_tenure": "అవసరమైన కాలపరిమితి",
      "result_rate": "అసలు వడ్డీ రేటు",
      "total_interest": "మొత్తం వడ్డీ",
      "total_payment": "మొత్తం చెల్లింపు",
      "download_pdf": "PDF ని డౌన్‌లోడ్ చేయండి",
      "faq_q1": "EMI అంటే ఏమిటి?",
      "faq_a1": "EMI అంటే ప్రతి నెలా చెల్లించాల్సిన సమాన వాయిదా మొత్తం.",
      "faq_q2": "EMI ఎలా లెక్కిస్తారు?",
      "faq_a2": "EMI ఫార్ములా: [P x R x (1+R)^N]/[(1+R)^N-1]. P అంటే అసలు మొత్తం.",
      "faq_q3": "అమోర్టైజేషన్ షెడ్యూల్ అంటే ఏమిటి?",
      "faq_a3": "ఇది రుణ కాలపరిమితిలో ప్రతి నెలా చెల్లించే అసలు మరియు వడ్డీ వివరాల పట్టిక.",
      "faq_q4": "రుణ ముందస్తు చెల్లింపు (Prepayment) అంటే ఏమిటి?",
      "faq_a4": "గడువు కంటే ముందే రుణాన్ని చెల్లించడం వల్ల వడ్డీ భారం తగ్గుతుంది.",
      "faq_q5": "వడ్డీ రేటు EMI పై ఎలాంటి ప్రభావం చూపుతుంది?",
      "faq_a5": "వడ్డీ రేటు పెరిగితే EMI మొత్తం కూడా పెరుగుతుంది.",
      "faq_q6": "రుణ కాలాన్ని మధ్యలో మార్చుకోవచ్చా?",
      "faq_a6": "బ్యాంకు నిబంధనల ప్రకారం రుణ కాలాన్ని రీస్ట్రక్చర్ చేసుకోవచ్చు.",
    },
    "Marathi": {
      "app_title": "फायनान्स कॅल्क्युलेटर",
      "menu_emi": "EMI कॅल्क्युलेटर",
      "menu_amount": "कर्ज रक्कम कॅल्क्युलेटर",
      "menu_tenure": "कर्ज कालावधी कॅल्क्युलेटर",
      "menu_rate": "ब्याज दर कॅल्क्युलेटर",
      "menu_comp": "कर्ज तुलना",
      "menu_faq": "नेहमीचे प्रश्न",
      "menu_lang": "भाषा बदला",
      "loan_amount": "कर्जाची रक्कम",
      "interest_rate": "ब्याज दर (%)",
      "loan_tenure": "कर्जाचा कालावधी",
      "desired_emi": "इच्छित EMI",
      "result_emi": "मासिक EMI",
      "total_interest": "एकूण व्याज",
      "download_pdf": "PDF डाउनलोड करा",
      "faq_q1": "EMI म्हणजे काय?",
      "faq_a1": "EMI म्हणजे दरमहा फेडावयाचा समान हप्ता.",
      "faq_q2": "EMI ची गणना कशी केली जाते?",
      "faq_a2": "सूत्र: [P x R x (1+R)^N]/[(1+R)^N-1]. P म्हणजे मुद्दल रक्कम.",
      "faq_q3": "अमॉर्टिझेशन शेड्यूल काय आहे?",
      "faq_a3": "ही एक सारणी आहे जी प्रत्येक हप्त्यातील मुद्दल आणि व्याजाचा तपशील देते.",
      "faq_q4": "कर्ज पूर्वपेमेंट (Prepayment) म्हणजे काय?",
      "faq_a4": "मुदतीपूर्वी कर्ज फेडल्यास व्याजात बचत होते.",
      "faq_q5": "व्याज दराचा EMI वर काय परिणाम होतो?",
      "faq_a5": "व्याज दर वाढल्यास EMI ची रक्कम देखील वाढते.",
      "faq_q6": "मी कर्जाचा कालावधी नंतर बदलू शकतो का?",
      "faq_a6": "बँकेच्या परवानगीने कर्जाची पुनर्रचना करून कालावधी बदलता येतो.",
    },
    "Bengali": {
      "app_title": "ফাইন্যান্স ক্যালকুলেটর",
      "menu_emi": "EMI ক্যালকুলেটর",
      "menu_amount": "ঋণের পরিমাণ ক্যালকুলেটর",
      "menu_tenure": "ঋণের মেয়াদ ক্যালকুলেটর",
      "menu_rate": "সুদের হার ক্যালকুলেটর",
      "menu_comp": "ঋণ তুলনা",
      "menu_faq": "প্রশ্নোত্তর",
      "menu_lang": "ভাষা পরিবর্তন করুন",
      "loan_amount": "ঋণের পরিমাণ",
      "interest_rate": "সুদের হার (%)",
      "loan_tenure": "ঋণের মেয়াদ",
      "desired_emi": "কাঙ্ক্ষিত EMI",
      "faq_q1": "EMI কি?",
      "faq_a1": "EMI হল প্রতি মাসে ঋণ পরিশোধের জন্য নির্ধারিত সমান কিস্তি।",
      "faq_q2": "EMI কিভাবে গণনা করা হয়?",
      "faq_a2": "সূত্র: [P x R x (1+R)^N]/[(1+R)^N-1]। এখানে P হল ঋণের আসল টাকা।",
      "faq_q3": "অ্যামোর্টাইজেশন শিডিউল কি?",
      "faq_a3": "এটি এমন একটি তালিকা যা দেখায় প্রতিটি কিস্তিতে কত টাকা আসল এবং কত টাকা সুদ দেওয়া হচ্ছে।",
      "faq_q4": "লোন প্রিপেমেন্ট কি?",
      "faq_a4": "সময়ের আগে ঋণের টাকা জমা দেওয়াকে প্রিপেমেন্ট বলে। এতে সুদের খরচ কমে।",
      "faq_q5": "সুদের হার EMI-কে কীভাবে প্রভাবিত করে?",
      "faq_a5": "সুদের হার বাড়লে EMI-এর পরিমাণও বাড়ে।",
      "faq_q6": "আমি কি পরে ঋণের মেয়াদ পরিবর্তন করতে পারি?",
      "faq_a6": "ব্যাংকের নিয়ম অনুযায়ী লোন রিস্ট্রাকচারিং-এর মাধ্যমে মেয়াদ পরিবর্তন করা সম্ভব।",
    }
  };

  String _currentLanguage = "English";
  String t(String key) => _translations[_currentLanguage]?[key] ?? key;

  CalculatorMode _mode = CalculatorMode.emi;

  // Variables for calculation
  double loanAmount = 1000000;
  double interestRate = 10.0;
  double tenure = 5;
  double emiInput = 21247;
  bool isTenureInYears = true;

  // Controllers for typed input
  final TextEditingController _loanTextController = TextEditingController();
  final TextEditingController _rateTextController = TextEditingController();
  final TextEditingController _tenureTextController = TextEditingController();
  final TextEditingController _emiInputTextController = TextEditingController();
  final TextEditingController _prepaymentTextController = TextEditingController();

  // Prepayment
  double prepaymentAmount = 0;
  double newEmiResult = 0;

  // Calculated Results
  double emiResult = 0;
  double amountResult = 0;
  double tenureResult = 0;
  double rateResult = 0;
  double totalInterest = 0;
  double totalPayment = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loanTextController.text = loanAmount.toStringAsFixed(0);
    _rateTextController.text = interestRate.toStringAsFixed(1);
    _tenureTextController.text = tenure.toStringAsFixed(0);
    _emiInputTextController.text = emiInput.toStringAsFixed(0);
    _prepaymentTextController.text = prepaymentAmount.toStringAsFixed(0);
    calculate();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLanguage = prefs.getString('language') ?? "English";
      int modeIndex = prefs.getInt('mode') ?? 0;
      _mode = CalculatorMode.values[modeIndex];
    });
    calculate();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _currentLanguage);
    await prefs.setInt('mode', _mode.index);
  }

  void calculate() {
    double p = loanAmount;
    double r = interestRate / 12 / 100;
    double n = isTenureInYears ? tenure * 12 : tenure;
    double e = emiInput;
    


    switch (_mode) {
      case CalculatorMode.emi:
        if (r == 0) {
          emiResult = p / n;
        } else {
          emiResult = (p * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
        }
        totalPayment = emiResult * n;
        totalInterest = totalPayment - p;
        break;

      case CalculatorMode.loanAmount:
        if (r == 0) {
          amountResult = e * n;
        } else {
          amountResult = (e * (pow(1 + r, n) - 1)) / (r * pow(1 + r, n));
        }
        totalPayment = e * n;
        totalInterest = totalPayment - amountResult;
        break;

      case CalculatorMode.tenure:
        if (r == 0) {
          tenureResult = p / e;
        } else {
          if (e <= p * r) {
            tenureResult = 0;
          } else {
            tenureResult = log(e / (e - p * r)) / log(1 + r);
          }
        }
        totalPayment = e * tenureResult;
        totalInterest = totalPayment - p;
        break;

      case CalculatorMode.interestRate:
        rateResult = _solveForRate(p, e, n.toInt()) * 12 * 100;
        totalPayment = e * n;
        totalInterest = totalPayment - p;
        break;
    }

    setState(() {});
  }

  double _solveForRate(double p, double e, int n) {
    double low = 0;
    double high = 100;
    for (int i = 0; i < 40; i++) {
      double mid = (low + high) / 2;
      double r = mid / 100;
      double val = (p * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
      if (val > e) {
        high = mid;
      } else {
        low = mid;
      }
    }
    return low / 100;
  }

  void _calculatePrepayment() {
    double p = loanAmount - prepaymentAmount;
    if (p < 0) p = 0;
    double r = interestRate / 12 / 100;
    double n = isTenureInYears ? tenure * 12 : tenure;
    if (r == 0) {
      newEmiResult = p / n;
    } else {
      newEmiResult = (p * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
    }
    setState(() {});
  }

  Future<void> _downloadPdf() async {
    final pdf = pw.Document();
    final schedule = _getAmortizationData();

    if (!mounted) return;
    
    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text(t("app_title"))),
          pw.Paragraph(text: "${t("loan_amount")}: ₹${loanAmount.toStringAsFixed(0)}"),
          pw.Paragraph(text: "${t("interest_rate")}: ${interestRate.toStringAsFixed(2)}%"),
          pw.Paragraph(text: "${t("loan_tenure")}: ${tenure.toStringAsFixed(0)} ${isTenureInYears ? t("years") : t("months")}"),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: [t("month"), t("principal"), t("interest"), t("balance")],
            data: schedule.map((row) => [
              row.month.toString(),
              row.principal.toStringAsFixed(0),
              row.interest.toStringAsFixed(0),
              row.balance.toStringAsFixed(0),
            ]).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  List<AmortRow> _getAmortizationData() {
    double p = _mode == CalculatorMode.loanAmount ? amountResult : loanAmount;
    double r = _mode == CalculatorMode.interestRate ? rateResult / 12 / 100 : interestRate / 12 / 100;
    double n = _mode == CalculatorMode.tenure ? tenureResult : (isTenureInYears ? tenure * 12 : tenure);
    double e = _mode == CalculatorMode.emi ? emiResult : emiInput;

    List<AmortRow> data = [];
    double balance = p;
    for (int i = 1; i <= n.toInt(); i++) {
      double interest = balance * r;
      double principal = e - interest;
      balance -= principal;
      if (balance < 0) balance = 0;
      data.add(AmortRow(i, principal, interest, balance));
    }
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMI ProCalc', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(onPressed: _downloadPdf, icon: const Icon(Icons.picture_as_pdf, color: Colors.blue)),
        ],
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCalculatorHeader(),
            const SizedBox(height: 20),
            _buildInputSection(),
            const SizedBox(height: 20),
            _buildResultCard(),
            const SizedBox(height: 10),
            _buildAmortizationLink(),
            const SizedBox(height: 30),
            _buildPrepaymentSection(),
            const SizedBox(height: 30),
            _buildChartSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorHeader() {
    String title = "";
    switch (_mode) {
      case CalculatorMode.emi: title = t("menu_emi"); break;
      case CalculatorMode.loanAmount: title = t("menu_amount"); break;
      case CalculatorMode.tenure: title = t("menu_tenure"); break;
      case CalculatorMode.interestRate: title = t("menu_rate"); break;
    }
    return Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue));
  }

  Widget _buildInputSection() {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_mode != CalculatorMode.loanAmount)
              _buildSliderWithTypedRow(t("loan_amount"), loanAmount, 0, 10000000, _loanTextController, (v) {
                setState(() { loanAmount = v; _validateAndCalculate(); });
              }, prefix: "₹", errorText: _loanError),
            if (_mode != CalculatorMode.interestRate)
              _buildSliderWithTypedRow(t("interest_rate"), interestRate, 0, 25, _rateTextController, (v) {
                setState(() { interestRate = v; _validateAndCalculate(); });
              }, suffix: "%", errorText: _rateError),
            if (_mode != CalculatorMode.tenure)
              _buildTenureInputWithTyped(),
            if (_mode == CalculatorMode.loanAmount || _mode == CalculatorMode.tenure || _mode == CalculatorMode.interestRate)
              _buildSliderWithTypedRow(t("desired_emi"), emiInput, 1000, 500000, _emiInputTextController, (v) {
                setState(() { emiInput = v; _validateAndCalculate(); });
              }, prefix: "₹", errorText: _emiError),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderWithTypedRow(String label, double value, double min, double max, TextEditingController controller, Function(double) onChanged, {String? prefix, String? suffix, String? errorText}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            SizedBox(
              width: 140,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  prefixText: prefix,
                  suffixText: suffix,
                  errorText: errorText,
                  errorStyle: const TextStyle(fontSize: 10),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                ),
                onChanged: (val) {
                  double? parsed = double.tryParse(val);
                  if (parsed != null) {
                    onChanged(parsed);
                  }
                },
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: label == t("loan_amount") ? (max - min) ~/ 1000 : null,
          onChanged: (v) {
            controller.text = v.toStringAsFixed(0);
            onChanged(v);
          },
          activeColor: Colors.blue[700],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildTenureInputWithTyped() {
    double maxTenure = isTenureInYears ? 30 : 360;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(t("loan_tenure")),
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _tenureTextController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      errorText: _tenureError,
                      errorStyle: const TextStyle(fontSize: 10),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                    ),
                    onChanged: (val) {
                      double? parsed = double.tryParse(val);
                      if (parsed != null) {
                        setState(() {
                          tenure = parsed;
                          _validateAndCalculate();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 5),
                ToggleButtons(
                  isSelected: [isTenureInYears, !isTenureInYears],
                  onPressed: (index) {
                    setState(() {
                      if (index == 0 && !isTenureInYears) {
                        tenure = (tenure / 12).clamp(1, 30);
                        isTenureInYears = true;
                      } else if (index == 1 && isTenureInYears) {
                        tenure = (tenure * 12).clamp(1, 360);
                        isTenureInYears = false;
                      }
                      _tenureTextController.text = tenure.toStringAsFixed(0);
                      calculate();
                    });
                  },
                  borderRadius: BorderRadius.circular(5),
                  constraints: const BoxConstraints(minHeight: 25, minWidth: 40),
                  children: [Text(t("years")), Text(t("months"))],
                ),
              ],
            ),
          ],
        ),
        Slider(
          value: tenure.clamp(1, maxTenure),
          min: 1,
          max: maxTenure,
          onChanged: (v) {
            setState(() { 
              tenure = v; 
              _tenureTextController.text = v.toStringAsFixed(0);
              calculate(); 
            });
          },
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    String label = "";
    double val = 0;
    switch (_mode) {
      case CalculatorMode.emi: label = t("result_emi"); val = emiResult; break;
      case CalculatorMode.loanAmount: label = t("result_amount"); val = amountResult; break;
      case CalculatorMode.tenure: label = t("result_tenure"); val = tenureResult; break;
      case CalculatorMode.interestRate: label = t("result_rate"); val = rateResult; break;
    }

    String displayVal = _mode == CalculatorMode.tenure 
        ? "${val.toStringAsFixed(1)} ${t("months")}"
        : _mode == CalculatorMode.interestRate
            ? "${val.toStringAsFixed(2)} %"
            : "₹${val.toStringAsFixed(0)}";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(displayVal, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue[800])),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniResult(t("total_interest"), totalInterest),
              _miniResult(t("total_payment"), totalPayment),
            ],
          )
        ],
      ),
    );
  }

  Widget _miniResult(String label, double val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        Text("₹${val.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAmortizationLink() {
    return TextButton.icon(
      onPressed: () {
        double p = _mode == CalculatorMode.loanAmount ? amountResult : loanAmount;
        double r = _mode == CalculatorMode.interestRate ? rateResult : interestRate;
        double n = _mode == CalculatorMode.tenure ? tenureResult : (isTenureInYears ? tenure * 12 : tenure);
        Navigator.push(context, MaterialPageRoute(builder: (_) => AmortizationScreen(p, r, n, _currentLanguage, _translations)));
      },
      icon: const Icon(Icons.table_chart_outlined),
      label: Text(t("view_amort")),
    );
  }

  Widget _buildPrepaymentSection() {
    return Card(
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(t("prepayment_title"), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 10),
            _buildSliderWithTypedRow(t("extra_pay"), prepaymentAmount, 0, loanAmount, _prepaymentTextController, (v) {
              setState(() {
                prepaymentAmount = v;
                _prepayError = (v < 0) ? "Cannot be negative" : null;
                if (_prepayError == null) _calculatePrepayment();
              });
            }, prefix: "₹", errorText: _prepayError),
            if (newEmiResult > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text("${t("result_emi")}: ₹${newEmiResult.toStringAsFixed(0)}", 
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection() {
    double p = _mode == CalculatorMode.loanAmount ? amountResult : loanAmount;
    double principalPercent = (p / totalPayment) * 100;
    double interestPercent = (totalInterest / totalPayment) * 100;

    return Column(
      children: [
        Text(t("breakup_title"), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(value: p, title: "${principalPercent.toStringAsFixed(1)}%", color: Colors.blue, radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                PieChartSectionData(value: totalInterest, title: "${interestPercent.toStringAsFixed(1)}%", color: Colors.orange, radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF007BFF)),
            child: Center(child: Text(t("app_title"), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
          ),
          _drawerItem(Icons.calculate, t("menu_emi"), () { setState(() { _mode = CalculatorMode.emi; }); _saveSettings(); Navigator.pop(context); calculate(); }),
          _drawerItem(Icons.account_balance_wallet, t("menu_amount"), () { setState(() { _mode = CalculatorMode.loanAmount; }); _saveSettings(); Navigator.pop(context); calculate(); }),
          _drawerItem(Icons.timer, t("menu_tenure"), () { setState(() { _mode = CalculatorMode.tenure; }); _saveSettings(); Navigator.pop(context); calculate(); }),
          _drawerItem(Icons.percent, t("menu_rate"), () { setState(() { _mode = CalculatorMode.interestRate; }); _saveSettings(); Navigator.pop(context); calculate(); }),
          _drawerItem(Icons.compare_arrows, t("menu_comp"), () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => ComparisonScreen(_currentLanguage, _translations)));
          }),
          const Divider(),
          _drawerItem(Icons.language, t("menu_lang"), _showLanguageDialog),
          _drawerItem(Icons.help_outline, t("menu_faq"), () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => FAQScreen(_currentLanguage, _translations))); }),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(leading: Icon(icon, color: Colors.blue), title: Text(label), onTap: onTap);
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choose Language"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _translations.keys.map((lang) {
              return RadioListTile(
                title: Text(lang),
                value: lang,
                // ignore: deprecated_member_use
                groupValue: _currentLanguage,
                // ignore: deprecated_member_use
                onChanged: (val) {
                  setState(() => _currentLanguage = val.toString());
                  _saveSettings();
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class AmortRow {
  final int month;
  final double principal;
  final double interest;
  final double balance;
  AmortRow(this.month, this.principal, this.interest, this.balance);
}

// ================= AMORTIZATION =================

class AmortizationScreen extends StatelessWidget {
  final double loan;
  final double rate;
  final double tenureMonths;
  final String lang;
  final Map<String, Map<String, String>> translations;

  const AmortizationScreen(this.loan, this.rate, this.tenureMonths, this.lang, this.translations, {super.key});

  String t(String key) => translations[lang]?[key] ?? key;

  List<AmortRow> _getAmortizationData() {
    double r = rate / 12 / 100;
    int n = tenureMonths.toInt();
    double emi = (r == 0) ? (loan / n) : (loan * r * pow(1 + r, n)) / (pow(1 + r, n) - 1);

    List<AmortRow> data = [];
    double balance = loan;
    for (int i = 1; i <= n; i++) {
      double interest = balance * r;
      double principal = emi - interest;
      balance -= principal;
      if (balance < 0) balance = 0;
      data.add(AmortRow(i, principal, interest, balance));
    }
    return data;
  }

  Future<void> _downloadPdf() async {
    final pdf = pw.Document();
    final schedule = _getAmortizationData();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text(t("view_amort"))),
          pw.Paragraph(text: "${t("loan_amount")}: ₹${loan.toStringAsFixed(0)}"),
          pw.Paragraph(text: "${t("interest_rate")}: ${rate.toStringAsFixed(2)}%"),
          pw.Paragraph(text: "${t("loan_tenure")}: ${tenureMonths.toStringAsFixed(0)} ${t("months")}"),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: [t("month"), t("principal"), t("interest"), t("balance")],
            data: schedule.map((row) => [
              row.month.toString(),
              row.principal.toStringAsFixed(0),
              row.interest.toStringAsFixed(0),
              row.balance.toStringAsFixed(0),
            ]).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final rows = _getAmortizationData();

    return Scaffold(
      appBar: AppBar(
        title: Text(t("view_amort")),
        actions: [
          IconButton(onPressed: _downloadPdf, icon: const Icon(Icons.picture_as_pdf)),
        ],
      ),
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(t("month"))),
              DataColumn(label: Text(t("principal"))),
              DataColumn(label: Text(t("interest"))),
              DataColumn(label: Text(t("balance"))),
            ],
            rows: rows.map((r) => DataRow(cells: [
              DataCell(Text(r.month.toString())),
              DataCell(Text(r.principal.toStringAsFixed(0))),
              DataCell(Text(r.interest.toStringAsFixed(0))),
              DataCell(Text(r.balance.toStringAsFixed(0))),
            ])).toList(),
          ),
        ),
      ),
    );
  }
}

// ================= COMPARISON =================

class ComparisonScreen extends StatefulWidget {
  final String lang;
  final Map<String, Map<String, String>> translations;
  const ComparisonScreen(this.lang, this.translations, {super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  double p1 = 1000000, r1 = 8, n1 = 5;
  double p2 = 1000000, r2 = 10, n2 = 5;

  final TextEditingController _p1Controller = TextEditingController();
  final TextEditingController _r1Controller = TextEditingController();
  final TextEditingController _n1Controller = TextEditingController();

  final TextEditingController _p2Controller = TextEditingController();
  final TextEditingController _r2Controller = TextEditingController();
  final TextEditingController _n2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _p1Controller.text = p1.toStringAsFixed(0);
    _r1Controller.text = r1.toStringAsFixed(1);
    _n1Controller.text = n1.toStringAsFixed(0);
    _p2Controller.text = p2.toStringAsFixed(0);
    _r2Controller.text = r2.toStringAsFixed(1);
    _n2Controller.text = n2.toStringAsFixed(0);
  }

  String t(String key) => widget.translations[widget.lang]?[key] ?? key;

  double calc(double p, double r, double n) {
    double rate = r / 12 / 100;
    double months = n * 12;
    if (rate == 0) return p / months;
    return (p * rate * pow(1 + rate, months)) / (pow(1 + rate, months) - 1);
  }

  @override
  Widget build(BuildContext context) {
    double emi1 = calc(p1, r1, n1);
    double emi2 = calc(p2, r2, n2);

    return Scaffold(
      appBar: AppBar(title: Text(t("menu_comp"))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _compCard("Loan 1", p1, r1, n1, _p1Controller, _r1Controller, _n1Controller, (p, r, n) { setState(() { p1 = p; r1 = r; n1 = n; }); }),
            const SizedBox(height: 20),
            _compCard("Loan 2", p2, r2, n2, _p2Controller, _r2Controller, _n2Controller, (p, r, n) { setState(() { p2 = p; r2 = r; n2 = n; }); }),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Text("Loan 1 EMI: ₹${emi1.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18)),
                  Text("Loan 2 EMI: ₹${emi2.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18)),
                  const Divider(),
                  Text("Difference: ₹${(emi2 - emi1).abs().toStringAsFixed(0)}", 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _compCard(String title, double p, double r, double n, TextEditingController pc, TextEditingController rc, TextEditingController nc, Function(double, double, double) onChange) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _miniTypedRow("Amount", p, 0, 10000000, pc, (v) => onChange(v, r, n), prefix: "₹"),
            _miniTypedRow("Rate (%)", r, 0, 25, rc, (v) => onChange(p, v, n), suffix: "%"),
            _miniTypedRow("Years", n, 0, 30, nc, (v) => onChange(p, r, v)),
          ],
        ),
      ),
    );
  }

  Widget _miniTypedRow(String label, double value, double min, double max, TextEditingController controller, Function(double) onChanged, {String? prefix, String? suffix}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            SizedBox(
              width: 100,
              height: 30,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  prefixText: prefix,
                  suffixText: suffix,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                ),
                onChanged: (val) {
                  double? parsed = double.tryParse(val);
                  if (parsed != null) {
                    onChanged(parsed);
                  }
                },
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: label == "Amount" ? (max - min) ~/ 1000 : null,
          onChanged: (v) {
            controller.text = v.toStringAsFixed(0);
            onChanged(v);
          },
        ),
      ],
    );
  }
}

// ================= FAQ =================

class FAQScreen extends StatelessWidget {
  final String lang;
  final Map<String, Map<String, String>> translations;
  const FAQScreen(this.lang, this.translations, {super.key});

  String t(String key) => translations[lang]?[key] ?? key;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t("menu_faq"))),
      body: ListView(
        children: [
          ExpansionTile(
            title: Text(t("faq_q1")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a1")))],
          ),
          ExpansionTile(
            title: Text(t("faq_q2")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a2")))],
          ),
          ExpansionTile(
            title: Text(t("faq_q3")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a3")))],
          ),
          ExpansionTile(
            title: Text(t("faq_q4")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a4")))],
          ),
          ExpansionTile(
            title: Text(t("faq_q5")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a5")))],
          ),
          ExpansionTile(
            title: Text(t("faq_q6")),
            children: [Padding(padding: const EdgeInsets.all(16), child: Text(t("faq_a6")))],
          ),
        ],
      ),
    );
  }
}
