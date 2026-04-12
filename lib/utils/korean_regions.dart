class KoreanRegion {
  final String name;
  final List<KoreanDistrict> districts;
  const KoreanRegion(this.name, this.districts);
}

class KoreanDistrict {
  final String name;
  final double lat;
  final double lon;
  const KoreanDistrict(this.name, this.lat, this.lon);
}

const koreanRegions = [
  // 서울
  KoreanRegion('서울', [
    KoreanDistrict('강남구', 37.5172, 127.0473),
    KoreanDistrict('강동구', 37.5301, 127.1238),
    KoreanDistrict('강북구', 37.6396, 127.0255),
    KoreanDistrict('강서구', 37.5509, 126.8495),
    KoreanDistrict('관악구', 37.4784, 126.9516),
    KoreanDistrict('광진구', 37.5384, 127.0822),
    KoreanDistrict('구로구', 37.4954, 126.8874),
    KoreanDistrict('금천구', 37.4519, 126.8956),
    KoreanDistrict('노원구', 37.6542, 127.0568),
    KoreanDistrict('도봉구', 37.6688, 127.0471),
    KoreanDistrict('동대문구', 37.5744, 127.0395),
    KoreanDistrict('동작구', 37.5124, 126.9393),
    KoreanDistrict('마포구', 37.5663, 126.9014),
    KoreanDistrict('서대문구', 37.5791, 126.9368),
    KoreanDistrict('서초구', 37.4837, 127.0324),
    KoreanDistrict('성동구', 37.5633, 127.0371),
    KoreanDistrict('성북구', 37.5894, 127.0167),
    KoreanDistrict('송파구', 37.5145, 127.1050),
    KoreanDistrict('양천구', 37.5169, 126.8665),
    KoreanDistrict('영등포구', 37.5264, 126.8963),
    KoreanDistrict('용산구', 37.5326, 126.9901),
    KoreanDistrict('은평구', 37.6027, 126.9291),
    KoreanDistrict('종로구', 37.5735, 126.9790),
    KoreanDistrict('중구', 37.5641, 126.9979),
    KoreanDistrict('중랑구', 37.6066, 127.0927),
  ]),
  // 경기
  KoreanRegion('경기', [
    KoreanDistrict('수원시 장안구', 37.3040, 127.0095),
    KoreanDistrict('수원시 권선구', 37.2579, 126.9717),
    KoreanDistrict('수원시 팔달구', 37.2824, 127.0186),
    KoreanDistrict('수원시 영통구', 37.2596, 127.0466),
    KoreanDistrict('성남시 수정구', 37.4503, 127.1457),
    KoreanDistrict('성남시 중원구', 37.4313, 127.1378),
    KoreanDistrict('성남시 분당구', 37.3825, 127.1195),
    KoreanDistrict('고양시 덕양구', 37.6374, 126.8320),
    KoreanDistrict('고양시 일산동구', 37.6586, 126.7743),
    KoreanDistrict('고양시 일산서구', 37.6753, 126.7509),
    KoreanDistrict('용인시 처인구', 37.2341, 127.2018),
    KoreanDistrict('용인시 기흥구', 37.2799, 127.1150),
    KoreanDistrict('용인시 수지구', 37.3220, 127.0985),
    KoreanDistrict('부천시', 37.5034, 126.7660),
    KoreanDistrict('안산시 상록구', 37.3014, 126.8465),
    KoreanDistrict('안산시 단원구', 37.3180, 126.7962),
    KoreanDistrict('안양시 만안구', 37.3866, 126.9322),
    KoreanDistrict('안양시 동안구', 37.3929, 126.9513),
    KoreanDistrict('남양주시', 37.6360, 127.2163),
    KoreanDistrict('화성시', 37.1994, 126.8313),
    KoreanDistrict('평택시', 36.9908, 127.0856),
    KoreanDistrict('의정부시', 37.7381, 127.0337),
    KoreanDistrict('시흥시', 37.3800, 126.8029),
    KoreanDistrict('파주시', 37.7599, 126.7802),
    KoreanDistrict('김포시', 37.6153, 126.7156),
    KoreanDistrict('광명시', 37.4786, 126.8644),
    KoreanDistrict('하남시', 37.5393, 127.2148),
    KoreanDistrict('이천시', 37.2720, 127.4348),
    KoreanDistrict('양주시', 37.7853, 127.0456),
    KoreanDistrict('구리시', 37.5943, 127.1296),
    KoreanDistrict('오산시', 37.1498, 127.0698),
    KoreanDistrict('광주시', 37.4095, 127.2550),
    KoreanDistrict('군포시', 37.3614, 126.9352),
    KoreanDistrict('의왕시', 37.3449, 126.9685),
    KoreanDistrict('포천시', 37.8949, 127.2004),
    KoreanDistrict('여주시', 37.2984, 127.6365),
    KoreanDistrict('동두천시', 37.9035, 127.0605),
    KoreanDistrict('과천시', 37.4292, 126.9876),
  ]),
  // 인천
  KoreanRegion('인천', [
    KoreanDistrict('남동구', 37.4488, 126.7312),
    KoreanDistrict('부평구', 37.5075, 126.7217),
    KoreanDistrict('서구', 37.5449, 126.6760),
    KoreanDistrict('연수구', 37.4106, 126.6780),
    KoreanDistrict('계양구', 37.5373, 126.7373),
    KoreanDistrict('미추홀구', 37.4638, 126.6502),
    KoreanDistrict('중구', 37.4737, 126.6216),
    KoreanDistrict('강화군', 37.7468, 126.4878),
  ]),
  // 부산
  KoreanRegion('부산', [
    KoreanDistrict('해운대구', 35.1631, 129.1635),
    KoreanDistrict('부산진구', 35.1631, 129.0530),
    KoreanDistrict('동래구', 35.2049, 129.0840),
    KoreanDistrict('사하구', 35.1044, 129.0084),
    KoreanDistrict('남구', 35.1368, 129.0843),
    KoreanDistrict('북구', 35.1977, 128.9903),
    KoreanDistrict('금정구', 35.2431, 129.0914),
    KoreanDistrict('사상구', 35.1526, 128.9912),
    KoreanDistrict('기장군', 35.2445, 129.2222),
    KoreanDistrict('수영구', 35.1454, 129.1131),
  ]),
  // 대구
  KoreanRegion('대구', [
    KoreanDistrict('수성구', 35.8588, 128.6313),
    KoreanDistrict('달서구', 35.8283, 128.5328),
    KoreanDistrict('북구', 35.8858, 128.5828),
    KoreanDistrict('중구', 35.8694, 128.6064),
    KoreanDistrict('동구', 35.8862, 128.6355),
    KoreanDistrict('남구', 35.8460, 128.5972),
    KoreanDistrict('달성군', 35.7746, 128.4316),
  ]),
  // 광주
  KoreanRegion('광주', [
    KoreanDistrict('북구', 35.1743, 126.9120),
    KoreanDistrict('서구', 35.1528, 126.8894),
    KoreanDistrict('광산구', 35.1399, 126.7935),
    KoreanDistrict('남구', 35.1330, 126.9025),
    KoreanDistrict('동구', 35.1460, 126.9230),
  ]),
  // 대전
  KoreanRegion('대전', [
    KoreanDistrict('유성구', 36.3622, 127.3561),
    KoreanDistrict('서구', 36.3558, 127.3835),
    KoreanDistrict('중구', 36.3256, 127.4216),
    KoreanDistrict('동구', 36.3121, 127.4559),
    KoreanDistrict('대덕구', 36.3466, 127.4159),
  ]),
  // 울산
  KoreanRegion('울산', [
    KoreanDistrict('남구', 35.5443, 129.3302),
    KoreanDistrict('중구', 35.5696, 129.3327),
    KoreanDistrict('동구', 35.5051, 129.4161),
    KoreanDistrict('북구', 35.5837, 129.3612),
    KoreanDistrict('울주군', 35.5225, 129.2428),
  ]),
  // 세종
  KoreanRegion('세종', [
    KoreanDistrict('세종시', 36.4800, 127.2600),
  ]),
  // 강원
  KoreanRegion('강원', [
    KoreanDistrict('춘천시', 37.8813, 127.7298),
    KoreanDistrict('원주시', 37.3422, 127.9201),
    KoreanDistrict('강릉시', 37.7519, 128.8761),
    KoreanDistrict('속초시', 38.2070, 128.5918),
    KoreanDistrict('동해시', 37.5247, 129.1142),
    KoreanDistrict('태백시', 37.1641, 128.9856),
    KoreanDistrict('삼척시', 37.4500, 129.1651),
  ]),
  // 충북
  KoreanRegion('충북', [
    KoreanDistrict('청주시 상당구', 36.6360, 127.4617),
    KoreanDistrict('청주시 서원구', 36.6376, 127.4709),
    KoreanDistrict('청주시 흥덕구', 36.6439, 127.4321),
    KoreanDistrict('청주시 청원구', 36.6904, 127.4890),
    KoreanDistrict('충주시', 36.9910, 127.9259),
    KoreanDistrict('제천시', 37.1326, 128.1910),
    KoreanDistrict('음성군', 36.9400, 127.6914),
  ]),
  // 충남
  KoreanRegion('충남', [
    KoreanDistrict('천안시 동남구', 36.8109, 127.1688),
    KoreanDistrict('천안시 서북구', 36.8800, 127.1400),
    KoreanDistrict('아산시', 36.7898, 127.0018),
    KoreanDistrict('서산시', 36.7845, 126.4503),
    KoreanDistrict('당진시', 36.8896, 126.6293),
    KoreanDistrict('논산시', 36.1872, 127.0987),
    KoreanDistrict('공주시', 36.4466, 127.1190),
  ]),
  // 전북
  KoreanRegion('전북', [
    KoreanDistrict('전주시 완산구', 35.8129, 127.1200),
    KoreanDistrict('전주시 덕진구', 35.8425, 127.1220),
    KoreanDistrict('군산시', 35.9676, 126.7369),
    KoreanDistrict('익산시', 35.9483, 126.9577),
    KoreanDistrict('정읍시', 35.5699, 126.8568),
    KoreanDistrict('남원시', 35.4164, 127.3903),
  ]),
  // 전남
  KoreanRegion('전남', [
    KoreanDistrict('목포시', 34.8118, 126.3922),
    KoreanDistrict('여수시', 34.7604, 127.6622),
    KoreanDistrict('순천시', 34.9506, 127.4872),
    KoreanDistrict('광양시', 34.9407, 127.5859),
    KoreanDistrict('나주시', 35.0159, 126.7108),
  ]),
  // 경북
  KoreanRegion('경북', [
    KoreanDistrict('포항시 남구', 36.0087, 129.3593),
    KoreanDistrict('포항시 북구', 36.0419, 129.3653),
    KoreanDistrict('경주시', 35.8562, 129.2247),
    KoreanDistrict('구미시', 36.1196, 128.3442),
    KoreanDistrict('안동시', 36.5684, 128.7294),
    KoreanDistrict('영주시', 36.8057, 128.6240),
    KoreanDistrict('경산시', 35.8251, 128.7416),
  ]),
  // 경남
  KoreanRegion('경남', [
    KoreanDistrict('창원시 의창구', 35.2540, 128.6383),
    KoreanDistrict('창원시 성산구', 35.1990, 128.7000),
    KoreanDistrict('창원시 마산합포구', 35.1867, 128.5693),
    KoreanDistrict('창원시 마산회원구', 35.2206, 128.5820),
    KoreanDistrict('창원시 진해구', 35.1335, 128.7132),
    KoreanDistrict('김해시', 35.2285, 128.8893),
    KoreanDistrict('진주시', 35.1798, 128.1076),
    KoreanDistrict('거제시', 34.8806, 128.6211),
    KoreanDistrict('양산시', 35.3350, 129.0373),
    KoreanDistrict('통영시', 34.8544, 128.4332),
  ]),
  // 제주
  KoreanRegion('제주', [
    KoreanDistrict('제주시', 33.4996, 126.5312),
    KoreanDistrict('서귀포시', 33.2541, 126.5600),
  ]),
];
