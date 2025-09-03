import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable()
class Category {
  final String id;
  final String name;
  final String? parentId;
  final int level; // 0: 최상위, 1: 중간, 2: 하위
  final String? iconName;
  final int? sortOrder;
  final List<Category>? children;

  Category({
    required this.id,
    required this.name,
    this.parentId,
    required this.level,
    this.iconName,
    this.sortOrder,
    this.children,
  });

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

// 카테고리 데이터 정의
class CategoryData {
  static final List<Category> categories = [
    Category(
      id: '01',
      name: '식품',
      level: 0,
      iconName: 'restaurant',
      children: [
        Category(id: '0101', name: '과일', parentId: '01', level: 1),
        Category(id: '0102', name: '채소', parentId: '01', level: 1),
        Category(id: '0103', name: '육류/계란류', parentId: '01', level: 1),
        Category(id: '0104', name: '수산물/건어물', parentId: '01', level: 1),
        Category(id: '0105', name: '우유/유제품', parentId: '01', level: 1),
        Category(id: '0106', name: '김치/반찬/델리', parentId: '01', level: 1),
        Category(id: '0107', name: '쌀/잡곡/견과', parentId: '01', level: 1),
        Category(id: '0108', name: '생수/음료/원두/차', parentId: '01', level: 1),
        Category(id: '0109', name: '면류/통조림', parentId: '01', level: 1),
        Category(id: '0110', name: '양념/오일', parentId: '01', level: 1),
        Category(id: '0111', name: '과자/간식', parentId: '01', level: 1),
        Category(id: '0112', name: '베이커리/잼', parentId: '01', level: 1),
        Category(id: '0113', name: '친환경/유기농', parentId: '01', level: 1),
        Category(id: '0114', name: '건강식품', parentId: '01', level: 1),
      ],
    ),
    Category(
      id: '02',
      name: '유아',
      level: 0,
      iconName: 'child_care',
      children: [
        Category(id: '0201', name: '기저귀/물티슈', parentId: '02', level: 1),
        Category(id: '0202', name: '분유/이유식', parentId: '02', level: 1),
        Category(id: '0203', name: '목욕/구강/스킨케어', parentId: '02', level: 1),
        Category(id: '0204', name: '임신/출산/수유용품', parentId: '02', level: 1),
        Category(id: '0205', name: '유아동 의류/잡화', parentId: '02', level: 1),
        Category(id: '0206', name: '완구/교육완구', parentId: '02', level: 1),
        Category(id: '0207', name: '유모차/카시트', parentId: '02', level: 1),
        Category(id: '0208', name: '침구/가구', parentId: '02', level: 1),
        Category(id: '0209', name: '이유용품/유아식기', parentId: '02', level: 1),
        Category(id: '0210', name: '건강용품', parentId: '02', level: 1),
        Category(id: '0211', name: '안전용품', parentId: '02', level: 1),
      ],
    ),
    Category(
      id: '03',
      name: '주방용품',
      level: 0,
      iconName: 'kitchen',
      children: [
        Category(id: '0301', name: '냄비/�팬', parentId: '03', level: 1),
        Category(id: '0302', name: '주방소형가전', parentId: '03', level: 1),
        Category(id: '0303', name: '식기/용기', parentId: '03', level: 1),
        Category(id: '0304', name: '조리도구', parentId: '03', level: 1),
        Category(id: '0305', name: '컵/물병/보온보냉', parentId: '03', level: 1),
        Category(id: '0306', name: '수저/커트러리', parentId: '03', level: 1),
        Category(id: '0307', name: '주방수납/정리', parentId: '03', level: 1),
        Category(id: '0308', name: '주방청소', parentId: '03', level: 1),
        Category(id: '0309', name: '일회용품', parentId: '03', level: 1),
        Category(id: '0310', name: '제과/제빵용품', parentId: '03', level: 1),
      ],
    ),
    Category(
      id: '04',
      name: '패션/의류/잡화',
      level: 0,
      iconName: 'checkroom',
      children: [
        Category(id: '0401', name: '여성의류', parentId: '04', level: 1),
        Category(id: '0402', name: '남성의류', parentId: '04', level: 1),
        Category(id: '0403', name: '신발', parentId: '04', level: 1),
        Category(id: '0404', name: '가방/잡화', parentId: '04', level: 1),
        Category(id: '0405', name: '시계/쥬얼리', parentId: '04', level: 1),
        Category(id: '0406', name: '속옷', parentId: '04', level: 1),
        Category(id: '0407', name: '안경/선글라스', parentId: '04', level: 1),
        Category(id: '0408', name: '모자/헤어액세서리', parentId: '04', level: 1),
        Category(id: '0409', name: '양말/스타킹', parentId: '04', level: 1),
        Category(id: '0410', name: '벨트/넥타이', parentId: '04', level: 1),
      ],
    ),
    Category(
      id: '05',
      name: '생활',
      level: 0,
      iconName: 'home',
      children: [
        Category(id: '0501', name: '화장지/휴지', parentId: '05', level: 1),
        Category(id: '0502', name: '세제/유연제', parentId: '05', level: 1),
        Category(id: '0503', name: '청소/욕실/주방세제', parentId: '05', level: 1),
        Category(id: '0504', name: '생활잡화', parentId: '05', level: 1),
        Category(id: '0505', name: '수납/정리', parentId: '05', level: 1),
        Category(id: '0506', name: '생활가전', parentId: '05', level: 1),
        Category(id: '0507', name: '공구/철물', parentId: '05', level: 1),
        Category(id: '0508', name: '사무용품', parentId: '05', level: 1),
        Category(id: '0509', name: '세차용품', parentId: '05', level: 1),
        Category(id: '0510', name: '원예/가드닝', parentId: '05', level: 1),
        Category(id: '0511', name: '살충/방역', parentId: '05', level: 1),
      ],
    ),
    Category(
      id: '06',
      name: '뷰티',
      level: 0,
      iconName: 'spa',
      children: [
        Category(id: '0601', name: '기초화장품', parentId: '06', level: 1),
        Category(id: '0602', name: '색조화장품', parentId: '06', level: 1),
        Category(id: '0603', name: '클렌징', parentId: '06', level: 1),
        Category(id: '0604', name: '마스크/팩', parentId: '06', level: 1),
        Category(id: '0605', name: '선케어', parentId: '06', level: 1),
        Category(id: '0606', name: '네일케어', parentId: '06', level: 1),
        Category(id: '0607', name: '향수', parentId: '06', level: 1),
        Category(id: '0608', name: '헤어케어', parentId: '06', level: 1),
        Category(id: '0609', name: '바디케어', parentId: '06', level: 1),
        Category(id: '0610', name: '미용소품', parentId: '06', level: 1),
        Category(id: '0611', name: '구강케어', parentId: '06', level: 1),
        Category(id: '0612', name: '면도용품', parentId: '06', level: 1),
      ],
    ),
    Category(
      id: '07',
      name: '건강',
      level: 0,
      iconName: 'medical_services',
      children: [
        Category(id: '0701', name: '비타민/영양제', parentId: '07', level: 1),
        Category(id: '0702', name: '다이어트/이너뷰티', parentId: '07', level: 1),
        Category(id: '0703', name: '건강관리용품', parentId: '07', level: 1),
        Category(id: '0704', name: '의료기기', parentId: '07', level: 1),
        Category(id: '0705', name: '성인용품', parentId: '07', level: 1),
      ],
    ),
    Category(
      id: '08',
      name: '반려용품',
      level: 0,
      iconName: 'pets',
      children: [
        Category(id: '0801', name: '강아지용품', parentId: '08', level: 1),
        Category(id: '0802', name: '고양이용품', parentId: '08', level: 1),
        Category(id: '0803', name: '기타 반려동물용품', parentId: '08', level: 1),
        Category(id: '0804', name: '반려식물', parentId: '08', level: 1),
      ],
    ),
    Category(
      id: '09',
      name: '리빙',
      level: 0,
      iconName: 'living',
      children: [
        Category(id: '0901', name: '침구', parentId: '09', level: 1),
        Category(id: '0902', name: '가구', parentId: '09', level: 1),
        Category(id: '0903', name: '조명', parentId: '09', level: 1),
        Category(id: '0904', name: '홈데코', parentId: '09', level: 1),
        Category(id: '0905', name: '커튼/블라인드', parentId: '09', level: 1),
        Category(id: '0906', name: '러그/카펫', parentId: '09', level: 1),
        Category(id: '0907', name: '방향/디퓨저', parentId: '09', level: 1),
        Category(id: '0908', name: '욕실용품', parentId: '09', level: 1),
        Category(id: '0909', name: '생활/욕실가전', parentId: '09', level: 1),
      ],
    ),
    Category(
      id: '10',
      name: '스포츠/레저',
      level: 0,
      iconName: 'sports',
      children: [
        Category(id: '1001', name: '헬스/요가/필라테스', parentId: '10', level: 1),
        Category(id: '1002', name: '홈트레이닝', parentId: '10', level: 1),
        Category(id: '1003', name: '수영/수상스포츠', parentId: '10', level: 1),
        Category(id: '1004', name: '골프', parentId: '10', level: 1),
        Category(id: '1005', name: '등산/아웃도어', parentId: '10', level: 1),
        Category(id: '1006', name: '자전거/보드/롤러', parentId: '10', level: 1),
        Category(id: '1007', name: '구기/라켓스포츠', parentId: '10', level: 1),
        Category(id: '1008', name: '낚시', parentId: '10', level: 1),
        Category(id: '1009', name: '캠핑/차박', parentId: '10', level: 1),
        Category(id: '1010', name: '스포츠의류/용품', parentId: '10', level: 1),
      ],
    ),
    Category(
      id: '11',
      name: '전자기기',
      level: 0,
      iconName: 'devices',
      children: [
        Category(id: '1101', name: '휴대폰/스마트폰', parentId: '11', level: 1),
        Category(id: '1102', name: '휴대폰액세서리', parentId: '11', level: 1),
        Category(id: '1103', name: '태블릿/e-book', parentId: '11', level: 1),
        Category(id: '1104', name: '노트북/PC', parentId: '11', level: 1),
        Category(id: '1105', name: 'PC주변기기', parentId: '11', level: 1),
        Category(id: '1106', name: 'TV/프로젝터', parentId: '11', level: 1),
        Category(id: '1107', name: '오디오', parentId: '11', level: 1),
        Category(id: '1108', name: '카메라/캠코더', parentId: '11', level: 1),
        Category(id: '1109', name: '게임', parentId: '11', level: 1),
        Category(id: '1110', name: '웨어러블', parentId: '11', level: 1),
        Category(id: '1111', name: '전자/전기용품', parentId: '11', level: 1),
      ],
    ),
    Category(
      id: '12',
      name: '자동차용품',
      level: 0,
      iconName: 'directions_car',
      children: [
        Category(id: '1201', name: '자동차인테리어', parentId: '12', level: 1),
        Category(id: '1202', name: '자동차익스테리어', parentId: '12', level: 1),
        Category(id: '1203', name: '자동차전자용품', parentId: '12', level: 1),
        Category(id: '1204', name: '타이어/휠', parentId: '12', level: 1),
        Category(id: '1205', name: '자동차부품', parentId: '12', level: 1),
        Category(id: '1206', name: '오토바이용품', parentId: '12', level: 1),
      ],
    ),
    Category(
      id: '13',
      name: '악기',
      level: 0,
      iconName: 'music_note',
      children: [
        Category(id: '1301', name: '건반악기', parentId: '13', level: 1),
        Category(id: '1302', name: '관악기', parentId: '13', level: 1),
        Category(id: '1303', name: '현악기', parentId: '13', level: 1),
        Category(id: '1304', name: '타악기', parentId: '13', level: 1),
        Category(id: '1305', name: '음향장비', parentId: '13', level: 1),
        Category(id: '1306', name: '악기용품', parentId: '13', level: 1),
      ],
    ),
    Category(
      id: '14',
      name: '서적',
      level: 0,
      iconName: 'menu_book',
      children: [
        Category(id: '1401', name: '소설/에세이', parentId: '14', level: 1),
        Category(id: '1402', name: '경제/경영', parentId: '14', level: 1),
        Category(id: '1403', name: '자기계발', parentId: '14', level: 1),
        Category(id: '1404', name: '인문/사회', parentId: '14', level: 1),
        Category(id: '1405', name: '역사/문화', parentId: '14', level: 1),
        Category(id: '1406', name: '종교/철학', parentId: '14', level: 1),
        Category(id: '1407', name: '과학/기술', parentId: '14', level: 1),
        Category(id: '1408', name: '컴퓨터/IT', parentId: '14', level: 1),
        Category(id: '1409', name: '예술/대중문화', parentId: '14', level: 1),
        Category(id: '1410', name: '여행/지도', parentId: '14', level: 1),
        Category(id: '1411', name: '건강/의학', parentId: '14', level: 1),
        Category(id: '1412', name: '가정/요리/뷰티', parentId: '14', level: 1),
        Category(id: '1413', name: '가족/어린이', parentId: '14', level: 1),
        Category(id: '1414', name: '청소년', parentId: '14', level: 1),
        Category(id: '1415', name: '학습/교육/참고서', parentId: '14', level: 1),
        Category(id: '1416', name: '잡지', parentId: '14', level: 1),
        Category(id: '1417', name: '만화', parentId: '14', level: 1),
      ],
    ),
  ];

