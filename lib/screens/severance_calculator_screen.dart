import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../widgets/banner_ad_widget.dart';

class SeveranceCalculatorScreen extends StatefulWidget {
  const SeveranceCalculatorScreen({super.key});

  @override
  State<SeveranceCalculatorScreen> createState() =>
      _SeveranceCalculatorScreenState();
}

class _SeveranceCalculatorScreenState extends State<SeveranceCalculatorScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _salaryController = TextEditingController();
  final _bonusController = TextEditingController(text: '0');
  final _otherController = TextEditingController(text: '0');
  Map<String, dynamic>? _result;
  final _formatter = NumberFormat('#,###');

  @override
  void dispose() {
    _salaryController.dispose();
    _bonusController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime(2020),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      helpText: '입사일',
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: '퇴사일',
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  void _calculate() {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('입사일과 퇴사일을 선택해주세요')),
      );
      return;
    }

    final salary =
        int.tryParse(_salaryController.text.replaceAll(',', '')) ?? 0;
    if (salary <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최근 3개월 월 평균 급여를 입력해주세요')),
      );
      return;
    }

    final bonus =
        int.tryParse(_bonusController.text.replaceAll(',', '')) ?? 0;
    final other =
        int.tryParse(_otherController.text.replaceAll(',', '')) ?? 0;

    final totalDays = _endDate!.difference(_startDate!).inDays;

    if (totalDays < 365) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('퇴직금은 1년 이상 근무 시 발생합니다')),
      );
      return;
    }

    // 퇴직금 계산
    // 1일 평균임금 = (최근 3개월 총 급여) / 90일
    // 연간 상여금의 3/12 (3개월분)
    final threeMonthSalary = salary * 3;
    final threeMonthBonus = (bonus * 3 / 12).round();
    final threeMonthOther = (other * 3 / 12).round();
    final totalThreeMonth = threeMonthSalary + threeMonthBonus + threeMonthOther;
    final dailyWage = totalThreeMonth / 90;

    // 퇴직금 = 1일 평균임금 × 30일 × (재직일수/365)
    final severancePay = (dailyWage * 30 * totalDays / 365).round();

    final years = totalDays ~/ 365;
    final months = (totalDays % 365) ~/ 30;
    final days = totalDays % 30;

    setState(() {
      _result = {
        'totalDays': totalDays,
        'years': years,
        'months': months,
        'days': days,
        'dailyWage': dailyWage.round(),
        'threeMonthTotal': totalThreeMonth,
        'severancePay': severancePay,
        'afterTax': _calculateAfterTax(severancePay, totalDays),
      };
    });
  }

  int _calculateAfterTax(int severancePay, int totalDays) {
    // 퇴직소득세 간이 계산
    final years = totalDays ~/ 365;
    if (years <= 0) return severancePay;

    // 퇴직소득공제 (근속연수공제)
    int serviceDeduction;
    if (years <= 5) {
      serviceDeduction = years * 1000000;
    } else if (years <= 10) {
      serviceDeduction = 5000000 + (years - 5) * 2000000;
    } else if (years <= 20) {
      serviceDeduction = 15000000 + (years - 10) * 2500000;
    } else {
      serviceDeduction = 40000000 + (years - 20) * 3000000;
    }

    // 환산급여
    double taxableIncome = (severancePay - serviceDeduction).toDouble();
    if (taxableIncome <= 0) return severancePay;

    final annualized = taxableIncome * 12 / years;

    // 환산급여 공제
    double annualizedDeduction;
    if (annualized <= 8000000) {
      annualizedDeduction = annualized;
    } else if (annualized <= 70000000) {
      annualizedDeduction = 8000000 + (annualized - 8000000) * 0.6;
    } else if (annualized <= 100000000) {
      annualizedDeduction = 45200000 + (annualized - 70000000) * 0.55;
    } else {
      annualizedDeduction = 61700000 + (annualized - 100000000) * 0.45;
    }

    final taxBase = annualized - annualizedDeduction;
    if (taxBase <= 0) return severancePay;

    // 세율 적용
    double tax;
    if (taxBase <= 14000000) {
      tax = taxBase * 0.06;
    } else if (taxBase <= 50000000) {
      tax = 840000 + (taxBase - 14000000) * 0.15;
    } else if (taxBase <= 88000000) {
      tax = 6240000 + (taxBase - 50000000) * 0.24;
    } else {
      tax = 15360000 + (taxBase - 88000000) * 0.35;
    }

    // 실제 퇴직소득세 = 환산산출세액 × 근속연수 / 12
    final actualTax = (tax * years / 12).round();
    final localTax = (actualTax * 0.1).round();

    return severancePay - actualTax - localTax;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('퇴직금 계산기'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '근무 정보',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateButton(
                            label: '입사일',
                            date: _startDate,
                            onTap: _selectStartDate,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.arrow_forward),
                        ),
                        Expanded(
                          child: _buildDateButton(
                            label: '퇴사일',
                            date: _endDate,
                            onTap: _selectEndDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _salaryController,
                      decoration: const InputDecoration(
                        labelText: '최근 3개월 월 평균 급여 (세전)',
                        suffixText: '원',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ThousandsSeparatorFormatter(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _bonusController,
                      decoration: const InputDecoration(
                        labelText: '연간 상여금 (선택)',
                        suffixText: '원',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ThousandsSeparatorFormatter(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _otherController,
                      decoration: const InputDecoration(
                        labelText: '연간 기타수당 (선택)',
                        suffixText: '원',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ThousandsSeparatorFormatter(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: _calculate,
                        child: const Text('계산하기', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('예상 퇴직금', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatter.format(_result!['severancePay'])}원',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '세후 약 ${_formatter.format(_result!['afterTax'])}원',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '계산 상세',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      _buildDetailRow('재직기간',
                          '${_result!['years']}년 ${_result!['months']}개월 ${_result!['days']}일'),
                      _buildDetailRow('총 재직일수',
                          '${_formatter.format(_result!['totalDays'])}일'),
                      _buildDetailRow('최근 3개월 총 급여',
                          '${_formatter.format(_result!['threeMonthTotal'])}원'),
                      _buildDetailRow('1일 평균임금',
                          '${_formatter.format(_result!['dailyWage'])}원'),
                      const Divider(),
                      _buildDetailRow(
                        '퇴직금 (세전)',
                        '${_formatter.format(_result!['severancePay'])}원',
                        isBold: true,
                      ),
                      _buildDetailRow(
                        '퇴직금 (세후)',
                        '${_formatter.format(_result!['afterTax'])}원',
                        isBold: true,
                        color: Colors.blue[700],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '* 퇴직소득세는 간이 계산이며 실제와 다를 수 있습니다\n* 퇴직금 = 1일 평균임금 × 30일 × (재직일수/365)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(
              date != null
                  ? DateFormat('yyyy.MM.dd').format(date)
                  : '선택',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: date != null ? null : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color,
              )),
        ],
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  final _formatter = NumberFormat('#,###');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final number = int.tryParse(newValue.text.replaceAll(',', ''));
    if (number == null) return oldValue;
    final formatted = _formatter.format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
