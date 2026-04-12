import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kTutorialShownKey = 'tutorial_shown_v1';
const _kPrimary = Color(0xFF2563EB);
const _kDark = Color(0xFF1E3A8A);
const _kMid = Color(0xFF1D4ED8);

// ═══════════════════════════════════════════════════════════════════════════════
// Step model
// ═══════════════════════════════════════════════════════════════════════════════

class _Step {
  final String emoji;
  final String title;
  final String body;

  const _Step({
    required this.emoji,
    required this.title,
    required this.body,
  });
}

const _steps = [
  _Step(
    emoji: '💼',
    title: '직장인 생활백서',
    body: '직장인에게 꼭 필요한\n계산기와 도우미를 한 곳에 모았어요!\n\n7가지 기능을 하나씩 소개할게요 😊',
  ),
  _Step(
    emoji: '💰',
    title: '실수령액 계산기',
    body: '연봉 또는 월급을 입력하면\n국민연금·건강보험·고용보험·소득세를\n자동으로 계산해줘요!\n\n내 월급에서 실제로 얼마를 받는지\n바로 확인해보세요 📊',
  ),
  _Step(
    emoji: '🧾',
    title: '급여명세서 분석기',
    body: '급여명세서를 사진으로 찍거나\n텍스트로 붙여넣으면\n각 항목이 무엇인지 쉽게 설명해줘요!\n\n어려운 공제 항목도\n한눈에 이해할 수 있어요 🔍',
  ),
  _Step(
    emoji: '📅',
    title: '연차 계산기',
    body: '입사일을 입력하면\n근속연수에 따른 연차 일수를\n자동으로 계산해줘요!\n\n사용한 연차를 빼면\n남은 연차도 바로 확인돼요 ✅',
  ),
  _Step(
    emoji: '🎉',
    title: '공휴일 분석기',
    body: '올해 공휴일과 징검다리 연휴를\n한눈에 보여줘요!\n\n연차 1~2개로 최대한\n길게 쉴 수 있는 꿀 연휴를\n추천해 드려요 🏖️',
  ),
  _Step(
    emoji: '💵',
    title: '퇴직금 계산기',
    body: '입사일·퇴사일·평균임금을 입력하면\n예상 퇴직금을 계산해줘요!\n\n퇴직 전 미리 확인해서\n재정 계획을 세워보세요 📈',
  ),
  _Step(
    emoji: '👶',
    title: '육아휴직 급여 계산기',
    body: '육아휴직 기간과 통상임금을 입력하면\n월별 육아휴직 급여를\n계산해줘요!\n\n3+3 부모 육아휴직 제도와\n사후 지급금도 반영돼요 👨‍👩‍👧',
  ),
  _Step(
    emoji: '👔',
    title: '오늘 뭐 입지?',
    body: '현재 위치의 날씨와 미세먼지를\n실시간으로 분석해서\n오늘 하루에 딱 맞는\n옷차림을 추천해줘요!\n\n포멀·캐주얼 등 스타일도\n설정에서 맞출 수 있어요 🌤️',
  ),
  _Step(
    emoji: '🚀',
    title: '준비 완료!',
    body: '이제 직장인 생활백서를\n마음껏 활용해보세요!\n\n설정 → "사용법 다시 보기"로\n언제든 이 안내를 볼 수 있어요 😊',
  ),
];

// ═══════════════════════════════════════════════════════════════════════════════
// SharedPreferences helpers
// ═══════════════════════════════════════════════════════════════════════════════

Future<bool> checkShouldShowTutorial() async {
  final prefs = await SharedPreferences.getInstance();
  return !(prefs.getBool(_kTutorialShownKey) ?? false);
}

Future<void> markTutorialShown() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kTutorialShownKey, true);
}

Future<void> resetTutorial() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kTutorialShownKey);
}

// ═══════════════════════════════════════════════════════════════════════════════
// Entry point
// ═══════════════════════════════════════════════════════════════════════════════

