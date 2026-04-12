import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/tutorial_overlay.dart';

class AppSettings {
  static const _keyGender = 'setting_gender';
  static const _keySalary = 'setting_salary';
  static const _keySalaryType = 'setting_salary_type';
  static const _keyOutfitStyle = 'setting_outfit_style';
  static const _keyLastYearBonus = 'setting_last_year_bonus';

  /// 성별: 'male' 또는 'female'
  static Future<String> getGender() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGender) ?? 'male';
  }

  static Future<void> setGender(String gender) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGender, gender);
  }

  /// 연봉/월급 금액
  static Future<int> getSalary() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keySalary) ?? 0;
  }

  static Future<void> setSalary(int salary) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySalary, salary);
  }

  /// 급여 유형: 'annual' 또는 'monthly'
  static Future<String> getSalaryType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySalaryType) ?? 'annual';
  }

  static Future<void> setSalaryType(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySalaryType, type);
  }

  /// 착장 스타일: 'formal', 'casual', 'smart', 'outdoor'
  static Future<String> getOutfitStyle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyOutfitStyle) ?? 'formal';
  }

  static Future<void> setOutfitStyle(String style) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOutfitStyle, style);
  }

  /// 작년 연간 상여금 총액
  static Future<int> getLastYearBonus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLastYearBonus) ?? 0;
  }

  static Future<void> setLastYearBonus(int bonus) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastYearBonus, bonus);
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _gender = 'male';
  String _salaryType = 'annual';
  String _outfitStyle = 'formal';
  final _salaryController = TextEditingController();
  final _lastYearBonusController = TextEditingController();
  bool _isLoading = true;

  final Map<String, String> _styleLabels = {
    'formal': '포멀/비즈니스',
    'casual': '캐주얼',
    'smart': '스마트 캐주얼',
    'outdoor': '아웃도어/활동적',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _gender = await AppSettings.getGender();
    _salaryType = await AppSettings.getSalaryType();
    _outfitStyle = await AppSettings.getOutfitStyle();
    final salary = await AppSettings.getSalary();
    final lastYearBonus = await AppSettings.getLastYearBonus();
    if (salary > 0) {
      _salaryController.text = _formatNumber(salary);
    }
    if (lastYearBonus > 0) {
      _lastYearBonusController.text = _formatNumber(lastYearBonus);
    }
    setState(() => _isLoading = false);
  }

  String _formatNumber(int n) {
    final str = n.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write(',');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  Future<void> _saveSettings() async {
    final salary = int.tryParse(_salaryController.text.replaceAll(',', '')) ?? 0;
    final lastYearBonus = int.tryParse(_lastYearBonusController.text.replaceAll(',', '')) ?? 0;
    await Future.wait([
      AppSettings.setGender(_gender),
      AppSettings.setSalary(salary),
      AppSettings.setSalaryType(_salaryType),
      AppSettings.setOutfitStyle(_outfitStyle),
      AppSettings.setLastYearBonus(lastYearBonus),
    ]);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('설정이 저장되었습니다'), duration: Duration(seconds: 1)),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _lastYearBonusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('기본 설정'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('기본 설정'),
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
              // 성별
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('성별', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'male', label: Text('남성'), icon: Icon(Icons.male)),
                          ButtonSegment(value: 'female', label: Text('여성'), icon: Icon(Icons.female)),
                        ],
                        selected: {_gender},
                        onSelectionChanged: (v) => setState(() => _gender = v.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 급여
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('급여 정보', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'annual', label: Text('연봉')),
                          ButtonSegment(value: 'monthly', label: Text('월급')),
                        ],
                        selected: {_salaryType},
                        onSelectionChanged: (v) => setState(() => _salaryType = v.first),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _salaryController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _ThousandsSeparatorFormatter(),
                        ],
                        decoration: InputDecoration(
                          labelText: _salaryType == 'annual' ? '연봉 (원)' : '월급 (원)',
                          hintText: _salaryType == 'annual' ? '예: 50,000,000' : '예: 3,500,000',
                          suffixText: '원',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastYearBonusController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _ThousandsSeparatorFormatter(),
                        ],
                        decoration: const InputDecoration(
                          labelText: '작년 연간 상여금 총액 (원)',
                          hintText: '예: 5,000,000',
                          suffixText: '원',
                          helperText: '올해 4대보험 보수월액 산정에 반영됩니다',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 착장 스타일
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('착장 스타일', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('오늘의 착장 추천에서 기본으로 사용됩니다',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _styleLabels.entries.map((e) {
                          return ChoiceChip(
                            label: Text(e.value),
                            selected: _outfitStyle == e.key,
                            onSelected: (selected) {
                              if (selected) setState(() => _outfitStyle = e.key);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 저장 버튼
              FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('저장', style: TextStyle(fontSize: 16)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),

              // 사용법 다시 보기
              OutlinedButton.icon(
                onPressed: () {
                  resetTutorial();
                  showTutorialOverlay(context);
                },
                icon: const Icon(Icons.help_outline),
                label: const Text('사용법 다시 보기',
                    style: TextStyle(fontSize: 15)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final digits = newValue.text.replaceAll(',', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
