import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/loan_model.dart';
import '../services/emi_calculator.dart';
import '../services/storage_service.dart';
import 'result_screen.dart';
import 'comparison_screen.dart';
import 'history_screen.dart';
import 'interest_calculator_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _loanController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  String _selectedCurrency = '₹';
  bool _isTenureInYears = true;
  String _loanType = "Home";

  double _emi = 0;
  double _totalInterest = 0;
  double _totalPayable = 0;

  @override
  void initState() {
    super.initState();
    _loanController.addListener(_onInputChanged);
    _rateController.addListener(_onInputChanged);
    _tenureController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    double? principal = double.tryParse(_loanController.text);
    double? rate = double.tryParse(_rateController.text);
    int? tenure = int.tryParse(_tenureController.text);

    if (principal != null && rate != null && tenure != null && tenure > 0) {
      int months = _isTenureInYears ? tenure * 12 : tenure;
      setState(() {
        _emi = EMICalculator.calculateEMI(principal, rate, months);
        _totalInterest = EMICalculator.calculateTotalInterest(principal, _emi, months);
        _totalPayable = principal + _totalInterest;
      });
    } else {
      setState(() {
        _emi = 0;
        _totalInterest = 0;
        _totalPayable = 0;
      });
    }
  }

  void _viewDetails() async {
    double? principal = double.tryParse(_loanController.text);
    double? rate = double.tryParse(_rateController.text);
    int? tenure = int.tryParse(_tenureController.text);

    if (principal != null && rate != null && tenure != null && tenure > 0) {
      int months = _isTenureInYears ? tenure * 12 : tenure;
      final loan = LoanDetails(
        principal: principal,
        annualRate: rate,
        tenureMonths: months,
        startDate: _selectedDate,
        currency: _selectedCurrency,
      );

      await StorageService.saveLoan(loan);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ResultScreen(loan: loan)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("PRO EMI", style: GoogleFonts.orbitron(color: const Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildLoanTypeSelector(),
            const SizedBox(height: 25),
            _buildInputCard(),
            const SizedBox(height: 25),
            if (_emi > 0) _buildResultDisplay(),
            const SizedBox(height: 25),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanTypeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _typeIcon("Home", Icons.home),
        _typeIcon("Personal", Icons.person),
        _typeIcon("Car", Icons.directions_car),
      ],
    );
  }

  Widget _typeIcon(String type, IconData icon) {
    bool isSel = _loanType == type;
    return GestureDetector(
      onTap: () => setState(() => _loanType = type),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSel ? const Color(0xFF00E5FF) : const Color(0xFF121212),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isSel ? const Color(0xFF00E5FF) : Colors.white10),
            ),
            child: Icon(icon, color: isSel ? Colors.black : Colors.white54),
          ),
          const SizedBox(height: 5),
          Text(type, style: TextStyle(color: isSel ? const Color(0xFF00E5FF) : Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          _buildCurrencyAndAmount(),
          const SizedBox(height: 20),
          _buildInputField(_rateController, "Interest Rate (%)", suffix: "%"),
          const SizedBox(height: 20),
          _buildTenureField(),
          const SizedBox(height: 20),
          _buildDatePicker(),
        ],
      ),
    );
  }

  Widget _buildCurrencyAndAmount() {
    return Row(
      children: [
        Container(
          width: 70,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCurrency,
              dropdownColor: const Color(0xFF121212),
              items: ['₹', '\$', '€'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Color(0xFF00E5FF))))).toList(),
              onChanged: (v) => setState(() => _selectedCurrency = v!),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: TextFormField(
            controller: _loanController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Loan Amount"),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, {String? suffix}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, suffixText: suffix),
    );
  }

  Widget _buildTenureField() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _tenureController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: _isTenureInYears ? "Years" : "Months"),
          ),
        ),
        const SizedBox(width: 10),
        ToggleButtons(
          isSelected: [_isTenureInYears, !_isTenureInYears],
          onPressed: (i) {
            setState(() => _isTenureInYears = i == 0);
            _onInputChanged();
          },
          borderRadius: BorderRadius.circular(10),
          selectedColor: Colors.black,
          fillColor: const Color(0xFF00E5FF),
          constraints: const BoxConstraints(minHeight: 40, minWidth: 50),
          children: const [Text("YR"), Text("MO")],
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2000), lastDate: DateTime(2101));
        if (d != null) setState(() => _selectedDate = d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Start Date: ${DateFormat('MMM yyyy').format(_selectedDate)}", style: const TextStyle(color: Colors.white70)),
            const Icon(Icons.calendar_month, color: Color(0xFF00E5FF), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResultDisplay() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF9D00FF).withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          const Text("ESTIMATED MONTHLY EMI", style: TextStyle(color: Colors.white38, fontSize: 10)),
          Text("$_selectedCurrency ${_emi.toStringAsFixed(2)}", style: GoogleFonts.orbitron(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF00FF9C))),
          const Divider(height: 30, color: Colors.white10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniRes("Interest", _totalInterest),
              _miniRes("Total", _totalPayable),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniRes(String l, double v) {
    return Column(children: [Text(l, style: const TextStyle(color: Colors.white38, fontSize: 10)), Text("$_selectedCurrency ${v.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold))]);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_emi > 0)
          ElevatedButton(
            onPressed: _viewDetails,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black, minimumSize: const Size.fromHeight(55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
            child: Text("VIEW ANALYSIS & CHART", style: GoogleFonts.orbitron(fontWeight: FontWeight.bold)),
          ),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InterestCalculatorScreen())), child: const Text("Open Interest Calculator", style: TextStyle(color: Color(0xFF00FF9C)))),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0A0A0A),
      child: ListView(
        children: [
          DrawerHeader(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF9D00FF)])), child: Center(child: Text("SMART FINANCE", style: GoogleFonts.orbitron(color: Colors.black, fontWeight: FontWeight.bold)))),
          _dItem(Icons.compare, "Comparison", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ComparisonScreen()))),
          _dItem(Icons.history, "History", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()))),
          _dItem(Icons.percent, "Interest Calc", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InterestCalculatorScreen()))),
        ],
      ),
    );
  }

  Widget _dItem(IconData i, String t, VoidCallback o) => ListTile(leading: Icon(i, color: const Color(0xFF00E5FF)), title: Text(t, style: const TextStyle(color: Colors.white)), onTap: o);
}