void showTutorialOverlay(BuildContext context) {
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: _TutorialOverlayWidget(
        onDismiss: () => entry.remove(),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
}

// ═══════════════════════════════════════════════════════════════════════════════
// Main overlay widget
// ═══════════════════════════════════════════════════════════════════════════════

class _TutorialOverlayWidget extends StatefulWidget {
  final VoidCallback onDismiss;

  const _TutorialOverlayWidget({required this.onDismiss});

  @override
  State<_TutorialOverlayWidget> createState() => _TutorialOverlayWidgetState();
}

class _TutorialOverlayWidgetState extends State<_TutorialOverlayWidget> {
  bool _visible = false;
  bool _dismissing = false;
  int _step = 0;
  bool _dontShowAgain = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  Future<void> _dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    if (_dontShowAgain) await markTutorialShown();
    if (!mounted) return;
    setState(() => _visible = false);
    await Future.delayed(const Duration(milliseconds: 320));
    widget.onDismiss();
  }

  void _next() {
    if (_step < _steps.length - 1) {
      setState(() => _step++);
    } else {
      _dismiss();
    }
  }

  void _prev() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_step];

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // ① 어두운 배경
            Positioned.fill(
              child: CustomPaint(
                painter: _DarkBackgroundPainter(),
              ),
            ),

            // ② 설명 카드
            Positioned.fill(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 128),
                  child: _ContentCard(
                    key: ValueKey(_step),
                    step: step,
                    stepIndex: _step,
                  ),
                ),
              ),
            ),

            // ③ 건너뛰기 버튼
            Positioned(
              top: 0,
              right: 8,
              child: SafeArea(
                child: TextButton(
                  onPressed: _dismiss,
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  child: const Text('건너뛰기'),
                ),
              ),
            ),

            // ④ 페이지 인디케이터 + 네비게이션
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PageDots(count: _steps.length, current: _step),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _dontShowAgain = !_dontShowAgain),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _dontShowAgain
                                    ? _kPrimary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _dontShowAgain
                                      ? _kPrimary
                                      : Colors.white54,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _dontShowAgain
                                  ? const Icon(Icons.check,
                                      size: 14, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '다시 보지 않기',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (_step > 0) ...[
                            OutlinedButton.icon(
                              onPressed: _prev,
                              icon: const Icon(Icons.arrow_back_rounded,
                                  size: 18),
                              label: const Text('이전'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                minimumSize: const Size(80, 44),
                                side: const BorderSide(
                                    color: Colors.white54, width: 1.5),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                              ),
                            ),
                            const Spacer(),
                          ] else
                            const Spacer(),
                          FilledButton.icon(
                            onPressed: _next,
                            icon: _step < _steps.length - 1
                                ? const Icon(Icons.arrow_forward_rounded,
                                    size: 18)
                                : const Icon(Icons.check_rounded, size: 18),
                            label: Text(
                              _step < _steps.length - 1 ? '다음' : '시작하기',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _kPrimary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(100, 48),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30)),
                              elevation: 4,
                              shadowColor: _kPrimary.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Dark background painter
// ═══════════════════════════════════════════════════════════════════════════════

class _DarkBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.black.withValues(alpha: 0.82),
    );
  }

  @override
  bool shouldRepaint(_DarkBackgroundPainter old) => false;
}

// ═══════════════════════════════════════════════════════════════════════════════
// Page dots
// ═══════════════════════════════════════════════════════════════════════════════

class _PageDots extends StatelessWidget {
  final int count;
  final int current;

