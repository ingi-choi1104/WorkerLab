import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../widgets/banner_ad_widget.dart';

class ParentalLeaveScreen extends StatefulWidget {
  const ParentalLeaveScreen({super.key});

  @override
  State<ParentalLeaveScreen> createState() => _ParentalLeaveScreenState();
}

class _ParentalLeaveScreenState extends State<ParentalLeaveScreen> {
  final _salaryController = TextEditingController();
  int _leaveDurationMonths = 12;
  bool _isFirstChild = true;
  bool _isBothParents = false;
  Map<String, dynamic>? _result;
  final _formatter = NumberFormat('#,###');

  @override
  void dispose() {
    _salaryController.dispose();
    super.dispose();
  }

  void _calculate() {
    final salary =
        int.tryParse(_salaryController.text.replaceAll(',', '')) ?? 0;
    if (salary <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('통상임금(월급)을 입력해주세요')),
      );
      return;
    }

    List<Map<String, dynamic>> monthlyBreakdown = [];
    int totalPayment = 0;

    for (int month = 1; month <= _leaveDurationMonths; month++) {
      int payment;
      String rate;

      if (month <= 3) {
        // 첫 3개월: 통상임금의 100% (상한 250만원)
        payment = salary;
        if (payment > 2500000) payment = 2500000;
        if (payment < 700000) payment = 700000;
        rate = '100% (상한 250만원)';
      } else {
        // 4~12개월: 통상임금의 80% (상한 150만원)
        payment = (salary * 0.8).round();
        if (payment > 1500000) payment = 1500000;
        if (payment < 700000) payment = 700000;
        rate = '80% (상한 150만원)';
      }

      // 3+3 부모육아휴직제 (부모 모두 육아휴직 시 추가 혜택)
      if (_isBothParents && month <= 3) {
        // 부모 모두 사용 시 첫 3개월 상한 상향
        final enhancedPayment = salary;
        if (enhancedPayment > 4500000) {
          payment = 4500000;
        } else {
          payment = enhancedPayment;
        }
        rate = '100% (3+3 상한 450만원)';
      }

      totalPayment += payment;
      monthlyBreakdown.add({
        'month': month,
        'payment': payment,
        'rate': rate,
      });
    }

    setState(() {
      _result = {
        'salary': salary,
        'totalPayment': totalPayment,
        'monthlyBreakdown': monthlyBreakdown,
        'duration': _leaveDurationMonths,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('육아휴직 급여 계산기'),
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
                      '급여 및 휴직 정보',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _salaryController,
                      decoration: const InputDecoration(
                        labelText: '통상임금 (월)',
                        hintText: '3,000,000',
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
                    const Text('육아휴직 기간',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [3, 6, 9, 12].map((months) {
                        final isSelected = _leaveDurationMonths == months;
                        return ChoiceChip(
                          label: Text('$months개월'),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(
                                  () => _leaveDurationMonths = months);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('첫째 자녀'),
                      subtitle: const Text('첫째 자녀 여부'),
                      value: _isFirstChild,
                      onChanged: (v) =>
                          setState(() => _isFirstChild = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      title: const Text('3+3 부모육아휴직제'),
                      subtitle:
                          const Text('부모 모두 육아휴직 사용 시 (자녀 생후 18개월 이내)'),
                      value: _isBothParents,
                      onChanged: (v) =>
                          setState(() => _isBothParents = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: _calculate,
                        child: const Text('계산하기',
                            style: TextStyle(fontSize: 16)),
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
                      const Text('총 예상 급여',
                          style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatter.format(_result!['totalPayment'])}원',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_result!['duration']}개월간',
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
                        '월별 급여 상세',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      ...(_result!['monthlyBreakdown']
                              as List<Map<String, dynamic>>)
                          .map((item) => _buildMonthRow(item)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Text(
                            '육아휴직 급여 안내',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoItem('1~3개월', '통상임금 100% (상한 250만원)'),
                      _buildInfoItem('4~12개월', '통상임금 80% (상한 150만원)'),
                      _buildInfoItem('하한액', '월 70만원'),
                      _buildInfoItem(
                          '3+3 제도', '부모 모두 사용 시 첫 3개월 상한 450만원'),
                      const SizedBox(height: 8),
                      Text(
                        '* 2025년 기준이며, 정책 변경에 따라 달라질 수 있습니다',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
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

  Widget _buildMonthRow(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '${item['month']}개월차',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              '${_formatter.format(item['payment'])}원',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Text(
            item['rate'],
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 8),
            decoration: BoxDecoration(
              color: Colors.blue[700],
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          Expanded(child: Text(content, style: const TextStyle(fontSize: 13))),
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
