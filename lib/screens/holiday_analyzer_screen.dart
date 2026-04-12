import 'package:flutter/material.dart';
import '../utils/korean_holidays.dart';
import '../widgets/banner_ad_widget.dart';

class HolidayAnalyzerScreen extends StatefulWidget {
  const HolidayAnalyzerScreen({super.key});

  @override
  State<HolidayAnalyzerScreen> createState() => _HolidayAnalyzerScreenState();
}

class _HolidayAnalyzerScreenState extends State<HolidayAnalyzerScreen>
    with SingleTickerProviderStateMixin {
  late int _selectedYear;
  late int _minYear;
  late int _maxYear;
  late HolidayAnalysisResult _analysis;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _minYear = now.year;
    _maxYear = now.year + 3;
    _selectedYear = now.year;
    _analysis = KoreanHolidays.analyze(_selectedYear);
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _changeYear(int year) {
    setState(() {
      _selectedYear = year;
      _analysis = KoreanHolidays.analyze(year);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('공휴일 분석기'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '달력'),
            Tab(text: '공휴일 목록'),
            Tab(text: '연속 휴일'),
            Tab(text: '여행 추천'),
          ],
        ),
      ),
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // 연도 선택
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _selectedYear > _minYear
                        ? () => _changeYear(_selectedYear - 1)
                        : null,
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_selectedYear년',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _selectedYear < _maxYear
                        ? () => _changeYear(_selectedYear + 1)
                        : null,
                  ),
                ],
              ),
            ),
            // 요약 카드
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildSummaryCard(
                    '전체 공휴일',
                    '${_analysis.originalHolidayCount}일',
                    Icons.celebration,
                    Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryCard(
                    '실제 쉬는 날',
                    '${_analysis.effectiveHolidays}일',
                    Icons.beach_access,
                    Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryCard(
                    '주말 겹침',
                    '${_analysis.lostToWeekend}일',
                    Icons.sentiment_dissatisfied,
                    Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 탭 내용
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCalendarTab(),
                  _buildHolidayListTab(),
                  _buildConsecutiveTab(),
                  _buildTravelTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHolidayListTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _analysis.allHolidays.length,
      itemBuilder: (context, index) {
        final holiday = _analysis.allHolidays[index];
        final isWeekend = holiday.isWeekend;
        const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
        final weekday = weekdays[holiday.date.weekday - 1];

        return Card(
          color: isWeekend ? Colors.red[50] : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isWeekend
                  ? Colors.red[100]
                  : holiday.isSubstitute
                      ? Colors.blue[100]
                      : Colors.green[100],
              child: Text(
                '${holiday.date.month}/${holiday.date.day}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isWeekend ? Colors.red[700] : Colors.black87,
                ),
              ),
            ),
            title: Text(
              holiday.name,
              style: TextStyle(
                decoration: isWeekend ? TextDecoration.lineThrough : null,
                color: isWeekend ? Colors.red[400] : null,
              ),
            ),
            subtitle: Text(
              '$weekday요일${holiday.isSubstitute ? ' (대체공휴일)' : ''}${isWeekend ? ' · 주말 겹침' : ''}',
            ),
            trailing: isWeekend
                ? const Icon(Icons.weekend, color: Colors.red)
                : holiday.isSubstitute
                    ? const Icon(Icons.swap_horiz, color: Colors.blue)
                    : const Icon(Icons.check_circle, color: Colors.green),
          ),
        );
      },
    );
  }

  Widget _buildConsecutiveTab() {
    if (_analysis.consecutiveHolidays.isEmpty && _analysis.bridgeDays.isEmpty) {
      return const Center(child: Text('연속 휴일 정보가 없습니다'));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // 연속 휴일
        if (_analysis.consecutiveHolidays.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.date_range, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                const Text('연속 휴일',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ..._analysis.consecutiveHolidays.map((consecutive) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${consecutive.totalDays}일 연휴',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(consecutive.description,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: consecutive.holidays
                            .map((h) => Chip(
                                  label: Text(h.name,
                                      style: const TextStyle(fontSize: 12)),
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              )),
        ],
        // 징검다리 연휴
        if (_analysis.bridgeDays.isNotEmpty) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.flight_takeoff, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text('징검다리 연휴',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ..._analysis.bridgeDays.map((bridge) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '연차 ${bridge.annualLeaveNeeded}일 → ${bridge.totalDaysOff}일 연휴',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '효율 ${(bridge.totalDaysOff / bridge.annualLeaveNeeded).toStringAsFixed(1)}배',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[800],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(bridge.description, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  Widget _buildTravelTab() {
    if (_analysis.bridgeDays.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flight, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('징검다리 연휴가 없습니다'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Card(
          color: Colors.amber[50],
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '연차를 전략적으로 사용하면 긴 연휴를 만들 수 있어요!\n효율이 높은 순서로 정렬되어 있습니다.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ..._analysis.bridgeDays.map((bridge) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '연차 ${bridge.annualLeaveNeeded}일 → ${bridge.totalDaysOff}일 연휴',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '효율 ${(bridge.totalDaysOff / bridge.annualLeaveNeeded).toStringAsFixed(1)}배',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.flight_takeoff,
                            size: 18, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bridge.description,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  // === 달력 탭 ===

  Widget _buildCalendarTab() {
    final holidayMap = <String, HolidayInfo>{};
    for (final h in _analysis.allHolidays) {
      final key = '${h.date.month}-${h.date.day}';
      holidayMap[key] = h;
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      itemCount: 12,
      itemBuilder: (context, index) {
        return _buildMonthCalendar(index + 1, holidayMap);
      },
    );
  }

  Widget _buildMonthCalendar(int month, Map<String, HolidayInfo> holidayMap) {
    final firstDay = DateTime(_selectedYear, month, 1);
    final daysInMonth = DateTime(_selectedYear, month + 1, 0).day;
    final startOffset = firstDay.weekday % 7; // Sun=0

    // 이번 달 공휴일 목록
    final monthHolidays = _analysis.allHolidays
        .where((h) => h.date.month == month)
        .toList();

    // 주 단위로 행 생성
    List<TableRow> rows = [];

    // 헤더 행
    const dayLabels = ['일', '월', '화', '수', '목', '금', '토'];
    rows.add(TableRow(
      children: dayLabels.map((d) {
        return Container(
          height: 28,
          alignment: Alignment.center,
          child: Text(
            d,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: d == '일'
                  ? Colors.red
                  : d == '토'
                      ? Colors.blue
                      : Colors.grey[600],
            ),
          ),
        );
      }).toList(),
    ));

    // 날짜 셀 생성
    int dayCounter = 1;
    for (int week = 0; week < 6; week++) {
      if (dayCounter > daysInMonth) break;

      List<Widget> cells = [];
      for (int col = 0; col < 7; col++) {
        if ((week == 0 && col < startOffset) || dayCounter > daysInMonth) {
          cells.add(const SizedBox(height: 38));
        } else {
          cells.add(_buildDayCell(dayCounter, month, col, holidayMap));
          dayCounter++;
        }
      }
      rows.add(TableRow(children: cells));
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 월 제목
            Center(
              child: Text(
                '$_selectedYear년 $month월',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            // 달력 그리드
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: rows,
            ),
            // 이번 달 공휴일 범례
            if (monthHolidays.isNotEmpty) ...[
              const Divider(height: 16),
              ...monthHolidays.map((h) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: h.isSubstitute
                                ? Colors.blue[400]
                                : h.isWeekend
                                    ? Colors.red[300]
                                    : Colors.green[400],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${h.date.day}일',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${h.name}${h.isWeekend && !h.isSubstitute ? ' (주말)' : ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: h.isWeekend && !h.isSubstitute
                                  ? Colors.red[400]
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(
      int day, int month, int weekdayCol, Map<String, HolidayInfo> holidayMap) {
    final key = '$month-$day';
    final holiday = holidayMap[key];
    final isSunday = weekdayCol == 0;
    final isSaturday = weekdayCol == 6;

    Color textColor = Colors.black87;
    Color? bgColor;
    FontWeight fontWeight = FontWeight.normal;

    if (isSunday) textColor = Colors.red;
    if (isSaturday) textColor = Colors.blue;

    if (holiday != null) {
      fontWeight = FontWeight.bold;
      if (holiday.isSubstitute) {
        bgColor = Colors.blue[400];
        textColor = Colors.white;
      } else if (holiday.isWeekend) {
        bgColor = Colors.red[200];
        textColor = Colors.red[900]!;
      } else {
        bgColor = Colors.green[400];
        textColor = Colors.white;
      }
    }

    return Container(
      height: 38,
      alignment: Alignment.center,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: bgColor != null
            ? BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              )
            : null,
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 13,
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}
