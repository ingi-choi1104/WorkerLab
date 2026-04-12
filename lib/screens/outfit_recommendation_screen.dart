import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../utils/korean_regions.dart';
import 'settings_screen.dart';
import '../widgets/banner_ad_widget.dart';

class OutfitRecommendationScreen extends StatefulWidget {
  const OutfitRecommendationScreen({super.key});

  @override
  State<OutfitRecommendationScreen> createState() =>
      _OutfitRecommendationScreenState();
}

class _OutfitRecommendationScreenState
    extends State<OutfitRecommendationScreen> {
  KoreanRegion _selectedRegion = koreanRegions[0];
  KoreanDistrict _selectedDistrict = koreanRegions[0].districts[0];
  String _style = 'formal';
  String _gender = 'male';
  bool _isLoading = false;
  bool _isLocating = false;
  String? _error;

  // API에서 가져온 데이터
  double? _temperature;
  double? _tempMin;
  double? _tempMax;
  int? _weatherCode;
  double? _windSpeed;
  int? _humidity;
  double? _precipitation;
  double? _pm25;
  double? _pm10;

  final Map<String, String> _styleOptions = {
    'formal': '포멀/비즈니스',
    'casual': '캐주얼',
    'smart': '스마트 캐주얼',
    'outdoor': '아웃도어/활동적',
  };

  @override
  void initState() {
    super.initState();
    _loadSettingsAndDetect();
  }

  Future<void> _loadSettingsAndDetect() async {
    final style = await AppSettings.getOutfitStyle();
    final gender = await AppSettings.getGender();
    if (mounted) {
      setState(() {
        _style = style;
        _gender = gender;
      });
    }
    _autoDetectLocation();
  }

  /// 두 좌표 간 거리 계산 (Haversine, km)
  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
            sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  /// 가장 가까운 지역 찾기
  void _findNearestDistrict(double lat, double lon) {
    double minDist = double.infinity;
    KoreanRegion? nearestRegion;
    KoreanDistrict? nearestDistrict;

    for (final region in koreanRegions) {
      for (final district in region.districts) {
        final dist = _distanceKm(lat, lon, district.lat, district.lon);
        if (dist < minDist) {
          minDist = dist;
          nearestRegion = region;
          nearestDistrict = district;
        }
      }
    }

    if (nearestRegion != null && nearestDistrict != null) {
      setState(() {
        _selectedRegion = nearestRegion!;
        _selectedDistrict = nearestDistrict!;
      });
    }
  }

  /// GPS로 현재 위치 감지 → 가장 가까운 지역 자동 선택
  Future<void> _autoDetectLocation() async {
    setState(() => _isLocating = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // 위치 서비스 꺼져 있으면 기본값으로 날씨 조회
        _fetchWeather();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _fetchWeather();
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _fetchWeather();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      _findNearestDistrict(position.latitude, position.longitude);
    } catch (_) {
      // 위치 감지 실패 시 기본값 사용
    } finally {
      setState(() => _isLocating = false);
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final weatherUrl = Uri.parse(
          'https://api.open-meteo.com/v1/forecast'
          '?latitude=${_selectedDistrict.lat}&longitude=${_selectedDistrict.lon}'
          '&current=temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m,precipitation'
          '&daily=temperature_2m_max,temperature_2m_min'
          '&forecast_days=1'
          '&timezone=Asia%2FSeoul');

      final airUrl = Uri.parse(
          'https://air-quality-api.open-meteo.com/v1/air-quality'
          '?latitude=${_selectedDistrict.lat}&longitude=${_selectedDistrict.lon}'
          '&current=pm10,pm2_5'
          '&timezone=Asia%2FSeoul');

      final responses = await Future.wait([
        http.get(weatherUrl),
        http.get(airUrl),
      ]);

      if (responses[0].statusCode == 200) {
        final weatherData = jsonDecode(responses[0].body);
        final current = weatherData['current'];
        _temperature = (current['temperature_2m'] as num).toDouble();
        _weatherCode = current['weather_code'] as int;
        _windSpeed = (current['wind_speed_10m'] as num).toDouble();
        _humidity = (current['relative_humidity_2m'] as num).toInt();
        _precipitation = (current['precipitation'] as num).toDouble();

        final daily = weatherData['daily'];
        if (daily != null) {
          final maxList = daily['temperature_2m_max'] as List?;
          final minList = daily['temperature_2m_min'] as List?;
          if (maxList != null && maxList.isNotEmpty) {
            _tempMax = (maxList[0] as num).toDouble();
          }
          if (minList != null && minList.isNotEmpty) {
            _tempMin = (minList[0] as num).toDouble();
          }
        }
      }

      if (responses[1].statusCode == 200) {
        final airData = jsonDecode(responses[1].body);
        final current = airData['current'];
        _pm25 = (current['pm2_5'] as num?)?.toDouble();
        _pm10 = (current['pm10'] as num?)?.toDouble();
      }
    } catch (e) {
      _error = '날씨 정보를 가져올 수 없습니다.\n네트워크 연결을 확인해주세요.';
    }

    setState(() => _isLoading = false);
  }

  double get _tempRange =>
      (_tempMax != null && _tempMin != null) ? _tempMax! - _tempMin! : 0;

  String _getWeatherCondition() {
    if (_weatherCode == null) return 'sunny';
    final code = _weatherCode!;
    if (code <= 1) return 'sunny';
    if (code <= 3 || code == 45 || code == 48) return 'cloudy';
    if (code >= 71 && code <= 77 || code == 85 || code == 86) return 'snowy';
    if (code >= 51) return 'rainy';
    return 'sunny';
  }

  String _getWeatherDescription() {
    if (_weatherCode == null) return '정보 없음';
    switch (_weatherCode!) {
      case 0:
        return '맑음';
      case 1:
        return '대체로 맑음';
      case 2:
        return '부분적 흐림';
      case 3:
        return '흐림';
      case 45:
      case 48:
        return '안개';
      case 51:
      case 53:
      case 55:
        return '이슬비';
      case 61:
      case 63:
      case 65:
        return '비';
      case 71:
      case 73:
      case 75:
        return '눈';
      case 77:
        return '싸락눈';
      case 80:
      case 81:
      case 82:
        return '소나기';
      case 85:
      case 86:
        return '눈 소나기';
      case 95:
        return '뇌우';
      case 96:
      case 99:
        return '우박 동반 뇌우';
      default:
        return '알 수 없음';
    }
  }

  IconData _getWeatherIcon() {
    final condition = _getWeatherCondition();
    switch (condition) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'cloudy':
        return Icons.cloud;
      case 'rainy':
        return Icons.water_drop;
      case 'snowy':
        return Icons.ac_unit;
      default:
        return Icons.wb_sunny;
    }
  }

  Color _getWeatherColor() {
    final condition = _getWeatherCondition();
    switch (condition) {
      case 'sunny':
        return Colors.orange;
      case 'cloudy':
        return Colors.blueGrey;
      case 'rainy':
        return Colors.blue;
      case 'snowy':
        return Colors.indigo;
      default:
        return Colors.orange;
    }
  }

  String _getDustLevel() {
    if (_pm25 == null) return 'good';
    if (_pm25! <= 15) return 'good';
    if (_pm25! <= 35) return 'moderate';
    if (_pm25! <= 75) return 'bad';
    return 'veryBad';
  }

  String _getDustLevelText() {
    switch (_getDustLevel()) {
      case 'good':
        return '좋음';
      case 'moderate':
        return '보통';
      case 'bad':
        return '나쁨';
      case 'veryBad':
        return '매우 나쁨';
      default:
        return '정보 없음';
    }
  }

  Color _getDustColor() {
    switch (_getDustLevel()) {
      case 'good':
        return Colors.blue;
      case 'moderate':
        return Colors.green;
      case 'bad':
        return Colors.orange;
      case 'veryBad':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getTemperatureColor([double? temp]) {
    final t = temp ?? _temperature;
    if (t == null) return Colors.grey;
    if (t <= 0) return Colors.blue[900]!;
    if (t <= 10) return Colors.blue;
    if (t <= 20) return Colors.green;
    if (t <= 30) return Colors.orange;
    return Colors.red;
  }

  /// 특수 항목만 이모지 매칭 (우산, 마스크)
  String? _matchEmoji(String text) {
    if (text.contains('우산') || text.contains('방수')) return '☂️';
    if (text.contains('마스크')) return '😷';
    return null;
  }

  /// 추천 착장 목록 반환 (이모지 + 텍스트)
  List<Map<String, String>> _getOutfitRecommendation() {
    if (_temperature == null) {
      return [{'emoji': '', 'text': '날씨 정보를 먼저 가져와주세요'}];
    }
    final temp = _temperature!;
    final bool bigRange = _tempRange >= 10;
    final bool isMale = _gender == 'male';
    List<String> texts = [];

    if (temp <= -10) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['롱 패딩 또는 울 코트', '내복 (상하의)', '히트텍 이너웨어', '정장 (두꺼운 울 소재)', '목도리 & 장갑', '방한 구두 또는 부츠']
            : ['롱 패딩 또는 울 코트', '내복 (상하의)', '히트텍 이너웨어', '정장 또는 울 원피스 + 두꺼운 스타킹', '목도리 & 장갑', '방한 부츠 또는 앵클부츠']);
      } else {
        texts.addAll(isMale
            ? ['롱 패딩', '내복 (상하의)', '기모 후드티/맨투맨', '기모 바지', '목도리 & 장갑 & 비니', '방한 부츠']
            : ['롱 패딩', '내복 (상하의)', '기모 후드티/맨투맨', '기모 바지 또는 기모 레깅스', '목도리 & 장갑 & 비니', '방한 부츠 또는 어그부츠']);
      }
    } else if (temp <= 0) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['울 코트', '내복 (상하의)', '히트텍 이너', '정장 (울 소재)', '머플러', '가죽 구두']
            : ['울 코트', '내복 (상하의)', '히트텍 이너', '정장 또는 니트 원피스 + 두꺼운 스타킹', '머플러', '앵클부츠 또는 로퍼']);
      } else {
        texts.addAll(isMale
            ? ['숏 패딩 또는 두꺼운 코트', '내복 (상하의)', '니트/후드티', '기모 바지', '머플러', '운동화/부츠']
            : ['숏 패딩 또는 두꺼운 코트', '내복 (상하의)', '니트/후드티', '기모 바지 또는 기모 레깅스', '머플러', '부츠/운동화']);
      }
    } else if (temp <= 5) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['코트', '내복 (선택)', '셔츠 + 니트 조끼', '정장 바지', '머플러 (선택)', '구두']
            : ['코트', '내복 (선택)', '블라우스 + 니트 조끼', '정장 바지 또는 스커트 + 스타킹', '머플러 (선택)', '앵클부츠 또는 펌프스']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['코트', '내복 (선택)', '니트 + 셔츠 레이어드', '슬랙스 또는 청바지', '첼시 부츠']
            : ['코트', '내복 (선택)', '니트 + 블라우스 레이어드', '슬랙스 또는 청바지', '첼시 부츠 또는 앵클부츠']);
      } else {
        texts.addAll(isMale
            ? ['패딩 또는 두꺼운 자켓', '내복 (선택)', '맨투맨/후드티', '청바지/면바지', '운동화']
            : ['패딩 또는 두꺼운 자켓', '내복 (선택)', '맨투맨/후드티', '청바지/기모 레깅스', '운동화/부츠']);
      }
    } else if (temp <= 10) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['트렌치코트', '셔츠 + 가디건', '정장 바지', '구두']
            : ['트렌치코트', '블라우스 + 가디건', '정장 바지 또는 미디스커트 + 스타킹', '펌프스 또는 로퍼']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['자켓', '셔츠 또는 얇은 니트', '슬랙스/치노', '로퍼']
            : ['자켓', '블라우스 또는 얇은 니트', '슬랙스/치노 또는 미디스커트', '로퍼 또는 플랫슈즈']);
      } else {
        texts.addAll(isMale
            ? ['자켓/점퍼', '긴팔 티셔츠', '청바지', '운동화']
            : ['자켓/점퍼', '긴팔 티셔츠', '청바지/레깅스', '운동화/스니커즈']);
      }
    } else if (temp <= 15) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['가벼운 자켓/블레이저', '셔츠', '정장 바지', '구두']
            : ['가벼운 자켓/블레이저', '블라우스', '정장 바지 또는 스커트', '펌프스 또는 로퍼']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['가디건 또는 얇은 자켓', '셔츠/폴로', '슬랙스', '로퍼/스니커즈']
            : ['가디건 또는 얇은 자켓', '블라우스/니트', '슬랙스 또는 미디스커트', '로퍼/플랫슈즈']);
      } else {
        texts.addAll(isMale
            ? ['후드집업/가디건', '긴팔 티셔츠', '청바지/면바지', '운동화']
            : ['후드집업/가디건', '긴팔 티셔츠', '청바지/면바지', '운동화/스니커즈']);
      }
    } else if (temp <= 20) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['블레이저 (선택)', '셔츠', '면 정장 바지', '구두']
            : ['블레이저 (선택)', '블라우스', '면 정장 바지 또는 스커트', '펌프스 또는 뮬']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['얇은 가디건 (선택)', '폴로셔츠/셔츠', '면바지/치노', '로퍼']
            : ['얇은 가디건 (선택)', '블라우스/반팔 니트', '면바지 또는 미디스커트', '로퍼/뮬']);
      } else {
        texts.addAll(isMale
            ? ['얇은 긴팔/반팔', '청바지/면바지', '운동화']
            : ['얇은 긴팔/반팔', '청바지/면바지/스커트', '운동화/스니커즈']);
      }
    } else if (temp <= 25) {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['반팔 셔츠 또는 얇은 셔츠', '린넨 정장 바지', '가벼운 구두']
            : ['반팔 블라우스 또는 얇은 셔츠', '린넨 정장 바지 또는 스커트', '펌프스 또는 뮬']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['반팔 폴로/셔츠', '면바지/치노', '로퍼/캔버스화']
            : ['반팔 블라우스/니트', '면바지 또는 미디스커트', '로퍼/에스파드리유']);
      } else {
        texts.addAll(isMale
            ? ['반팔 티셔츠', '반바지/면바지', '운동화/샌들']
            : ['반팔 티셔츠/크롭탑', '반바지/면바지/스커트', '운동화/샌들']);
      }
    } else {
      if (_style == 'formal') {
        texts.addAll(isMale
            ? ['린넨 셔츠', '얇은 면 바지', '통기성 좋은 구두']
            : ['린넨 블라우스', '얇은 면 바지 또는 스커트', '통기성 좋은 펌프스 또는 뮬']);
      } else if (_style == 'smart') {
        texts.addAll(isMale
            ? ['린넨 셔츠/반팔', '린넨 바지/반바지', '에스파드리유/로퍼']
            : ['린넨 블라우스/반팔', '린넨 바지/스커트', '에스파드리유/샌들']);
      } else {
        texts.addAll(isMale
            ? ['반팔/민소매', '반바지', '샌들/슬리퍼']
            : ['반팔/민소매/원피스', '반바지/스커트', '샌들/슬리퍼']);
      }
    }

    // 비/눈 시 우산
    final condition = _getWeatherCondition();
    if (condition == 'rainy' || condition == 'snowy') {
      texts.add(condition == 'rainy' ? '우산 필수' : '우산 또는 방수 자켓');
    }

    // 미세먼지
    final dust = _getDustLevel();
    if (dust == 'bad' || dust == 'veryBad') {
      texts.add('마스크 착용');
    }

    List<Map<String, String>> items = texts
        .map((t) => {'emoji': _matchEmoji(t) ?? '', 'text': t})
        .toList();

    // 일교차 레이어링 조언
    if (bigRange) {
      items.add({'emoji': '', 'text': ''});
      items.add({'emoji': '⚠️', 'text': '일교차 ${_tempRange.toStringAsFixed(1)}°C — 레이어드 착장 추천!'});
      if (_tempMin != null && _tempMin! <= 15 && _tempMax != null && _tempMax! >= 20) {
        items.add({'emoji': '💡', 'text': '겉옷을 챙기고 안에는 반팔/얇은 옷을 입으세요'});
      } else if (_tempMin != null && _tempMin! <= 5) {
        items.add({'emoji': '💡', 'text': '두꺼운 겉옷 + 탈의 가능한 레이어드 구성 추천'});
      } else {
        items.add({'emoji': '💡', 'text': '가디건/자켓을 챙겨 온도 변화에 대비하세요'});
      }
    }

    return items;
  }

  Map<String, dynamic> _getMaskRecommendation() {
    final level = _getDustLevel();
    switch (level) {
      case 'good':
        return {
          'icon': Icons.sentiment_very_satisfied,
          'color': Colors.blue,
          'text': '마스크 불필요',
          'detail': '대기질이 좋습니다. 마스크 없이 외출하셔도 됩니다.',
        };
      case 'moderate':
        return {
          'icon': Icons.sentiment_satisfied,
          'color': Colors.green,
          'text': '일반 마스크 권장',
          'detail': '민감군(어린이, 노인, 호흡기 질환자)은 KF80 마스크를 권장합니다.',
        };
      case 'bad':
        return {
          'icon': Icons.sentiment_dissatisfied,
          'color': Colors.orange,
          'text': 'KF80 이상 마스크 착용',
          'detail': '외출 시 KF80 이상 마스크를 착용하세요. 장시간 외출은 자제해주세요.',
        };
      case 'veryBad':
        return {
          'icon': Icons.sentiment_very_dissatisfied,
          'color': Colors.red,
          'text': 'KF94 마스크 필수 착용',
          'detail': '외출을 자제하고, 불가피한 경우 KF94 마스크를 꼭 착용하세요.',
        };
      default:
        return {
          'icon': Icons.help,
          'color': Colors.grey,
          'text': '정보 없음',
          'detail': '',
        };
    }
  }

  Map<String, dynamic> _getUmbrellaRecommendation() {
    final condition = _getWeatherCondition();
    if (condition == 'rainy') {
      return {
        'icon': Icons.umbrella,
        'text': '우산 필수!',
        'detail': '비가 오고 있습니다. 우산을 꼭 챙기세요.${_precipitation != null && _precipitation! > 0 ? ' (강수량 ${_precipitation!.toStringAsFixed(1)}mm)' : ''}',
        'color': Colors.blue,
      };
    } else if (condition == 'snowy') {
      return {
        'icon': Icons.ac_unit,
        'text': '우산/방수 자켓 필요',
        'detail': '눈이 오고 있습니다. 우산이나 방수 아우터를 준비하세요.',
        'color': Colors.indigo,
      };
    } else if (condition == 'cloudy') {
      return {
        'icon': Icons.cloud,
        'text': '접이식 우산 추천',
        'detail': '흐린 날씨입니다. 혹시 모를 비에 대비해 접이식 우산을 챙기세요.',
        'color': Colors.grey,
      };
    }
    return {
      'icon': Icons.wb_sunny,
      'text': '우산 불필요',
      'detail': '맑은 날씨입니다.',
      'color': Colors.amber,
    };
  }

  List<String> _getTips() {
    if (_temperature == null) return [];
    List<String> tips = [];
    final temp = _temperature!;

    if (temp >= 25) {
      tips.add('자외선 차단제를 바르세요 (SPF 30 이상)');
      tips.add('수분 보충을 위해 물병을 챙기세요');
    }
    if (temp <= 5) {
      tips.add('레이어드 착장으로 실내외 온도차에 대비하세요');
      tips.add('핫팩을 준비하면 좋습니다');
    }
    if (_windSpeed != null && _windSpeed! > 10) {
      tips.add('바람이 강합니다 (${_windSpeed!.toStringAsFixed(1)}km/h). 방풍 소재의 아우터를 추천합니다');
    }
    final dustLevel = _getDustLevel();
    if (dustLevel == 'bad' || dustLevel == 'veryBad') {
      tips.add('가능하면 실내 활동을 권장합니다');
      tips.add('귀가 후 손 씻기와 세안을 꼭 해주세요');
    }
    if (_getWeatherCondition() == 'rainy') {
      tips.add('방수 신발이나 레인부츠를 추천합니다');
    }
    if (_tempRange >= 15) {
      tips.add('일교차가 매우 큽니다! 감기에 주의하세요');
    } else if (_tempRange >= 10) {
      tips.add('일교차가 큽니다. 겉옷을 꼭 챙기세요');
    }

    if (tips.isEmpty) tips.add('오늘도 좋은 하루 보내세요!');
    return tips;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘 뭐 입지?'),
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
              // 지역 선택
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '지역 선택',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // 광역시/도 선택
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              key: ValueKey('region_${_selectedRegion.name}'),
                              initialValue: _selectedRegion.name,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                labelText: '시/도',
                              ),
                              isExpanded: true,
                              items: koreanRegions
                                  .map((r) => DropdownMenuItem(value: r.name, child: Text(r.name)))
                                  .toList(),
                              onChanged: (name) {
                                if (name != null) {
                                  final region = koreanRegions.firstWhere((r) => r.name == name);
                                  setState(() {
                                    _selectedRegion = region;
                                    _selectedDistrict = region.districts[0];
                                  });
                                  _fetchWeather();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 시/군/구 선택
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              key: ValueKey('district_${_selectedRegion.name}_${_selectedDistrict.name}'),
                              initialValue: _selectedDistrict.name,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                labelText: '시/군/구',
                              ),
                              isExpanded: true,
                              items: _selectedRegion.districts
                                  .map((d) => DropdownMenuItem(value: d.name, child: Text(d.name)))
                                  .toList(),
                              onChanged: (name) {
                                if (name != null) {
                                  final district = _selectedRegion.districts
                                      .firstWhere((d) => d.name == name);
                                  setState(() => _selectedDistrict = district);
                                  _fetchWeather();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: (_isLoading || _isLocating) ? null : _autoDetectLocation,
                              icon: _isLocating
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.my_location, size: 18),
                              label: Text(_isLocating ? '위치 찾는 중...' : '현재 위치로 설정'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: _isLoading ? null : _fetchWeather,
                            tooltip: '새로고침',
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 에러 표시
              if (_error != null)
                Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_error!, style: TextStyle(color: Colors.red[700]))),
                      ],
                    ),
                  ),
                ),

              // 현재 날씨 정보
              if (_temperature != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_getWeatherIcon(), size: 48, color: _getWeatherColor()),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_temperature!.toStringAsFixed(1)}°C',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: _getTemperatureColor(),
                                  ),
                                ),
                                Text(
                                  _getWeatherDescription(),
                                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // 최저/최고 기온
                        if (_tempMin != null && _tempMax != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.arrow_downward, size: 16, color: Colors.blue[700]),
                                    const SizedBox(width: 4),
                                    Text(
                                      '최저 ${_tempMin!.toStringAsFixed(1)}°C',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: _getTemperatureColor(_tempMin),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.arrow_upward, size: 16, color: Colors.red[700]),
                                    const SizedBox(width: 4),
                                    Text(
                                      '최고 ${_tempMax!.toStringAsFixed(1)}°C',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: _getTemperatureColor(_tempMax),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _tempRange >= 10 ? Colors.orange : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '일교차 ${_tempRange.toStringAsFixed(1)}°C',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _tempRange >= 10 ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildWeatherInfoChip(Icons.water_drop, '습도', '$_humidity%'),
                            _buildWeatherInfoChip(Icons.air, '바람', '${_windSpeed?.toStringAsFixed(1)}km/h'),
                            if (_pm25 != null)
                              _buildWeatherInfoChip(
                                Icons.blur_on,
                                'PM2.5',
                                _getDustLevelText(),
                                color: _getDustColor(),
                              ),
                          ],
                        ),
                        if (_pm10 != null || _pm25 != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'PM2.5: ${_pm25?.toStringAsFixed(0) ?? '-'}㎍/㎥  |  PM10: ${_pm10?.toStringAsFixed(0) ?? '-'}㎍/㎥',
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 성별 + 스타일 선택
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('성별', style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'male', label: Text('남성'), icon: Icon(Icons.male)),
                            ButtonSegment(value: 'female', label: Text('여성'), icon: Icon(Icons.female)),
                          ],
                          selected: {_gender},
                          onSelectionChanged: (v) => setState(() => _gender = v.first),
                        ),
                        const SizedBox(height: 16),
                        const Text('옷 스타일', style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _styleOptions.entries.map((e) {
                            return ChoiceChip(
                              label: Text(e.value),
                              selected: _style == e.key,
                              onSelected: (selected) {
                                if (selected) setState(() => _style = e.key);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 오늘의 착장 미리보기 + 추천 착장 통합
                Builder(builder: (context) {
                  final outfitItems = _getOutfitRecommendation();
                  // 의류 항목만 필터 (빈줄, 경고, 팁 제외)
                  final clothingItems = outfitItems
                      .where((item) => item['text']!.isNotEmpty && item['emoji'] != '⚠️' && item['emoji'] != '💡')
                      .toList();
                  // 경고/팁 항목
                  final alertItems = outfitItems
                      .where((item) => item['emoji'] == '⚠️' || item['emoji'] == '💡')
                      .toList();
                  final hasAlerts = alertItems.isNotEmpty;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.checkroom, size: 24),
                              const SizedBox(width: 8),
                              Text('오늘의 추천 착장 (${_gender == 'male' ? '남성' : '여성'})',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getTemperatureColor(),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_temperature!.toStringAsFixed(1)}°C',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          // 텍스트 상세 목��
                          ...clothingItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  if (item['emoji']!.isNotEmpty)
                                    Text(item['emoji']!, style: const TextStyle(fontSize: 18))
                                  else
                                    Icon(Icons.checkroom, size: 18, color: Theme.of(context).colorScheme.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(item['text']!, style: const TextStyle(fontSize: 15)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // 일교차 경고
                          if (hasAlerts) ...[
                            const SizedBox(height: 8),
                            ...alertItems.map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  '${item['emoji']} ${item['text']}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: item['emoji'] == '⚠️' ? FontWeight.bold : FontWeight.normal,
                                    color: item['emoji'] == '⚠️' ? Colors.orange[800] : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),

                // 마스크 추천
                _buildMaskCard(),
                const SizedBox(height: 12),

                // 우산 추천
                _buildUmbrellaCard(),
                const SizedBox(height: 12),

                // 팁
                if (_getTips().isNotEmpty) _buildTipsCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherInfoChip(IconData icon, String label, String value, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color ?? Colors.grey[600]),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    );
  }

  Widget _buildMaskCard() {
    final mask = _getMaskRecommendation();
    return Card(
      color: (mask['color'] as Color).withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(mask['icon'] as IconData, color: mask['color'] as Color, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mask['text'] as String,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: mask['color'] as Color)),
                  const SizedBox(height: 4),
                  Text(mask['detail'] as String, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUmbrellaCard() {
    final umbrella = _getUmbrellaRecommendation();
    return Card(
      color: (umbrella['color'] as Color).withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(umbrella['icon'] as IconData, color: umbrella['color'] as Color, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(umbrella['text'] as String,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: umbrella['color'] as Color)),
                  const SizedBox(height: 4),
                  Text(umbrella['detail'] as String, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Card(
      color: Colors.amber[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tips_and_updates, color: Colors.amber),
                SizedBox(width: 8),
                Text('오늘의 팁', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ..._getTips().map((tip) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('  ', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 6),
                      Expanded(child: Text(tip, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
