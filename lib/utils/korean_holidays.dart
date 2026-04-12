class HolidayInfo {
  final DateTime date;
  final String name;
  final bool isSubstitute;

  const HolidayInfo({
    required this.date,
    required this.name,
    this.isSubstitute = false,
  });

  bool get isWeekend => date.weekday == 6 || date.weekday == 7;
}

class HolidayAnalysisResult {
  final int year;
  final List<HolidayInfo> allHolidays;
  final List<HolidayInfo> weekendOverlaps;
  final List<ConsecutiveHoliday> consecutiveHolidays;
  final List<BridgeDay> bridgeDays;

  HolidayAnalysisResult({
    required this.year,
    required this.allHolidays,
    required this.weekendOverlaps,
    required this.consecutiveHolidays,
    required this.bridgeDays,
  });

  int get originalHolidayCount =>
      allHolidays.where((h) => !h.isSubstitute).length;

  int get effectiveHolidays =>
      allHolidays.where((h) => !h.isWeekend).length;

  int get lostToWeekend {
    final weekendOriginals =
        allHolidays.where((h) => !h.isSubstitute && h.isWeekend).length;
    final substituteOnWeekdays =
        allHolidays.where((h) => h.isSubstitute && !h.isWeekend).length;
    final lost = weekendOriginals - substituteOnWeekdays;
    return lost > 0 ? lost : 0;
  }
}

class ConsecutiveHoliday {
  final DateTime startDate;
  final DateTime endDate;
  final List<HolidayInfo> holidays;
  final String description;

  ConsecutiveHoliday({
    required this.startDate,
    required this.endDate,
    required this.holidays,
    required this.description,
  });

  int get totalDays => endDate.difference(startDate).inDays + 1;
}

class BridgeDay {
  final DateTime bridgeDate;
  final String description;
  final int totalDaysOff;
  final int annualLeaveNeeded;

  BridgeDay({
    required this.bridgeDate,
    required this.description,
    required this.totalDaysOff,
    required this.annualLeaveNeeded,
  });
}

class KoreanHolidays {
  static List<HolidayInfo> getHolidays(int year) {
    switch (year) {
      case 2024:
        return _holidays2024();
      case 2025:
        return _holidays2025();
      case 2026:
        return _holidays2026();
      case 2027:
        return _holidays2027();
      case 2028:
        return _holidays2028();
      case 2029:
        return _holidays2029();
      default:
        return _getFixedHolidays(year);
    }
  }

  static List<HolidayInfo> _holidays2024() {
    return [
      HolidayInfo(date: DateTime(2024, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2024, 2, 9), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2024, 2, 10), name: '설날'),
      HolidayInfo(date: DateTime(2024, 2, 11), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2024, 2, 12), name: '대체공휴일 (설날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2024, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2024, 4, 10), name: '제22대 국회의원선거'),
      HolidayInfo(date: DateTime(2024, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2024, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(2024, 5, 6), name: '대체공휴일 (어린이날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2024, 5, 15), name: '부처님오신날'),
      HolidayInfo(date: DateTime(2024, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2024, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2024, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2024, 9, 16), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2024, 9, 17), name: '추석'),
      HolidayInfo(date: DateTime(2024, 9, 18), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2024, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(2024, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2024, 12, 25), name: '크리스마스'),
    ];
  }

