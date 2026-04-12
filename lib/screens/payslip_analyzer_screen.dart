import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as syncfusion_pdf;
import '../widgets/banner_ad_widget.dart';

/// OCR 텍스트 요소 (좌표 포함)
class _OcrElement {
  final String text;
  final double x;
  final double y;
  final double height;
  const _OcrElement({required this.text, required this.x, required this.y, required this.height});
}

/// 급여 항목 정보
class _PayslipItem {
  final String name;
  final int amount;
  final bool isDeduction;
  final String explanation;
  final String? calculation; // 역산 결과 (공제 항목용)

  const _PayslipItem({
    required this.name,
    required this.amount,
    required this.isDeduction,
    required this.explanation,
    this.calculation,
  });
}

// 2026년 4대보험 요율
const _rates = {
  'nationalPension': 0.0475,
  'healthInsurance': 0.03595,
  'longTermCare': 0.1314,
  'employmentInsurance': 0.009,
};

/// 공제 금액으로 보수월액 역산
String? _reverseCalculate(String name, int amount) {
  final fmt = NumberFormat('#,###');

  if (name.contains('국민연금')) {
    final base = (amount / _rates['nationalPension']!).round();
    return '추정 보수월액: ${fmt.format(base)}원\n'
        '(${fmt.format(amount)}원 ÷ 4.75% = ${fmt.format(base)}원)';
  }
  if (name.contains('건강보험') && !name.contains('장기요양') && !name.contains('정산')) {
    final base = (amount / _rates['healthInsurance']!).round();
    final ltc = (amount * _rates['longTermCare']!).round();
    return '추정 보수월액: ${fmt.format(base)}원\n'
        '(${fmt.format(amount)}원 ÷ 3.595% = ${fmt.format(base)}원)\n'
        '이 금액 기준 장기요양보험료: ${fmt.format(ltc)}원';
  }
  if (name.contains('장기요양')) {
    final healthIns = (amount / _rates['longTermCare']!).round();
    final base = (healthIns / _rates['healthInsurance']!).round();
    return '추정 건강보험료: ${fmt.format(healthIns)}원\n'
        '(${fmt.format(amount)}원 ÷ 13.14% = ${fmt.format(healthIns)}원)\n'
        '추정 보수월액: ${fmt.format(base)}원';
  }
  if (name.contains('고용보험')) {
    final base = (amount / _rates['employmentInsurance']!).round();
    return '추정 보수월액: ${fmt.format(base)}원\n'
        '(${fmt.format(amount)}원 ÷ 0.9% = ${fmt.format(base)}원)';
  }
  if (name.contains('지방소득세') || name.contains('주민세')) {
    final incomeTax = amount * 10;
    return '추정 소득세: ${fmt.format(incomeTax)}원\n'
        '(지방소득세 = 소득세의 10%)';
  }
  return null;
}