  const _PageDots({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? _kPrimary : Colors.white38,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 전체 화면 중앙 카드
// ═══════════════════════════════════════════════════════════════════════════════

class _ContentCard extends StatelessWidget {
  final _Step step;
  final int stepIndex;

  const _ContentCard({super.key, required this.step, required this.stepIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_kMid, _kDark],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.12), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25), width: 2),
              ),
              child: Center(
                child: Text(step.emoji,
                    style: const TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 14),
            _buildIllustration(stepIndex),
            const SizedBox(height: 14),
            Text(
              step.body,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration(int index) {
    switch (index) {
      case 1:
        return const _SalaryIllustration();
      case 2:
        return const _PayslipIllustration();
      case 3:
        return const _AnnualLeaveIllustration();
      case 4:
        return const _HolidayIllustration();
      case 5:
        return const _SeveranceIllustration();
      case 6:
        return const _ParentalLeaveIllustration();
      case 7:
        return const _OutfitIllustration();
      default:
        return const SizedBox.shrink();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 일러스트 공통 헬퍼
// ═══════════════════════════════════════════════════════════════════════════════

Widget _illBox({required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: children,
    ),
  );
}

Widget _illRow(IconData icon, String label, String value,
    {Color valueColor = Colors.white}) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 3),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Icon(icon, color: Colors.white54, size: 13),
        const SizedBox(width: 6),
        Text(label,
            style:
                const TextStyle(color: Colors.white54, fontSize: 10)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 1. 실수령액 계산기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _SalaryIllustration extends StatelessWidget {
  const _SalaryIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      _illRow(Icons.account_balance_wallet, '연봉', '50,000,000원'),
      _illRow(Icons.remove_circle_outline, '국민연금', '-225,000원',
          valueColor: Colors.redAccent.shade100),
      _illRow(Icons.remove_circle_outline, '건강보험', '-173,500원',
          valueColor: Colors.redAccent.shade100),
      _illRow(Icons.remove_circle_outline, '소득세', '-128,830원',
          valueColor: Colors.redAccent.shade100),
      Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: _kPrimary.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.savings, color: Colors.white70, size: 13),
            const SizedBox(width: 6),
            const Text('실수령액',
                style: TextStyle(color: Colors.white70, fontSize: 10)),
            const Spacer(),
            const Text(
              '3,347,040원',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 2. 급여명세서 분석기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _PayslipIllustration extends StatelessWidget {
  const _PayslipIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _chip(Icons.camera_alt_outlined, '사진 촬영'),
          const SizedBox(width: 8),
          _chip(Icons.text_fields, '텍스트 입력'),
        ],
      ),
      const SizedBox(height: 8),
      _analysisRow('기본급', '국가가 정한 기본 급여'),
      _analysisRow('식대', '비과세 식사 지원비'),
      _analysisRow('고용보험료', '실업급여 재원으로 공제'),
    ]);
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _kPrimary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _analysisRow(String term, String desc) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _kPrimary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(term,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(desc,
                style: const TextStyle(
                    color: Colors.white60, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 3. 연차 계산기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _AnnualLeaveIllustration extends StatelessWidget {
  const _AnnualLeaveIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      _illRow(Icons.calendar_today, '입사일', '2021.03.02'),
      _illRow(Icons.timer_outlined, '근속연수', '4년 1개월'),
      _illRow(Icons.event_available, '발생 연차', '17일'),
      _illRow(Icons.event_busy, '사용 연차', '-5일',
          valueColor: Colors.redAccent.shade100),
      Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.beach_access, color: Colors.white70, size: 13),
            const SizedBox(width: 6),
            const Text('잔여 연차',
                style: TextStyle(color: Colors.white70, fontSize: 10)),
            const Spacer(),
            const Text(
              '12일',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 4. 공휴일 분석기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _HolidayIllustration extends StatelessWidget {
  const _HolidayIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      _holidayTag('🌸 어린이날 연휴', '연차 1일 → 5일 휴식',
          Colors.orange),
      const SizedBox(height: 5),
      _holidayTag('🌞 광복절 연휴', '연차 2일 → 6일 휴식',
          Colors.teal),
      const SizedBox(height: 5),
      _holidayTag('🍂 추석 연휴', '연차 0일 → 6일 휴식',
          Colors.amber),
    ]);
  }

  Widget _holidayTag(String title, String desc, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                Text(desc,
                    style: TextStyle(
                        color: color.withValues(alpha: 0.9),
                        fontSize: 10)),
              ],
            ),
          ),
          Icon(Icons.recommend, color: color, size: 16),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 5. 퇴직금 계산기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _SeveranceIllustration extends StatelessWidget {
  const _SeveranceIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      _illRow(Icons.login, '입사일', '2020.01.06'),
      _illRow(Icons.logout, '퇴사일', '2025.01.05'),
      _illRow(Icons.payments, '평균임금', '3,500,000원'),
      _illRow(Icons.timer, '재직일수', '1,826일'),
      Container(
        margin: const EdgeInsets.only(top: 4),
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.purple.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.savings, color: Colors.white70, size: 13),
            const SizedBox(width: 6),
            const Text('예상 퇴직금',
                style: TextStyle(
                    color: Colors.white70, fontSize: 10)),
            const Spacer(),
            const Text(
              '17,500,000원',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 6. 육아휴직 급여 계산기 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _ParentalLeaveIllustration extends StatelessWidget {
  const _ParentalLeaveIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      _illRow(Icons.payments, '통상임금', '3,000,000원'),
      _illRow(Icons.calendar_month, '육아휴직 기간', '12개월'),
      const SizedBox(height: 4),
      _monthRow('1~3개월', '3+3 제도', '900,000원', Colors.pink),
      _monthRow('4~6개월', '80% 지급', '1,500,000원', Colors.pinkAccent),
      _monthRow('7~12개월', '50% 지급', '1,500,000원',
          Colors.pink.shade300),
    ]);
  }

  Widget _monthRow(
      String period, String label, String amount, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(period,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 10)),
          const SizedBox(width: 4),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(label,
                style: const TextStyle(
                    color: Colors.white, fontSize: 9)),
          ),
          const Spacer(),
          Text(amount,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 7. 오늘 뭐 입지? 일러스트
// ═══════════════════════════════════════════════════════════════════════════════

class _OutfitIllustration extends StatelessWidget {
  const _OutfitIllustration();

  @override
  Widget build(BuildContext context) {
    return _illBox(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _weatherChip(Icons.thermostat, '18°C', Colors.orange),
          _weatherChip(Icons.water_drop, '습도 65%', Colors.blue),
          _weatherChip(Icons.air, '미세 좋음', Colors.green),
        ],
      ),
      const SizedBox(height: 8),
      Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.teal.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: Colors.teal.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            const Text('오늘의 추천 착장',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('👔 ', style: TextStyle(fontSize: 16)),
                Text('👖 ', style: TextStyle(fontSize: 16)),
                Text('🧥 ', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 4),
            const Text('얇은 재킷 + 슬랙스',
                style: TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
      ),
    ]);
  }

  Widget _weatherChip(IconData icon, String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 9)),
        ],
      ),
    );
  }
}
