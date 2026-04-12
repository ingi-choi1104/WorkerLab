import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/banner_ad_widget.dart';

class AnnualLeaveScreen extends StatefulWidget {
  const AnnualLeaveScreen({super.key});

  @override
  State<AnnualLeaveScreen> createState() => _AnnualLeaveScreenState();
}

class _AnnualLeaveScreenState extends State<AnnualLeaveScreen> {
  DateTime? _startDate;
  Map<String, dynamic>? _result;

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      helpText: '입사일을 선택하세요',
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _calculate();
      });
    }
  }

  void _calculate() {
    if (_startDate == null) return;

    final now = DateTime.now();
    final totalDays = now.difference(_startDate!).inDays;
    final years = totalDays ~/ 365;
    final months = (totalDays % 365) ~/ 30;

    int annualLeave;
    String explanation;
    List<Map<String, dynamic>> yearlyBreakdown = [];

    if (totalDays < 365) {
      // 1년 미만: 1개월 개근 시 1일
      annualLeave = months;
      explanation = '입사 1년 미만: 1개월 개근 시 1일 발생\n현재 $months개월 근무 → $annualLeave일';
    } else {
      // 1년차: 15일
      // 이후 2년마다 +1일 (최대 25일)
      annualLeave = 15 + ((years - 1) ~/ 2);
      if (annualLeave > 25) annualLeave = 25;
      explanation = '근속 $years년 $months개월 → 연차 $annualLeave일';
    }

    // 연차별 변동 추이
    for (int y = 0; y <= years + 2 && y <= 30; y++) {
      int leave;
      if (y == 0) {
        leave = 11; // 최대 11일 (1년 미만)
      } else {
        leave = 15 + ((y - 1) ~/ 2);
        if (leave > 25) leave = 25;
      }
      yearlyBreakdown.add({
        'year': y,
        'leave': leave,
        'isCurrent': y == years,
      });
    }

    setState(() {
      _result = {
        'totalDays': totalDays,
        'years': years,
        'months': months,
        'annualLeave': annualLeave,
        'explanation': explanation,
        'yearlyBreakdown': yearlyBreakdown,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('연차 계산기'),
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
                      '입사일 선택',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today),
                            const SizedBox(width: 12),
                            Text(
                              _startDate != null
                                  ? DateFormat('yyyy년 MM월 dd일')
                                      .format(_startDate!)
                                  : '입사일을 선택하세요',
                              style: TextStyle(
                                fontSize: 16,
                                color: _startDate != null
                                    ? null
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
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
                      const Text(
                        '올해 연차 일수',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_result!['annualLeave']}일',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '근속 ${_result!['years']}년 ${_result!['months']}개월 (총 ${_result!['totalDays']}일)',
                          style: const TextStyle(fontSize: 14),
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
                        '근속연수별 연차 변동',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...(_result!['yearlyBreakdown']
                              as List<Map<String, dynamic>>)
                          .map((item) => _buildYearRow(item)),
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
                        '연차 산정 기준 (근로기준법)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow('1년 미만', '1개월 개근 시 1일 (최대 11일)'),
                      _buildInfoRow('1년 이상', '15일'),
                      _buildInfoRow('3년 이상', '16일 (2년마다 +1일)'),
                      _buildInfoRow('최대', '25일'),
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

  Widget _buildYearRow(Map<String, dynamic> item) {
    final isCurrent = item['isCurrent'] as bool;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isCurrent
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              item['year'] == 0 ? '1년 미만' : '${item['year']}년차',
              style: TextStyle(
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: (item['leave'] as int) / 25,
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      '${item['leave']}일',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isCurrent)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text('← 현재', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String period, String days) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(period, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Text(days),
        ],
      ),
    );
  }
}
