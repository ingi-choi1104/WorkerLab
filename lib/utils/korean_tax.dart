import 'dart:math';

class KoreanTaxCalculator {
  // 2026년 기준 4대보험 요율 (근로자 부담분)
  static const double nationalPensionRate = 0.0475; // 국민연금 4.75% (기존 4.5%)
  static const double healthInsuranceRate = 0.03595; // 건강보험 3.595% (기존 3.545%)
  static const double longTermCareRate = 0.1314; // 장기요양보험 (건강보험의 13.14%, 기존 12.95%)
  static const double employmentInsuranceRate = 0.009; // 고용보험 0.9%

  // 국민연금 상한/하한 (월 기준, 2026년)
  static const int nationalPensionUpperLimit = 6370000; // 상한액 (기존 617만원)
  static const int nationalPensionLowerLimit = 400000; // 하한액 (기존 39만원)

  /// [monthlySalary] 월 기본급 (세전)
  /// [dependents] 부양가족 수 (본인 포함)
  /// [lastYearBonus] 작년 연간 상여금 총액 → 4대보험 보수월액에 반영
  /// [thisMonthBonus] 이번 달 상여금 → 이번 달 소득세 계산에 반영
  static Map<String, dynamic> calculate({
    required int monthlySalary,
    int dependents = 1,
    int lastYearBonus = 0,
    int thisMonthBonus = 0,
  }) {
    // 4대보험 보수월액 = 월급 + (작년 상여금 / 12)
    // 작년 상여금이 있으면 올해 보수월액에 월할 산입
    final int insuranceBase = monthlySalary + (lastYearBonus ~/ 12);

    // 국민연금
    final int pensionBase = max(
      nationalPensionLowerLimit,
      min(insuranceBase, nationalPensionUpperLimit),
    );
    final int nationalPension = (pensionBase * nationalPensionRate).round();

    // 건강보험
    final int healthInsurance =
        (insuranceBase * healthInsuranceRate).round();

    // 장기요양보험
    final int longTermCare = (healthInsurance * longTermCareRate).round();

    // 고용보험
    final int employmentInsurance =
        (insuranceBase * employmentInsuranceRate).round();

    // 소득세 계산용 연간 총급여 = (월급 + 이번달 상여금) × 12
    // 이번달 상여금이 있으면 해당 월 과세 기준이 올라감
    final int taxableMonthly = monthlySalary + thisMonthBonus;
    final int annualSalaryForTax = taxableMonthly * 12;

    // 소득세 (간이세액 근사 계산)
    final int incomeTax = _calculateMonthlyIncomeTax(
      annualSalaryForTax,
      dependents,
      insuranceBase,
    );

    // 지방소득세 (소득세의 10%)
    final int localIncomeTax = (incomeTax * 0.1).round();

    // 총 공제액
    final int totalDeduction = nationalPension +
        healthInsurance +
        longTermCare +
        employmentInsurance +
        incomeTax +
        localIncomeTax;

    // 이번 달 총 수입
    final int thisMonthTotal = monthlySalary + thisMonthBonus;

    // 실수령액
    final int takeHomePay = thisMonthTotal - totalDeduction;

    // 연 실수령액 (상여금 없는 일반 월 기준)
    final int normalMonthlyDeduction = _calculateNormalMonthDeduction(
      monthlySalary, dependents, insuranceBase,
    );
    final int normalMonthlyTakeHome = monthlySalary - normalMonthlyDeduction;

    return {
      'monthlySalary': monthlySalary,
      'thisMonthBonus': thisMonthBonus,
      'thisMonthTotal': thisMonthTotal,
      'insuranceBase': insuranceBase,
      'nationalPension': nationalPension,
      'healthInsurance': healthInsurance,
      'longTermCare': longTermCare,
      'employmentInsurance': employmentInsurance,
      'incomeTax': incomeTax,
      'localIncomeTax': localIncomeTax,
      'totalDeduction': totalDeduction,
      'takeHomePay': takeHomePay,
      'annualSalary': monthlySalary * 12,
      'annualTakeHome': normalMonthlyTakeHome * 12,
    };
  }