  static List<HolidayInfo> _holidays2025() {
    return [
      HolidayInfo(date: DateTime(2025, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2025, 1, 28), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2025, 1, 29), name: '설날'),
      HolidayInfo(date: DateTime(2025, 1, 30), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2025, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2025, 3, 3), name: '대체공휴일 (삼일절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2025, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2025, 5, 5), name: '어린이날 / 부처님오신날'),
      HolidayInfo(date: DateTime(2025, 5, 6), name: '대체공휴일 (부처님오신날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2025, 6, 3), name: '조기 대통령선거'),
      HolidayInfo(date: DateTime(2025, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2025, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2025, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2025, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(2025, 10, 5), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2025, 10, 6), name: '추석'),
      HolidayInfo(date: DateTime(2025, 10, 7), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2025, 10, 8), name: '대체공휴일 (추석)', isSubstitute: true),
      HolidayInfo(date: DateTime(2025, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2025, 12, 25), name: '크리스마스'),
    ];
  }

  static List<HolidayInfo> _holidays2026() {
    return [
      HolidayInfo(date: DateTime(2026, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2026, 2, 16), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2026, 2, 17), name: '설날'),
      HolidayInfo(date: DateTime(2026, 2, 18), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2026, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2026, 3, 2), name: '대체공휴일 (삼일절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2026, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2026, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(2026, 5, 24), name: '부처님오신날'),
      HolidayInfo(date: DateTime(2026, 5, 25), name: '대체공휴일 (부처님오신날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2026, 6, 3), name: '제9회 지방선거'),
      HolidayInfo(date: DateTime(2026, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2026, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2026, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2026, 8, 17), name: '대체공휴일 (광복절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2026, 9, 24), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2026, 9, 25), name: '추석'),
      HolidayInfo(date: DateTime(2026, 9, 26), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2026, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(2026, 10, 5), name: '대체공휴일 (개천절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2026, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2026, 12, 25), name: '크리스마스'),
    ];
  }

  static List<HolidayInfo> _holidays2027() {
    return [
      HolidayInfo(date: DateTime(2027, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2027, 2, 6), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2027, 2, 7), name: '설날'),
      HolidayInfo(date: DateTime(2027, 2, 8), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2027, 2, 9), name: '대체공휴일 (설날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2027, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2027, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2027, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(2027, 5, 13), name: '부처님오신날'),
      HolidayInfo(date: DateTime(2027, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2027, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2027, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2027, 8, 16), name: '대체공휴일 (광복절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2027, 9, 14), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2027, 9, 15), name: '추석'),
      HolidayInfo(date: DateTime(2027, 9, 16), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2027, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(2027, 10, 4), name: '대체공휴일 (개천절)', isSubstitute: true),
      HolidayInfo(date: DateTime(2027, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2027, 10, 11), name: '대체공휴일 (한글날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2027, 12, 25), name: '크리스마스'),
      HolidayInfo(date: DateTime(2027, 12, 27), name: '대체공휴일 (크리스마스)', isSubstitute: true),
    ];
  }

  static List<HolidayInfo> _holidays2028() {
    return [
      HolidayInfo(date: DateTime(2028, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2028, 1, 25), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2028, 1, 26), name: '설날'),
      HolidayInfo(date: DateTime(2028, 1, 27), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2028, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2028, 4, 12), name: '제23대 국회의원선거'),
      HolidayInfo(date: DateTime(2028, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2028, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(2028, 5, 23), name: '부처님오신날'),
      HolidayInfo(date: DateTime(2028, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2028, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2028, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2028, 10, 2), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2028, 10, 3), name: '추석 / 개천절'),
      HolidayInfo(date: DateTime(2028, 10, 4), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2028, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2028, 12, 25), name: '크리스마스'),
    ];
  }

  static List<HolidayInfo> _holidays2029() {
    return [
      HolidayInfo(date: DateTime(2029, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(2029, 2, 12), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2029, 2, 13), name: '설날'),
      HolidayInfo(date: DateTime(2029, 2, 14), name: '설날 연휴'),
      HolidayInfo(date: DateTime(2029, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(2029, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(2029, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(2029, 5, 7), name: '대체공휴일 (어린이날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2029, 5, 13), name: '부처님오신날'),
      HolidayInfo(date: DateTime(2029, 5, 14), name: '대체공휴일 (부처님오신날)', isSubstitute: true),
      HolidayInfo(date: DateTime(2029, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(2029, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(2029, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(2029, 9, 21), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2029, 9, 22), name: '추석'),
      HolidayInfo(date: DateTime(2029, 9, 23), name: '추석 연휴'),
      HolidayInfo(date: DateTime(2029, 9, 24), name: '대체공휴일 (추석)', isSubstitute: true),
      HolidayInfo(date: DateTime(2029, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(2029, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(2029, 12, 25), name: '크리스마스'),
    ];
  }

  static List<HolidayInfo> _getFixedHolidays(int year) {
    return [
      HolidayInfo(date: DateTime(year, 1, 1), name: '신정'),
      HolidayInfo(date: DateTime(year, 3, 1), name: '삼일절'),
      HolidayInfo(date: DateTime(year, 5, 1), name: '근로자의 날'),
      HolidayInfo(date: DateTime(year, 5, 5), name: '어린이날'),
      HolidayInfo(date: DateTime(year, 6, 6), name: '현충일'),
      HolidayInfo(date: DateTime(year, 7, 17), name: '제헌절'),
      HolidayInfo(date: DateTime(year, 8, 15), name: '광복절'),
      HolidayInfo(date: DateTime(year, 10, 3), name: '개천절'),
      HolidayInfo(date: DateTime(year, 10, 9), name: '한글날'),
      HolidayInfo(date: DateTime(year, 12, 25), name: '크리스마스'),
    ];
  }

  static HolidayAnalysisResult analyze(int year) {
    final holidays = getHolidays(year);
    final Map<String, HolidayInfo> uniqueMap = {};
    for (final h in holidays) {
      final key = '${h.date.year}-${h.date.month}-${h.date.day}';
      if (!uniqueMap.containsKey(key)) {
        uniqueMap[key] = h;
      }
    }
    final uniqueHolidays = uniqueMap.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final weekendOverlaps =
        uniqueHolidays.where((h) => !h.isSubstitute && h.isWeekend).toList();

    final consecutiveHolidays = _findConsecutiveHolidays(uniqueHolidays, year);
    final bridgeDays = _findBridgeDays(uniqueHolidays, year);

    return HolidayAnalysisResult(
      year: year,
      allHolidays: uniqueHolidays,
      weekendOverlaps: weekendOverlaps,
      consecutiveHolidays: consecutiveHolidays,
      bridgeDays: bridgeDays,
    );
  }

  static List<ConsecutiveHoliday> _findConsecutiveHolidays(
      List<HolidayInfo> holidays, int year) {
    final List<ConsecutiveHoliday> results = [];
    final Set<String> holidayDates = {};

    for (final h in holidays) {
      holidayDates.add('${h.date.year}-${h.date.month}-${h.date.day}');
    }

    Set<String> allOffDays = {...holidayDates};
    DateTime d = DateTime(year, 1, 1);
    while (d.year == year) {
      if (d.weekday == 6 || d.weekday == 7) {
        allOffDays.add('${d.year}-${d.month}-${d.day}');
      }
      d = d.add(const Duration(days: 1));
    }

    List<DateTime> sortedDays = allOffDays.map((s) {
      final parts = s.split('-');
      return DateTime(
          int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    }).toList()
      ..sort();

    List<DateTime> currentGroup = [];
    for (final day in sortedDays) {
      if (currentGroup.isEmpty ||
          day.difference(currentGroup.last).inDays == 1) {
        currentGroup.add(day);
      } else {
        if (currentGroup.length >= 3) {
          _addConsecutiveGroup(results, currentGroup, holidays);
        }
        currentGroup = [day];
      }
    }
    if (currentGroup.length >= 3) {
      _addConsecutiveGroup(results, currentGroup, holidays);
    }

    return results;
  }

  static void _addConsecutiveGroup(List<ConsecutiveHoliday> results,
      List<DateTime> group, List<HolidayInfo> holidays) {
    final groupHolidays = holidays
        .where((h) => group.any((g) =>
            g.year == h.date.year &&
            g.month == h.date.month &&
            g.day == h.date.day))
        .toList();
    if (groupHolidays.isNotEmpty) {
      results.add(ConsecutiveHoliday(
        startDate: group.first,
        endDate: group.last,
        holidays: groupHolidays,
        description:
            '${_formatDate(group.first)} ~ ${_formatDate(group.last)} (${group.length}일간)',
      ));
    }
  }

  static List<BridgeDay> _findBridgeDays(
      List<HolidayInfo> holidays, int year) {
    final List<BridgeDay> results = [];
    final Set<String> holidayDates = {};
    for (final h in holidays) {
      holidayDates.add('${h.date.year}-${h.date.month}-${h.date.day}');
    }

    Set<String> allOffDays = {...holidayDates};
    DateTime d = DateTime(year, 1, 1);
    while (d.year == year) {
      if (d.weekday == 6 || d.weekday == 7) {
        allOffDays.add('${d.year}-${d.month}-${d.day}');
      }
      d = d.add(const Duration(days: 1));
    }

    for (final holiday in holidays) {
      for (int gap = 1; gap <= 2; gap++) {
        final nextDay = holiday.date.add(Duration(days: gap + 1));
        final nextKey = '${nextDay.year}-${nextDay.month}-${nextDay.day}';

        if (allOffDays.contains(nextKey)) {
          bool allWorkdays = true;
          List<DateTime> workdays = [];
          for (int i = 1; i <= gap; i++) {
            final between = holiday.date.add(Duration(days: i));
            final betweenKey =
                '${between.year}-${between.month}-${between.day}';
            if (allOffDays.contains(betweenKey)) {
              allWorkdays = false;
              break;
            }
            workdays.add(between);
          }

          if (allWorkdays && workdays.isNotEmpty) {
            DateTime start = holiday.date;
            while (true) {
              final prev = start.subtract(const Duration(days: 1));
              final prevKey = '${prev.year}-${prev.month}-${prev.day}';
              if (allOffDays.contains(prevKey)) {
                start = prev;
              } else {
                break;
              }
            }
            DateTime end = nextDay;
            while (true) {
              final next = end.add(const Duration(days: 1));
              final nextK = '${next.year}-${next.month}-${next.day}';
              if (allOffDays.contains(nextK)) {
                end = next;
              } else {
                break;
              }
            }

            final totalDays = end.difference(start).inDays + 1;
            final workdayStr =
                workdays.map((w) => _formatDate(w)).join(', ');

            bool isDuplicate = results.any((r) =>
                r.bridgeDate.year == workdays.first.year &&
                r.bridgeDate.month == workdays.first.month &&
                r.bridgeDate.day == workdays.first.day);

            if (!isDuplicate) {
              results.add(BridgeDay(
                bridgeDate: workdays.first,
                description:
                    '$workdayStr 연차 사용 시 ${_formatDate(start)}~${_formatDate(end)} ($totalDays일 연휴)',
                totalDaysOff: totalDays,
                annualLeaveNeeded: workdays.length,
              ));
            }
          }
        }
      }
    }

    results.sort((a, b) {
      final ratioA = a.totalDaysOff / a.annualLeaveNeeded;
      final ratioB = b.totalDaysOff / b.annualLeaveNeeded;
      return ratioB.compareTo(ratioA);
    });

    return results;
  }

  static String _formatDate(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}/${date.day}(${weekdays[date.weekday - 1]})';
  }
}
