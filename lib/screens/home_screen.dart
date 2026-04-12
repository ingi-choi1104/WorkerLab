import 'package:flutter/material.dart';
import 'salary_calculator_screen.dart';
import 'annual_leave_screen.dart';
import 'holiday_analyzer_screen.dart';
import 'severance_calculator_screen.dart';
import 'parental_leave_screen.dart';
import 'outfit_recommendation_screen.dart';
import 'payslip_analyzer_screen.dart';
import 'settings_screen.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/tutorial_overlay.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final should = await checkShouldShowTutorial();
      if (should && mounted) showTutorialOverlay(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline, color: Colors.white),
                tooltip: '사용법',
                onPressed: () => showTutorialOverlay(context),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                tooltip: '설정',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text(
                '직장인 생활백서',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Icon(
                      Icons.work,
                      size: 60,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildListDelegate([
                _FeatureCard(
                  icon: Icons.account_balance_wallet,
                  title: '실수령액\n계산기',
                  subtitle: '4대보험·세금 공제',
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SalaryCalculatorScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.receipt_long,
                  title: '급여명세서\n분석기',
                  subtitle: '사진·텍스트 항목 설명',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const PayslipAnalyzerScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.event_available,
                  title: '연차\n계산기',
                  subtitle: '근속연수별 연차',
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AnnualLeaveScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.celebration,
                  title: '공휴일\n분석기',
                  subtitle: '여행 추천·징검다리',
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HolidayAnalyzerScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.savings,
                  title: '퇴직금\n계산기',
                  subtitle: '예상 퇴직금 산출',
                  color: Colors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const SeveranceCalculatorScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.child_care,
                  title: '육아휴직\n급여 계산기',
                  subtitle: '월별 급여 시뮬레이션',
                  color: Colors.pink,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const ParentalLeaveScreen()),
                  ),
                ),
                _FeatureCard(
                  icon: Icons.checkroom,
                  title: '오늘\n뭐 입지?',
                  subtitle: '날씨·미세먼지 기반',
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const OutfitRecommendationScreen()),
                  ),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    '직장인 생활백서 v1.0',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '2026년 기준 법률·제도 반영',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