  /// 상여금 없는 일반 월의 총 공제액 계산
  static int _calculateNormalMonthDeduction(
    int monthlySalary, int dependents, int insuranceBase,
  ) {
    final int pensionBase = max(
      nationalPensionLowerLimit,
      min(insuranceBase, nationalPensionUpperLimit),
    );
    final int np = (pensionBase * nationalPensionRate).round();
    final int hi = (insuranceBase * healthInsuranceRate).round();
    final int ltc = (hi * longTermCareRate).round();
    final int ei = (insuranceBase * employmentInsuranceRate).round();

    final int annualForTax = monthlySalary * 12;
    final int it = _calculateMonthlyIncomeTax(annualForTax, dependents, insuranceBase);
    final int lit = (it * 0.1).round();

    return np + hi + ltc + ei + it + lit;
  }

  static int _calculateMonthlyIncomeTax(
    int annualSalary, int dependents, int insuranceBase,
  ) {
    // 근로소득공제
    double earnedIncomeDeduction;
    if (annualSalary <= 5000000) {
      earnedIncomeDeduction = annualSalary * 0.7;
    } else if (annualSalary <= 15000000) {
      earnedIncomeDeduction = 3500000 + (annualSalary - 5000000) * 0.4;
    } else if (annualSalary <= 45000000) {
      earnedIncomeDeduction = 7500000 + (annualSalary - 15000000) * 0.15;
    } else if (annualSalary <= 100000000) {
      earnedIncomeDeduction = 12000000 + (annualSalary - 45000000) * 0.05;
    } else {
      earnedIncomeDeduction = 14750000 + (annualSalary - 100000000) * 0.02;
    }

    double taxableIncome = annualSalary - earnedIncomeDeduction;

    // 인적공제 (본인 + 부양가족)
    double personalDeduction = dependents * 1500000;
    taxableIncome -= personalDeduction;

    // 국민연금 공제
    final int pensionBase = max(
      nationalPensionLowerLimit,
      min(insuranceBase, nationalPensionUpperLimit),
    );
    taxableIncome -= pensionBase * nationalPensionRate * 12;

    // 건강보험 공제
    taxableIncome -= insuranceBase * healthInsuranceRate * 12;
    taxableIncome -= insuranceBase * healthInsuranceRate * longTermCareRate * 12;

    // 고용보험 공제
    taxableIncome -= insuranceBase * employmentInsuranceRate * 12;

    // 표준세액공제
    taxableIncome -= 130000;

    if (taxableIncome <= 0) return 0;

    // 소득세 산출 (2025년 세율)
    double annualTax;
    if (taxableIncome <= 14000000) {
      annualTax = taxableIncome * 0.06;
    } else if (taxableIncome <= 50000000) {
      annualTax = 840000 + (taxableIncome - 14000000) * 0.15;
    } else if (taxableIncome <= 88000000) {
      annualTax = 6240000 + (taxableIncome - 50000000) * 0.24;
    } else if (taxableIncome <= 150000000) {
      annualTax = 15360000 + (taxableIncome - 88000000) * 0.35;
    } else if (taxableIncome <= 300000000) {
      annualTax = 37060000 + (taxableIncome - 150000000) * 0.38;
    } else if (taxableIncome <= 500000000) {
      annualTax = 94060000 + (taxableIncome - 300000000) * 0.40;
    } else if (taxableIncome <= 1000000000) {
      annualTax = 174060000 + (taxableIncome - 500000000) * 0.42;
    } else {
      annualTax = 384060000 + (taxableIncome - 1000000000) * 0.45;
    }

    // 근로소득세액공제
    double taxCredit;
    if (annualTax <= 1300000) {
      taxCredit = annualTax * 0.55;
    } else {
      taxCredit = 715000 + (annualTax - 1300000) * 0.30;
    }
    // 세액공제 한도
    if (annualSalary <= 33000000) {
      taxCredit = min(taxCredit, 740000);
    } else if (annualSalary <= 70000000) {
      taxCredit = min(taxCredit, 660000);
    } else {
      taxCredit = min(taxCredit, 500000);
    }

    annualTax -= taxCredit;
    if (annualTax < 0) annualTax = 0;

    return (annualTax / 12).round();
  }
}