/// 급여 항목 사전: 이름 → 설명
const _explanations = {
  // ══════════════════════════════════════
  // 공제 항목
  // ══════════════════════════════════════
  '국민연금':
      '노후에 매월 연금을 받기 위해 납부하는 사회보험료입니다.\n\n'
      '• 산정 기준: 보수월액의 4.75% (2026년)\n'
      '• 보수월액 = 월급 + (전년 상여금 총액 ÷ 12)\n'
      '• 회사도 같은 금액을 부담합니다 (총 9.5%)\n'
      '• 상한액 637만원, 하한액 40만원이 적용됩니다\n'
      '• 만 60세까지 납부하며, 이후 연금으로 돌려받습니다',
  '건강보험':
      '병원 진료비의 본인부담금을 낮춰주는 사회보험료입니다.\n\n'
      '• 산정 기준: 보수월액의 3.595% (2026년)\n'
      '• 회사도 같은 금액을 부담합니다 (총 7.19%)\n'
      '• 보수월액 = 월급 + (전년 상여금 총액 ÷ 12)\n'
      '• 연말에 보수총액을 기준으로 정산(추가징수 또는 환급)합니다',
  '건강보험료':
      '병원 진료비의 본인부담금을 낮춰주는 사회보험료입니다.\n\n'
      '• 산정 기준: 보수월액의 3.595% (2026년)\n'
      '• 회사도 같은 금액을 부담합니다',
  '건강보험정산':
      '전년도 건강보험료를 실제 보수총액 기준으로 정산한 차액입니다.\n\n'
      '• 매월 납부한 보험료와 실제 보수총액 기준 보험료의 차이를 정산합니다\n'
      '• 양수(+): 추가 납부 / 음수(-): 환급\n'
      '• 매년 4월경에 정산되며, 보통 3~5회 분할 공제됩니다',
  '장기요양보험':
      '고령자·치매 환자 등의 요양 서비스를 위한 보험료입니다.\n\n'
      '• 산정 기준: 건강보험료의 13.14% (2026년)\n'
      '• 건강보험료에 연동되므로 별도로 계산할 필요 없습니다\n'
      '• 65세 이상이 되면 장기요양등급 판정 후 서비스를 이용할 수 있습니다',
  '장기요양보험료':
      '고령자·치매 환자 등의 요양 서비스를 위한 보험료입니다.\n\n'
      '• 산정 기준: 건강보험료의 13.14% (2026년)\n'
      '• 건강보험료에 연동되어 자동 산정됩니다',
  '고용보험':
      '실직 시 실업급여를 받기 위해 납부하는 보험료입니다.\n\n'
      '• 산정 기준: 보수월액의 0.9%\n'
      '• 회사는 규모에 따라 0.9~1.65%를 추가 부담합니다\n'
      '• 비자발적 퇴직 시 실업급여, 육아휴직급여 등을 받을 수 있습니다\n'
      '• 자발적 퇴직은 원칙적으로 실업급여 대상이 아닙니다',
  '고용보험료':
      '실직 시 실업급여를 받기 위해 납부하는 보험료입니다.\n\n'
      '• 산정 기준: 보수월액의 0.9%\n'
      '• 비자발적 퇴직 시 실업급여를 받을 수 있습니다',
  '소득세':
      '근로소득에 부과되는 세금으로, 매월 예상 세액을 미리 떼는 것(원천징수)입니다.\n\n'
      '• 간이세액표에 따라 월급·부양가족 수로 결정됩니다\n'
      '• 매월 낸 금액은 "예납"이며, 연말정산에서 실제 세액과 비교합니다\n'
      '• 연말정산 결과에 따라 환급 또는 추가 납부가 발생합니다\n'
      '• 부양가족이 많을수록, 각종 공제를 많이 받을수록 세금이 줄어듭니다',
  '근로소득세':
      '근로소득에 부과되는 세금입니다.\n\n'
      '• 간이세액표에 따라 원천징수되며, 연말정산으로 정산합니다\n'
      '• "소득세"와 동일한 항목입니다',
  '갑근세':
      '"갑종 근로소득세"의 줄임말로, 소득세와 동일합니다.\n\n'
      '• 예전 명칭이지만 일부 회사에서 아직 사용합니다\n'
      '• 매월 원천징수되고 연말정산으로 정산됩니다',
  '지방소득세':
      '소득세의 10%를 지방자치단체에 납부하는 세금입니다.\n\n'
      '• 소득세가 10만원이면 지방소득세는 1만원입니다\n'
      '• 소득세와 항상 연동되므로 별도 계산 없이 자동 결정됩니다\n'
      '• 거주지 지자체의 재원으로 사용됩니다',
  '주민세':
      '지방소득세의 이전 명칭입니다.\n\n'
      '• 소득세의 10%이며, 현재는 "지방소득세"가 정식 명칭입니다\n'
      '• 일부 회사 명세서에서 아직 "주민세"로 표기하기도 합니다',
  '기여금':
      '공무원연금 기여금으로, 공무원이 납부하는 연금 보험료입니다.\n\n'
      '• 기준소득월액의 9% (2026년)\n'
      '• 국민연금 대신 공무원연금에 가입하므로 국민연금은 공제되지 않습니다\n'
      '• 퇴직 후 공무원연금으로 수령합니다',
  '사학연금':
      '사립학교 교직원이 납부하는 연금 보험료입니다.\n\n'
      '• 사립학교교직원연금법에 따라 가입합니다\n'
      '• 국민연금 대신 사학연금에 가입합니다\n'
      '• 기준소득월액의 9%를 납부합니다',
  '군인연금':
      '직업군인이 납부하는 연금 보험료입니다.\n\n'
      '• 기준소득월액의 7%를 납부합니다\n'
      '• 국민연금 대신 군인연금에 가입합니다',
  '별정우체국연금':
      '별정우체국 직원에게 적용되는 특수직역연금입니다.\n\n'
      '• 별정우체국법에 근거합니다\n'
      '• 국민연금 대신 적용됩니다',
  '산재보험':
      '업무상 재해를 보상하기 위한 보험입니다.\n\n'
      '• 원칙적으로 전액 사업주 부담이므로 근로자 급여에서 공제되지 않습니다\n'
      '• 명세서에 표기된 경우, 회사가 참고용으로 기재한 것일 수 있습니다\n'
      '• 업종별 요율이 다릅니다 (0.7%~18.6%)',
  '기타공제': '회사별로 적용하는 추가 공제 항목입니다. (조합비, 사내대출 상환, 단체보험료 등)\n자세한 내용은 회사 인사팀에 문의하세요.',
  '조합비':
      '노동조합에 가입한 경우 매월 납부하는 조합 회비입니다.\n\n'
      '• 조합 규약에 따라 금액이 정해집니다\n'
      '• 급여에서 일괄 공제 후 노조에 납부됩니다 (체크오프 제도)',
  '노조비': '노동조합에 가입한 경우 매월 납부하는 조합 회비입니다.',
  '사내대출상환': '회사에서 대출받은 금액을 매월 급여에서 자동 공제하여 상환하는 금액입니다.',
  '대부금상환': '회사에서 대출받은 사내대부금을 매월 급여에서 상환하는 금액입니다.',
  '학자금상환':
      '학자금 대출(ICL) 상환을 위해 급여에서 원천공제하는 금액입니다.\n\n'
      '• 취업 후 상환(ICL) 제도에 따라 의무상환액이 결정됩니다\n'
      '• 연간 소득이 상환 기준을 초과하면 초과분의 일정 비율을 납부합니다',
  '가불금': '미리 지급받은 급여(가불)를 정산하기 위해 공제하는 금액입니다.',
  '선급금': '미리 지급받은 급여를 정산하기 위해 공제하는 금액입니다.',
  '단체보험':
      '회사가 가입한 단체보험(상해보험 등)의 근로자 부담분입니다.\n\n'
      '• 단체보장보험은 회사가 전액 부담하면 비과세될 수 있습니다\n'
      '• 근로자 부담분이 있으면 급여에서 공제됩니다',
  '재형저축': '재형저축 적립을 위해 급여에서 공제하는 금액입니다.\n비과세 혜택이 있는 장기저축 상품입니다.',
  '사택비': '회사 사택 이용에 따른 비용 공제입니다.',
  '기숙사비': '회사 기숙사 이용에 따른 비용 공제입니다.',
  '경조비반환': '경조사비를 지급받은 후 정산·반환하는 금액입니다.',
  '우리사주':
      '우리사주조합 출자금으로, 자사 주식을 매입하기 위해 적립하는 금액입니다.\n\n'
      '• 연 400만원까지 소득공제 혜택이 있습니다\n'
      '• 1년 이상 보유 시 인출 가능합니다',
  '상조회비': '사내 상조회 가입 시 매월 공제되는 회비입니다.\n경조사 발생 시 상조회에서 지원을 받을 수 있습니다.',
  '친목회비': '사내 친목단체 회비로, 부서·동기 모임 등의 활동비입니다.',
  '퇴직연금': '퇴직연금(DC형) 추가 납입분 또는 IRP 추가 불입분입니다.\n세액공제 혜택이 있습니다.',
  '식대공제': '사내식당 이용 시 식대의 일부를 급여에서 공제하는 금액입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 기본
  // ══════════════════════════════════════
  '기본급':
      '근로계약에 따른 기본 급여입니다.\n\n'
      '• 4대보험과 소득세 산정의 기준이 됩니다\n'
      '• 통상임금의 핵심 구성 요소이며, 연장·야간·휴일수당 계산의 기초가 됩니다\n'
      '• 퇴직금 산정에도 반영됩니다',
  '본봉': '기본급과 동일한 의미의 기본 급여입니다. 주로 공무원·공공기관에서 사용하는 용어입니다.',
  '호봉급': '호봉(근속연수)에 따라 결정되는 기본급입니다.\n호봉이 올라갈수록 급여가 인상됩니다.',
  '연봉월할액': '연봉을 12개월로 나눈 월 지급액입니다.\n연봉제 적용 시 매월 동일하게 지급됩니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 법정 수당
  // ══════════════════════════════════════
  '시간외수당':
      '소정근로시간 외에 근무한 시간에 대한 수당입니다.\n\n'
      '• 통상임금의 1.5배가 지급됩니다\n'
      '• 근로기준법에 따라 사용자가 반드시 지급해야 합니다\n'
      '• 월 52시간(연장 12시간 포함) 한도가 적용됩니다',
  '연장근무수당':
      '법정 근로시간(주 40시간)을 초과하여 근무 시 지급됩니다.\n\n'
      '• 통상임금의 50%를 가산하여 지급 (1.5배)\n'
      '• 연장근로 한도: 주 12시간\n'
      '• 5인 미만 사업장은 가산 의무 없음',
  '연장근로수당': '법정 근로시간(주 40시간)을 초과하여 근무 시 지급됩니다. 통상임금의 1.5배입니다.',
  '야간수당':
      '오후 10시~오전 6시 근무에 대한 수당입니다.\n\n'
      '• 통상임금의 50%를 추가 가산합니다\n'
      '• 연장근로와 야간근로가 겹치면 각각 50%씩 가산 (통상임금의 2배)\n'
      '• 야간교대 근무자에게 주로 해당됩니다',
  '야간근로수당': '오후 10시~오전 6시 근무에 대한 수당입니다. 통상임금의 0.5배가 추가 지급됩니다.',
  '휴일수당':
      '휴일에 근무할 경우 지급하는 수당입니다.\n\n'
      '• 8시간 이내: 통상임금의 1.5배\n'
      '• 8시간 초과: 통상임금의 2배\n'
      '• 관공서 공휴일도 유급휴일로 적용됩니다 (5인 이상 사업장)',
  '휴일근로수당': '휴일에 근무할 경우 지급하는 수당입니다. 8시간 이내 1.5배, 초과 시 2배입니다.',
  '연차수당':
      '미사용 연차에 대해 보상으로 지급하는 수당입니다.\n\n'
      '• 통상임금 × 미사용 연차일수로 계산합니다\n'
      '• 회사가 연차 사용을 촉진했는데도 미사용 시 수당 지급 의무가 없을 수 있습니다\n'
      '• 과세 대상입니다',
  '연차미사용수당': '사용하지 않은 연차휴가에 대한 금전 보상입니다.',
  '주휴수당':
      '1주 소정근로시간을 개근한 근로자에게 지급하는 유급 휴일 수당입니다.\n\n'
      '• 1주 15시간 이상 근무 시 발생합니다\n'
      '• 월급제 근로자는 기본급에 이미 포함되어 있습니다\n'
      '• 시급제·일급제 근로자에게 별도 표기됩니다',

  // ══════════════════════════════════════
  // 지급 항목 - 식비/교통
  // ══════════════════════════════════════
  '식대':
      '식사 제공 대신 지급하는 수당입니다.\n\n'
      '• 월 20만원까지 비과세 혜택이 있습니다\n'
      '• 20만원 초과분은 과세 대상입니다\n'
      '• 회사 구내식당이 있어도 별도 지급 가능합니다',
  '식비': '식사 제공 대신 지급하는 수당입니다. 월 20만원까지 비과세됩니다.',
  '중식대': '점심식사 비용으로 지급하는 수당입니다. 월 20만원까지 비과세됩니다.',
  '교통비': '출퇴근 교통비로 지급하는 수당입니다.',
  '차량유지비':
      '자가용을 업무에 사용할 경우 지급하는 수당입니다.\n\n'
      '• 월 20만원까지 비과세됩니다\n'
      '• 본인 명의 차량을 업무에 사용해야 합니다\n'
      '• 출퇴근용만으로는 비과세 요건을 충족하지 않습니다',
  '자가운전보조금': '자기 차량을 업무에 사용하는 경우 지급합니다. 월 20만원까지 비과세됩니다.',
  '통근버스비': '회사 통근버스가 없는 경우 출퇴근 교통비를 별도 지급하는 수당입니다.',
  '통근수당': '출퇴근 교통비를 보조하기 위해 지급하는 수당입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 상여/성과
  // ══════════════════════════════════════
  '상여금':
      '기본급 외에 추가로 지급하는 보너스입니다.\n\n'
      '• 과세 대상이며 소득세가 부과됩니다\n'
      '• 통상 기본급의 몇 %로 지급됩니다 (예: 기본급의 100%)\n'
      '• 다음 해 4대보험 보수월액에 반영됩니다',
  '상여': '기본급 외에 추가로 지급하는 보너스입니다. 과세 대상입니다.',
  '성과급':
      '업무 성과에 따라 지급하는 인센티브입니다.\n\n'
      '• 과세 대상이며, 지급 시 소득세가 원천징수됩니다\n'
      '• 개인·부서·회사 실적에 따라 차등 지급됩니다',
  '인센티브': '목표 달성 등에 따라 지급하는 성과 보상금입니다. 과세 대상입니다.',
  '경영성과급': '회사의 경영 성과(매출, 영업이익 등)에 따라 지급하는 보너스입니다. 과세 대상입니다.',
  'PS': '이익분배금(Profit Sharing)으로, 회사 이익의 일부를 직원에게 분배하는 것입니다. 과세 대상입니다.',
  'PI': '생산성 인센티브(Productivity Incentive)로, 생산성 목표 달성 시 지급되는 성과급입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 직책/직급/직무
  // ══════════════════════════════════════
  '직책수당':
      '직책(팀장, 부장 등)에 따라 지급하는 수당입니다.\n\n'
      '• 관리자 역할에 대한 보상입니다\n'
      '• 직책이 변경되면 수당도 변경됩니다\n'
      '• 통상임금에 포함될 수 있습니다',
  '직급수당': '직급(사원, 대리, 과장 등)에 따라 지급하는 수당입니다.\n승진 시 인상됩니다.',
  '직무수당': '담당 직무의 난이도·전문성에 따라 지급하는 수당입니다.\n특수 업무 담당자에게 지급됩니다.',
  '관리자수당': '관리직(팀장급 이상)에게 연장근로수당 대신 정액으로 지급하는 수당입니다.',
  '보직수당': '특정 보직(팀장, 파트장 등)을 맡은 직원에게 지급하는 수당입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 가족/육아
  // ══════════════════════════════════════
  '가족수당':
      '부양가족이 있는 근로자에게 지급하는 수당입니다.\n\n'
      '• 배우자, 자녀, 부모 등 부양가족 수에 따라 금액이 결정됩니다\n'
      '• 통상임금에 포함될 수 있습니다',
  '육아수당':
      '자녀 양육을 위해 지급하는 수당입니다.\n\n'
      '• 월 20만원까지 비과세됩니다 (2026년 기준)\n'
      '• 만 6세 이하 자녀가 있는 근로자에게 지급됩니다',
  '보육수당': '자녀 보육을 위해 지급하는 수당입니다. 월 20만원까지 비과세됩니다.',
  '출산축하금':
      '직원 본인 또는 배우자의 출산을 축하하기 위해 지급하는 금액입니다.\n\n'
      '• 회사 복리후생 차원에서 지급합니다\n'
      '• 비과세 한도는 별도로 없으며, 과세 대상입니다',
  '자녀학비보조': '직원 자녀의 학비(유치원~대학교)를 보조하는 수당입니다.\n회사 복리후생 제도에 따라 지급됩니다.',
  '학비보조수당': '직원 자녀의 학비를 보조하는 수당입니다. 회사별 지급 기준이 다릅니다.',
  '교육수당': '직원 본인 또는 자녀의 교육비를 지원하는 수당입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 명절/경조
  // ══════════════════════════════════════
  '명절휴가비':
      '설날·추석 등 명절에 지급하는 수당입니다.\n\n'
      '• 과세 대상이며 소득세가 부과됩니다\n'
      '• 보통 기본급의 50~100%가 지급됩니다\n'
      '• 단체협약이나 취업규칙에 지급 기준이 명시됩니다',
  '귀성여비': '명절에 고향 방문 교통비로 지급하는 수당입니다.\n과세 대상입니다.',
  '경조금':
      '결혼, 출산, 사망 등 경조사 발생 시 지급하는 금액입니다.\n\n'
      '• 회사 경조금 규정에 따라 지급됩니다\n'
      '• 사회통념상 타당한 범위 내에서 비과세됩니다',
  '결혼축하금': '직원 본인의 결혼을 축하하기 위해 지급하는 금액입니다.\n사회통념상 타당한 범위에서 비과세됩니다.',
  '조의금': '직원 본인 또는 가족의 사망 시 지급하는 부의금입니다.\n사회통념상 타당한 범위에서 비과세됩니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 특수근무 수당
  // ══════════════════════════════════════
  '위험수당':
      '위험한 업무 환경에서 근무하는 경우 지급하는 수당입니다.\n\n'
      '• 유해·위험 업무 종사자에게 지급됩니다\n'
      '• 월 20만원까지 비과세됩니다 (광산·일부 제조업 등)',
  '위험근무수당': '위험한 환경에서 근무하는 직원에게 지급하는 수당입니다.\n유해·위험 업무 종사 시 월 20만원까지 비과세됩니다.',
  '특수지근무수당': '도서·벽지 등 특수 지역에서 근무하는 직원에게 지급하는 수당입니다.\n공무원의 경우 법령으로 정해져 있습니다.',
  '특근수당': '특별근무(휴일·야간 등 비정규 시간 근무)에 대해 지급하는 수당입니다.',
  '당직수당':
      '야간 또는 휴일에 사무실·시설 관리를 위해 당직 근무 시 지급하는 수당입니다.\n\n'
      '• 실제 근로가 아닌 대기 성격이면 근로시간에 포함되지 않을 수 있습니다\n'
      '• 회사 규정에 따라 정액 또는 시간급으로 지급됩니다',
  '비상대기수당': '비상 상황 대비를 위해 대기하는 경우 지급하는 수당입니다.\n콜대기, 온콜(on-call) 수당으로도 불립니다.',
  '교대수당': '교대 근무(2교대, 3교대 등) 근로자에게 교대 근무에 대한 보상으로 지급하는 수당입니다.',
  '현장수당': '사무실이 아닌 현장(공사현장, 외근 등)에서 근무할 때 지급하는 수당입니다.',
  '출장비':
      '업무 출장 시 교통비, 숙박비, 식비 등을 보전하기 위해 지급하는 비용입니다.\n\n'
      '• 실비 정산 시 비과세됩니다\n'
      '• 일비(정액) 형태로 지급 시에도 실비변상적 성격이면 비과세 가능',
  '호출수당': '비상 호출 시 지급하는 수당입니다. IT, 의료, 공공기관 등에서 주로 지급됩니다.',
  '콜수당': '비상시 호출 대기 및 실제 호출 시 지급하는 수당입니다.',

  // ══════════════════════════════════════
  // 지급 항목 - 기타 수당
  // ══════════════════════════════════════
  '자격수당':
      '업무 관련 자격증 보유 시 지급하는 수당입니다.\n\n'
      '• 국가기술자격, 전문자격 등 회사가 인정하는 자격증 대상\n'
      '• 자격증 종류·등급에 따라 금액이 다릅니다',
  '기술수당': '특수 기술·전문성에 대해 지급하는 수당입니다.',
  '통신비': '업무용 휴대폰 등 통신비로 지급하는 수당입니다.',
  '복리후생비': '직원 복지를 위해 지급하는 비용입니다. (체력단련비, 문화생활비 등)',
  '체력단련비': '직원의 건강관리를 위해 지급하는 복리후생 수당입니다.',
  '문화생활비': '직원의 문화·여가 활동을 위해 지급하는 복리후생 수당입니다.',
  '근속수당':
      '장기 근속 직원에게 지급하는 수당입니다.\n\n'
      '• 근속연수에 따라 금액이 증가합니다\n'
      '• 장기 근무에 대한 보상 및 이직 방지 목적입니다',
  '정근수당': '장기 근속에 따라 지급되는 수당입니다. 주로 공무원·공공기관에서 사용합니다.',
  '근무환경개선비': '쾌적한 근무환경 조성을 위해 지급하는 비용입니다.',
  '연구활동비':
      '연구직 직원에게 연구 활동을 위해 지급하는 비용입니다.\n\n'
      '• 중소기업 연구인력: 월 20만원까지 비과세\n'
      '• 기업부설연구소·연구개발전담부서 근무자 대상',
  '연구보전비': '연구직 종사자에게 연구 수행을 위해 지급하는 보전 비용입니다.',
  '연구개발수당':
      '연구개발(R&D) 업무를 수행하는 직원에게 지급하는 수당입니다.\n\n'
      '• 기업부설연구소, 연구개발전담부서 소속 연구원 대상\n'
      '• 중소기업 연구인력은 월 20만원까지 비과세\n'
      '• 연구 전문성과 성과에 대한 보상 성격입니다',
  '연구수당':
      '연구 업무를 담당하는 직원에게 지급하는 수당입니다.\n\n'
      '• 연구개발 직무에 종사하는 근로자 대상\n'
      '• 기업부설연구소 인정을 받은 경우 비과세 혜택 가능',
  '연구개발비': '연구개발 프로젝트 수행에 필요한 비용을 보전하기 위해 지급하는 금액입니다.',
  '연구장려금': '우수 연구 성과를 낸 연구원에게 격려 차원으로 지급하는 보상금입니다.',
  'SW수당':
      '소프트웨어 개발·운영 업무를 담당하는 직원에게 지급하는 수당입니다.\n\n'
      '• SW 개발, 운영, 유지보수 등 IT 직무 종사자 대상\n'
      '• 기술직 특성을 반영한 직무수당 성격입니다\n'
      '• 과세 대상이며, 통상임금에 포함될 수 있습니다',
  'SW개발수당': '소프트웨어 개발 업무를 수행하는 직원에게 지급하는 직무수당입니다.\n과세 대상입니다.',
  'SW운영수당': '소프트웨어 시스템 운영·유지보수를 담당하는 직원에게 지급하는 수당입니다.',
  'IT수당': 'IT(정보기술) 관련 업무를 담당하는 직원에게 지급하는 직무수당입니다.\n과세 대상입니다.',
  '전산수당': '전산(컴퓨터·시스템) 관련 업무를 담당하는 직원에게 지급하는 수당입니다.',
  '기술개발수당': '신기술 개발 업무를 수행하는 직원에게 기술 개발 활동에 대한 보상으로 지급하는 수당입니다.',
  '업무관리수당':
      '초과근무(연장·야간·휴일)수당을 별도 정산 없이 매월 고정 금액으로 지급하는 수당입니다.\n\n'
      '• "포괄임금제"에 따라 일정 시간의 초과근무를 미리 포함하여 지급합니다\n'
      '• 실제 초과근무 시간과 관계없이 매월 동일한 금액이 지급됩니다\n'
      '• 고정 OT(Overtime)수당이라고도 합니다\n'
      '• 실제 초과근무가 고정 시간을 초과하면 추가 수당을 청구할 수 있습니다\n'
      '• 통상임금에 포함되며, 과세 대상입니다',
  '업무추진비':
      '업무 수행에 필요한 각종 비용을 보전하기 위해 지급하는 금액입니다.\n\n'
      '• 접대비, 회의비, 업무 관련 경비 등을 포함합니다\n'
      '• 실비변상적 성격이면 비과세, 정액 지급이면 과세 대상',
  '프로젝트수당': '특정 프로젝트 수행에 대한 보상으로 지급하는 수당입니다.\n프로젝트 기간 한정으로 지급되는 경우가 많습니다.',
  '벽지수당': '교통이 불편한 오지·벽지에서 근무하는 경우 지급하는 수당입니다.',
  '해외근무수당': '해외 주재·파견 근무 시 지급하는 수당입니다.\n해외 체재비, 주택수당 등이 포함될 수 있습니다.',
  '어학수당': '외국어 능력(TOEIC, JLPT 등)에 따라 지급하는 수당입니다.',
  '특별수당': '회사가 별도로 정한 특별한 사유로 지급하는 수당입니다.',
  '포상금': '우수한 업무 성과나 공로를 인정하여 지급하는 보상금입니다.',
  '영업수당': '영업·판매직 근로자에게 영업 활동에 대한 보상으로 지급하는 수당입니다.\n과세 대상입니다.',
  '판매수당': '판매 실적에 따라 지급하는 수당입니다. 과세 대상입니다.',
  '주택수당': '주거비 보조 목적으로 지급하는 수당입니다. 과세 대상입니다.',
  '이사비': '인사이동으로 인한 이사 비용을 보조하는 수당입니다.\n실비변상적 성격이면 비과세 가능합니다.',
  '전근수당': '전근(근무지 변경)으로 인한 비용을 보조하는 수당입니다.',
  '건강검진비': '정기 건강검진 비용입니다.\n법정 의무 건강검진은 비과세 대상입니다.',
  '자기개발비': '도서 구입, 자격증 취득 등 자기계발 목적으로 지급하는 비용입니다.',
  '도서벽지수당':
      '도서·벽지 지역에서 근무하는 경우 지급하는 수당입니다.\n\n'
      '• 월 20만원까지 비과세됩니다\n'
      '• 공무원·교원에게 주로 지급됩니다',
  '피복비':
      '업무에 필요한 작업복, 유니폼 등의 구입·세탁 비용입니다.\n\n'
      '• 현물(유니폼) 지급 시 비과세\n'
      '• 금전 지급 시 과세 대상입니다',
  '생산직비과세':
      '생산직 근로자의 초과근로수당 비과세분입니다.\n\n'
      '• 월정액 급여 210만원 이하 생산직 근로자 대상\n'
      '• 연장·야간·휴일근로수당 합계 연 240만원까지 비과세',
  '국외근로소득':
      '해외에서 근로를 제공한 대가로 지급하는 급여입니다.\n\n'
      '• 일반 해외근무: 월 100만원까지 비과세\n'
      '• 원양어선·국외건설: 월 300만원까지 비과세',
};

