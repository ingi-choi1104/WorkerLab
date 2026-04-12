import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../utils/korean_tax.dart';
import 'settings_screen.dart';
import '../widgets/banner_ad_widget.dart';

class SalaryCalculatorScreen extends StatefulWidget {
  const SalaryCalculatorScreen({super.key});

  @override
  State<SalaryCalculatorScreen> createState() => _SalaryCalculatorScreenState();
}

class _SalaryCalculatorScreenState extends State<SalaryCalculatorScreen> {
  final _salaryController = TextEditingController();
  final _dependentsController = TextEditingController(text: '1');
  final _lastYearBonusController = TextEditingController();
  final _thisMonthBonusController = TextEditingController();
  bool _includeBonus = false;
  bool _isAnnual = false;
  Map<String, dynamic>? _result;
  final _formatter = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final salary = await AppSettings.getSalary();
    final salaryType = await AppSettings.getSalaryType();
    final lastYearBonus = await AppSettings.getLastYearBonus();
    if (mounted) {
      setState(() {
        _isAnnual = salaryType == 'annual';
        if (salary > 0) {
          _salaryController.text = _formatter.format(salary);
        }
        if (lastYearBonus > 0) {
          _lastYearBonusController.text = _formatter.format(lastYearBonus);
        }
      });
    }
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _dependentsController.dispose();
    _lastYearBonusController.dispose();
    _thisMonthBonusController.dispose();
    super.dispose();
  }

  void _calculate() {
    final rawSalary =
        int.tryParse(_salaryController.text.replaceAll(',', '')) ?? 0;
    if (rawSalary <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isAnnual ? '연봉을 입력해주세요' : '월급을 입력해주세요')),
      );
      return;
    }

    final salary = _isAnnual ? rawSalary ~/ 12 : rawSalary;
    final dependents = int.tryParse(_dependentsController.text) ?? 1;
    final lastYearBonus = _includeBonus
        ? (int.tryParse(_lastYearBonusController.text.replaceAll(',', '')) ?? 0)
        : 0;
    final thisMonthBonus = _includeBonus
        ? (int.tryParse(_thisMonthBonusController.text.replaceAll(',', '')) ?? 0)
        : 0;

    setState(() {
      _result = KoreanTaxCalculator.calculate(
        monthlySalary: salary,
        dependents: dependents,
        lastYearBonus: lastYearBonus,
        thisMonthBonus: thisMonthBonus,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('실수령액 계산기'),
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
                        '급여 정보 입력',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('월급')),
                          ButtonSegment(value: true, label: Text('연봉')),
                        ],
                        selected: {_isAnnual},
                        onSelectionChanged: (v) {
                          setState(() {
                            _isAnnual = v.first;
                            _salaryController.clear();
                            _result = null;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _salaryController,
                        decoration: InputDecoration(
                          labelText: _isAnnual ? '연봉 (세전)' : '월급 (세전)',
                          hintText: _isAnnual ? '36,000,000' : '3,000,000',
                          suffixText: '원',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _ThousandsSeparatorFormatter(),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _dependentsController,
                        decoration: const InputDecoration(
                          labelText: '부양가족 수 (본인 포함)',
                          hintText: '1',
                          suffixText: '명',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 상여금 카드
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: const Text('상여금 포함',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        value: _includeBonus,
                        onChanged: (v) => setState(() => _includeBonus = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (_includeBonus) ...[
                        const SizedBox(height: 8),
                        TextField(
                          controller: _lastYearBonusController,
                          decoration: const InputDecoration(
                            labelText: '작년 연간 상여금 총액',
                            hintText: '5,000,000',
                            suffixText: '원',
                            border: OutlineInputBorder(),
                            helperText: '4대보험 보수월액에 월할 반영',
                            helperMaxLines: 2,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _ThousandsSeparatorFormatter(),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _thisMonthBonusController,
                          decoration: const InputDecoration(
                            labelText: '이번 달 상여금',
                            hintText: '1,000,000',
                            suffixText: '원',
                            border: OutlineInputBorder(),
                            helperText: '이번 달 소득세 계산에 반영',
                            helperMaxLines: 2,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _ThousandsSeparatorFormatter(),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _calculate,
                  child: const Text(
                    '계산하기',
                    style: TextStyle(fontSize: 16),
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
                        Text(
                          _result!['thisMonthBonus'] > 0
                              ? '이번 달 실수령액 (상여금 포함)'
                              : '월 실수령액',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_formatter.format(_result!['takeHomePay'])}원',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_result!['thisMonthBonus'] > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            '(월급 ${_formatter.format(_result!['monthlySalary'])}원 + 상여금 ${_formatter.format(_result!['thisMonthBonus'])}원)',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          '연 실수령액 (상여금 제외): ${_formatter.format(_result!['annualTakeHome'])}원',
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
                          '공제 내역',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_result!['insuranceBase'] != _result!['monthlySalary']) ...[
                          const SizedBox(height: 4),
                          Text(
                            '4대보험 기준 보수월액: ${_formatter.format(_result!['insuranceBase'])}원',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                        const Divider(),
                        _buildDeductionRow(
                            '국민연금', _result!['nationalPension']),
                        _buildDeductionRow(
                            '건강보험', _result!['healthInsurance']),
                        _buildDeductionRow(
                            '장기요양보험', _result!['longTermCare']),
                        _buildDeductionRow(
                            '고용보험', _result!['employmentInsurance']),
                        _buildDeductionRow(
                            '소득세', _result!['incomeTax']),
                        _buildDeductionRow(
                            '지방소득세', _result!['localIncomeTax']),
                        const Divider(),
                        _buildDeductionRow(
                          '총 공제액',
                          _result!['totalDeduction'],
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '* 2026년 기준 4대보험 요율 적용\n'
                    '* 작년 상여금은 보수월액(월급+상여금/12)에 반영되어 4대보험료에 영향\n'
                    '* 이번 달 상여금은 해당 월 소득세 계산에만 반영\n'
                    '* 소득세는 간이세액표 근사 계산이며, 실제와 다를 수 있습니다',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeductionRow(String label, int amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '${_formatter.format(amount)}원',
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.red[700] : null,
            ),
          ),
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