  // 메인 카테고리 가져오기
  static List<Category> getMainCategories() {
    return categories.where((category) => category.level == 0).toList();
  }

  // 특정 메인 카테고리의 서브 카테고리 가져오기
  static List<Category> getSubCategories(String mainCategoryId) {
    return categories.firstWhere((cat) => cat.id == mainCategoryId).children ?? [];
  }

  // 카테고리 ID로 카테고리 찾기
  static Category? findCategoryById(String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) return category;
      if (category.children != null) {
        for (final subCategory in category.children!) {
          if (subCategory.id == categoryId) return subCategory;
        }
      }
    }
    return null;
  }

  // 카테고리 아이콘 매핑
  static String getIconName(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return 'restaurant';
      case 'child_care':
        return 'child_care';
      case 'kitchen':
        return 'kitchen';
      case 'checkroom':
        return 'checkroom';
      case 'home':
        return 'home';
      case 'spa':
        return 'spa';
      case 'medical_services':
        return 'medical_services';
      case 'pets':
        return 'pets';
      case 'living':
        return 'living';
      case 'sports':
        return 'sports_soccer';
      case 'devices':
        return 'devices';
      case 'directions_car':
        return 'directions_car';
      case 'music_note':
        return 'music_note';
      case 'menu_book':
        return 'menu_book';
      default:
        return 'category';
    }
  }
}