/// 공제 항목 키워드
const _deductionKeywords = [
  '국민연금', '건강보험', '장기요양', '고용보험', '소득세', '근로소득세',
  '갑근세', '지방소득세', '주민세', '기타공제', '조합비', '노조비',
  '사내대출', '대부금', '학자금', '가불금', '선급금', '공제', '단체보험',
  '재형저축', '사택비', '기숙사비', '경조비반환', '기여금', '사학연금',
  '군인연금', '별정우체국', '산재보험', '우리사주', '정산', '상조회비',
  '퇴직연금', '식대공제', '친목회비',
];

class PayslipAnalyzerScreen extends StatefulWidget {
  const PayslipAnalyzerScreen({super.key});

  @override
  State<PayslipAnalyzerScreen> createState() => _PayslipAnalyzerScreenState();
}

class _PayslipAnalyzerScreenState extends State<PayslipAnalyzerScreen> {
  final _controller = TextEditingController();
  final _formatter = NumberFormat('#,###');
  final _imagePicker = ImagePicker();
  List<_PayslipItem>? _items;
  bool _isProcessing = false;
  File? _selectedImage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      if (picked == null) return;

      setState(() {
        _isProcessing = true;
        _selectedImage = File(picked.path);
      });

      final inputImage = InputImage.fromFilePath(picked.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.korean);
      final recognized = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      // 모든 텍스트 요소를 좌표와 함께 수집
      final elements = <_OcrElement>[];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          for (final element in line.elements) {
            final rect = element.boundingBox;
            elements.add(_OcrElement(
              text: element.text,
              x: rect.left,
              y: rect.top,
              height: rect.height,
            ));
          }
        }
      }

      if (elements.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('이미지에서 텍스트를 인식하지 못했습니다. 다른 사진을 시도해주세요.')),
          );
        }
        setState(() => _isProcessing = false);
        return;
      }

      // 평균 높이 계산 (threshold 기준)
      elements.sort((a, b) => a.y.compareTo(b.y));
      double avgHeight = elements.fold<double>(0, (s, e) => s + e.height) / elements.length;
      if (avgHeight < 10) avgHeight = 10;
      final threshold = avgHeight * 0.7;

      // Y좌표 기준으로 같은 줄끼리 그룹화 (그룹 평균 Y 사용)
      final lines = <List<_OcrElement>>[];
      List<_OcrElement> currentLine = [elements.first];
      double lineAvgY = elements.first.y;

      for (int i = 1; i < elements.length; i++) {
        if ((elements[i].y - lineAvgY).abs() < threshold) {
          currentLine.add(elements[i]);
          // 그룹 평균 Y 갱신
          lineAvgY = currentLine.fold<double>(0, (s, e) => s + e.y) / currentLine.length;
        } else {
          lines.add(currentLine);
          currentLine = [elements[i]];
          lineAvgY = elements[i].y;
        }
      }
      lines.add(currentLine);

      // 각 줄 내에서 X좌표(왼→오) 정렬 후 합치기
      final ocrText = lines.map((line) {
        line.sort((a, b) => a.x.compareTo(b.x));
        return line.map((e) => e.text).join(' ');
      }).join('\n');

      _controller.text = ocrText;
      setState(() => _isProcessing = false);
      _analyze();
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('이미지 처리 중 오류가 발생했습니다: $e')),
        );
      }
    }
  }

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.first.path;
      if (path == null) return;

      setState(() {
        _isProcessing = true;
        _selectedImage = null;
      });

      final bytes = await File(path).readAsBytes();
      final document = syncfusion_pdf.PdfDocument(inputBytes: bytes);
      final extractor = syncfusion_pdf.PdfTextExtractor(document);

      final buffer = StringBuffer();
      for (int i = 0; i < document.pages.count; i++) {
        final pageText = extractor.extractText(startPageIndex: i);
        if (pageText.isNotEmpty) {
          buffer.writeln(pageText);
        }
      }
      document.dispose();

      final pdfText = buffer.toString().trim();
      if (pdfText.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF에서 텍스트를 추출하지 못했습니다. 스캔된 PDF는 카메라/갤러리로 시도해주세요.')),
          );
        }
        setState(() => _isProcessing = false);
        return;
      }

      _controller.text = pdfText;
      setState(() => _isProcessing = false);
      _analyze();
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF 처리 중 오류가 발생했습니다: $e')),
        );
      }
    }
  }

  void _analyze() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('급여 명세서를 붙여넣거나 사진을 촬영해주세요')),
      );
      return;
    }

    final items = _parsePayslip(text);

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('인식된 항목이 없습니다. 항목명과 금액이 포함된 형식으로 다시 시도해주세요.')),
      );
      return;
    }

    setState(() => _items = items);
  }

  List<_PayslipItem> _parsePayslip(String text) {
    final items = <_PayslipItem>[];
    final seen = <String>{};
    final lines = text.split('\n');

    // 한글 항목명(영문 포함 가능) + 숫자 금액 쌍을 매칭
    final pairPattern = RegExp(
      r'([가-힣A-Za-z]{2,12})\s*[:\s]\s*([-]?[\d,]{3,})',
    );

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      final matches = pairPattern.allMatches(trimmed);
      for (final m in matches) {
        final name = m.group(1)!.trim();
        final amountStr = m.group(2)!.replaceAll(',', '');
        final amount = int.tryParse(amountStr);

        if (name.isEmpty || amount == null || amount == 0) continue;
        if (seen.contains(name)) continue;
        seen.add(name);

        final isDeduction = _deductionKeywords.any((k) => name.contains(k));

        // 가장 긴 키가 우선 매칭 (예: "연구개발수당"이 "연구수당"보다 우선)
        String explanation = '';
        String matchedKey = '';
        for (final entry in _explanations.entries) {
          if (name.contains(entry.key) && entry.key.length > matchedKey.length) {
            explanation = entry.value;
            matchedKey = entry.key;
          }
        }
        if (explanation.isEmpty) {
          explanation = isDeduction
              ? '급여에서 공제되는 항목입니다. 자세한 내용은 회사 인사팀에 문의하세요.'
              : '급여로 지급되는 항목입니다. 자세한 내용은 회사 인사팀에 문의하세요.';
        }

        // 공제 항목은 역산 계산 추가
        final calculation = isDeduction ? _reverseCalculate(name, amount) : null;

        items.add(_PayslipItem(
          name: name,
          amount: amount,
          isDeduction: isDeduction,
          explanation: explanation,
          calculation: calculation,
        ));
      }
    }

    return items;
  }

  void _clear() {
    setState(() {
      _controller.clear();
      _items = null;
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final deductionItems = _items?.where((i) => i.isDeduction).toList() ?? [];
    final payItems = _items?.where((i) => !i.isDeduction).toList() ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('급여명세서 항목 설명'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_items != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: '초기화',
              onPressed: _clear,
            ),
        ],
      ),
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 안내
              Card(
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.indigo[400]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '급여명세서의 각 항목이 무엇인지,\n왜 공제되는지 쉽게 설명해 드립니다.',
                          style: TextStyle(fontSize: 14, color: Colors.indigo[700], height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 입력 카드
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '명세서 입력',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('카메라 촬영'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library),
                              label: const Text('갤러리 선택'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isProcessing ? null : _pickPdf,
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('PDF 파일 선택'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),

                      if (_isProcessing) ...[
                        const SizedBox(height: 16),
                        const Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 8),
                              Text('명세서를 인식하는 중...'),
                            ],
                          ),
                        ),
                      ],

                      if (_selectedImage != null && !_isProcessing) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _selectedImage!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('또는 직접 입력',
                                style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: _controller,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          hintText: '예시:\n기본급 3,000,000  국민연금 142,500\n식대 200,000  건강보험 107,850\n상여금 500,000  소득세 85,000',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _isProcessing ? null : _analyze,
                          icon: const Icon(Icons.search),
                          label: const Text('항목 분석하기', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_items != null) ...[
                const SizedBox(height: 20),

                // 공제 항목 차트
                if (deductionItems.isNotEmpty) ...[
                  _buildDeductionChart(deductionItems),
                  const SizedBox(height: 20),
                ],

                // 공제 항목 (메인)
                if (deductionItems.isNotEmpty) ...[
                  _buildSectionHeader(
                    '공제 항목 상세',
                    '각 항목을 터치하면 설명과 역산 결과를 볼 수 있습니다',
                    Icons.remove_circle,
                    Colors.red,
                  ),
                  const SizedBox(height: 8),
                  ...deductionItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildItemCard(item),
                  )),
                ],

                // 지급 항목
                if (payItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildSectionHeader(
                    '지급 항목',
                    '각 항목을 터치하면 설명을 볼 수 있습니다',
                    Icons.add_circle,
                    Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  ...payItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildItemCard(item),
                  )),
                ],

                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '* 2026년 기준 4대보험 요율이 적용됩니다\n'
                    '* 역산 결과는 추정값이며 실제와 다를 수 있습니다',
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

  static const _barColors = [
    Color(0xFFEF5350),
    Color(0xFFFF7043),
    Color(0xFFFFA726),
    Color(0xFFAB47BC),
    Color(0xFF5C6BC0),
    Color(0xFF78909C),
  ];

  Widget _buildDeductionChart(List<_PayslipItem> items) {
    final totalDeduction = items.fold<int>(0, (sum, i) => sum + i.amount);
    if (totalDeduction == 0) return const SizedBox.shrink();

    final sorted = List<_PayslipItem>.from(items)
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.pie_chart, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Text('공제 내역 한눈에 보기',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text('총 공제액: ${_formatter.format(totalDeduction)}원',
                style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 16),

            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 28,
                child: Row(
                  children: [
                    for (int i = 0; i < sorted.length; i++)
                      Expanded(
                        flex: sorted[i].amount,
                        child: Container(
                          color: _barColors[i % _barColors.length],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            ...List.generate(sorted.length, (i) {
              final item = sorted[i];
              final ratio = item.amount / totalDeduction;
              final percent = (ratio * 100).toStringAsFixed(1);
              final color = _barColors[i % _barColors.length];

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10, height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(item.name,
                              style: const TextStyle(fontSize: 14)),
                        ),
                        Text('${_formatter.format(item.amount)}원',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 48,
                          child: Text('$percent%',
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color,
              )),
              Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(_PayslipItem item) {
    final color = item.isDeduction ? Colors.red : Colors.blue;
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Icon(
          item.isDeduction ? Icons.trending_down : Icons.trending_up,
          color: color,
          size: 20,
        ),
        title: Text(item.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        trailing: Text(
          '${_formatter.format(item.amount)}원',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
        ),
        children: [
          // 설명
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.15)),
            ),
            child: Text(
              item.explanation,
              style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.6),
            ),
          ),
          // 역산 계산 결과 (공제 항목만)
          if (item.calculation != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calculate, size: 16, color: Colors.amber[800]),
                      const SizedBox(width: 6),
                      Text('역산 결과',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amber[900])),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.calculation!,
                    style: TextStyle(fontSize: 13, color: Colors.grey[800], height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
