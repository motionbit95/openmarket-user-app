import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable()
class Category {
  final String code;
  final String name;
  final String? parentCode;
  final List<Category>? children;

  Category({
    required this.code,
    required this.name,
    this.parentCode,
    this.children,
  });

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

class CategoryData {
  static final List<Category> categories = [
    Category(
      code: 'C-FOOD',
      name: '식품',
      children: [
        Category(
          code: 'C-FOOD-SEAFOOD-DRIED',
          name: '수산물/건어물',
          parentCode: 'C-FOOD',
        ),
        Category(
          code: 'C-FOOD-POWDER-SEASONING-OIL',
          name: '가루/조미료/오일',
          parentCode: 'C-FOOD',
        ),
        Category(code: 'C-FOOD-MEAT-EGG', name: '축산/계란', parentCode: 'C-FOOD'),
        Category(
          code: 'C-FOOD-NOODLE-CANNED-PROCESSED',
          name: '면/통조림/가공식품',
          parentCode: 'C-FOOD',
        ),
        Category(code: 'C-FOOD-RICE-GRAIN', name: '쌀/잡곡', parentCode: 'C-FOOD'),
        Category(
          code: 'C-FOOD-COFFEE-TEA',
          name: '커피/원두/차',
          parentCode: 'C-FOOD',
        ),
        Category(code: 'C-FOOD-FRUIT', name: '과일', parentCode: 'C-FOOD'),
        Category(
          code: 'C-FOOD-DAIRY-ICECREAM',
          name: '유제품/아이스크림',
          parentCode: 'C-FOOD',
        ),
        Category(
          code: 'C-FOOD-SAUCE-DRESSING-VINEGAR',
          name: '장/소스/드레싱/식초',
          parentCode: 'C-FOOD',
        ),
        Category(
          code: 'C-FOOD-REFRIGERATED-FROZEN',
          name: '냉장/냉동식품',
          parentCode: 'C-FOOD',
        ),
        Category(
          code: 'C-FOOD-SNACK-CHOCOLATE-CEREAL',
          name: '과자/초콜릿/시리얼',
          parentCode: 'C-FOOD',
        ),
        Category(
          code: 'C-FOOD-WATER-DRINK',
          name: '생수/음료',
          parentCode: 'C-FOOD',
        ),
        Category(code: 'C-FOOD-VEGETABLE', name: '채소', parentCode: 'C-FOOD'),
        Category(
          code: 'C-FOOD-SIDE-READY',
          name: '반찬/간편식',
          parentCode: 'C-FOOD',
        ),
      ],
    ),
    Category(
      code: 'C-KIDS',
      name: '유아',
      children: [
        Category(code: 'C-KIDS-BEDDING', name: '유아동 침구', parentCode: 'C-KIDS'),
        Category(code: 'C-KIDS-TOY-EDU', name: '완구/교구', parentCode: 'C-KIDS'),
        Category(
          code: 'C-KIDS-MOM-PRENATAL',
          name: '임부/태교용품',
          parentCode: 'C-KIDS',
        ),
      ],
    ),
    Category(
      code: 'C-KITCHEN',
      name: '주방용품',
      children: [
        Category(
          code: 'C-KITCHEN-GOODS',
          name: '주방잡화',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-DISPOSABLE',
          name: '일회용품/종이컵',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-APPLIANCE',
          name: '주방가전',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-POT-PAN',
          name: '냄비/프라이팬',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-KNIFE-BOARD',
          name: '칼/도마',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-COOKING-TOOLS',
          name: '주방조리도구',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-DISH-SET',
          name: '그릇/홈세트',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-CUTLERY',
          name: '수저/커트러리',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-STORAGE',
          name: '주방수납/정리',
          parentCode: 'C-KITCHEN',
        ),
        Category(
          code: 'C-KITCHEN-CONTAINER-LUNCHBOX',
          name: '밀폐저장/도시락',
          parentCode: 'C-KITCHEN',
        ),
      ],
    ),
    Category(
      code: 'C-FASHION',
      name: '패션/의류/잡화',
      children: [
        Category(code: 'C-FASHION-PANTS', name: '바지', parentCode: 'C-FASHION'),
        Category(code: 'C-FASHION-SKIRT', name: '스커트', parentCode: 'C-FASHION'),
        Category(code: 'C-FASHION-DRESS', name: '원피스', parentCode: 'C-FASHION'),
        Category(code: 'C-FASHION-TOP', name: '상의', parentCode: 'C-FASHION'),
        Category(
          code: 'C-FASHION-SOCKS-STOCKINGS',
          name: '양말/스타킹',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-TRAINING',
          name: '트레이닝복',
          parentCode: 'C-FASHION',
        ),
        Category(code: 'C-FASHION-SET', name: '세트', parentCode: 'C-FASHION'),
        Category(
          code: 'C-FASHION-UNDERWEAR',
          name: '언더웨어',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-SHOES',
          name: '구두/신발',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-HAIR-ACCESSORY',
          name: '헤어액세서리',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-BAG-WALLET',
          name: '가방/지갑',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-ACCESSORY',
          name: '패션잡화',
          parentCode: 'C-FASHION',
        ),
        Category(
          code: 'C-FASHION-JEWELRY',
          name: '주얼리/시계',
          parentCode: 'C-FASHION',
        ),
        Category(code: 'C-FASHION-ETC', name: '잡화', parentCode: 'C-FASHION'),
      ],
    ),
    Category(
      code: 'C-LIFE',
      name: '생활',
      children: [
        Category(
          code: 'C-LIFE-CLEANING-KITCHEN-DETERGENT',
          name: '청소/주방세제',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-DEODORANT-FRAGRANCE',
          name: '탈취/방향',
          parentCode: 'C-LIFE',
        ),
        Category(code: 'C-LIFE-INSECTICIDE', name: '살충제', parentCode: 'C-LIFE'),
        Category(
          code: 'C-LIFE-LAUNDRY-CLEANING',
          name: '세탁/청소용품',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-LAUNDRY-DETERGENT',
          name: '세탁/세제',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-ORAL-SHAVE',
          name: '구강/면도',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-MEDICAL-DEVICE',
          name: '건강/의료용품',
          parentCode: 'C-LIFE',
        ),
        Category(code: 'C-LIFE-BATH', name: '욕실용품', parentCode: 'C-LIFE'),
        Category(
          code: 'C-LIFE-TISSUE-WET',
          name: '화장지/물티슈',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-SANITARY-ADULT-DIAPER',
          name: '생리대/성인기저귀',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-STORAGE-ORGANIZE',
          name: '수납/정리',
          parentCode: 'C-LIFE',
        ),
        Category(
          code: 'C-LIFE-GENERAL-GOODS',
          name: '생활잡화',
          parentCode: 'C-LIFE',
        ),
      ],
    ),
    Category(
      code: 'C-BEAUTY',
      name: '뷰티',
      children: [
        Category(code: 'C-BEAUTY-MAKEUP', name: '메이크업', parentCode: 'C-BEAUTY'),
        Category(code: 'C-BEAUTY-TOOLS', name: '뷰티소품', parentCode: 'C-BEAUTY'),
        Category(
          code: 'C-BEAUTY-SKINCARE',
          name: '스킨케어',
          parentCode: 'C-BEAUTY',
        ),
        Category(code: 'C-BEAUTY-NAIL', name: '네일', parentCode: 'C-BEAUTY'),
        Category(
          code: 'C-BEAUTY-CLEANSING',
          name: '클렌징',
          parentCode: 'C-BEAUTY',
        ),
        Category(code: 'C-BEAUTY-HAIR', name: '헤어', parentCode: 'C-BEAUTY'),
        Category(code: 'C-BEAUTY-BODY', name: '바디', parentCode: 'C-BEAUTY'),
      ],
    ),
    Category(
      code: 'C-HEALTH',
      name: '건강',
      children: [
        Category(
          code: 'C-HEALTH-FUNCTIONAL-FOOD',
          name: '건강기능식품',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-DIET-INNER-BEAUTY',
          name: '다이어트/이너뷰티',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-VITAMIN-MINERAL',
          name: '비타민/미네랄',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-SUPPLEMENT',
          name: '영양제',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-GINSENG',
          name: '홍삼/인삼',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-JUICE-DRINK',
          name: '건강즙/음료',
          parentCode: 'C-HEALTH',
        ),
        Category(
          code: 'C-HEALTH-POWDER-PILL',
          name: '건강분말/건강환',
          parentCode: 'C-HEALTH',
        ),
      ],
    ),
    Category(
      code: 'C-PET',
      name: '반려용품',
      children: [
        Category(code: 'C-PET-DOG', name: '강아지', parentCode: 'C-PET'),
        Category(code: 'C-PET-CAT', name: '고양이', parentCode: 'C-PET'),
        Category(code: 'C-PET-FISH', name: '관상어 용품', parentCode: 'C-PET'),
      ],
    ),
    Category(
      code: 'C-LIVING',
      name: '리빙',
      children: [
        Category(
          code: 'C-LIVING-BEDDING',
          name: '침구/커튼',
          parentCode: 'C-LIVING',
        ),
        Category(
          code: 'C-LIVING-CARPET-CUSHION-SLIPPER',
          name: '카페트/쿠션/거실화',
          parentCode: 'C-LIVING',
        ),
        Category(
          code: 'C-LIVING-FURNITURE',
          name: '가구',
          parentCode: 'C-LIVING',
        ),
        Category(
          code: 'C-LIVING-LIGHTING-STAND',
          name: '조명/스탠드',
          parentCode: 'C-LIVING',
        ),
        Category(
          code: 'C-LIVING-HOMEDECO',
          name: '홈데코',
          parentCode: 'C-LIVING',
        ),
        Category(
          code: 'C-LIVING-SELF-INTERIOR',
          name: '셀프인테리어',
          parentCode: 'C-LIVING',
        ),
      ],
    ),
    Category(
      code: 'C-SPORTS',
      name: '스포츠/레저',
      children: [
        Category(
          code: 'C-SPORTS-CAMPING',
          name: '캠핑용품',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-FISHING',
          name: '낚시용품',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-HEALTH-YOGA-DANCE',
          name: '헬스/요가/댄스',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-RACKET',
          name: '라켓스포츠',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-BIKE-KICKBOARD',
          name: '자전거/킥보드',
          parentCode: 'C-SPORTS',
        ),
        Category(code: 'C-SPORTS-GOLF', name: '골프', parentCode: 'C-SPORTS'),
        Category(code: 'C-SPORTS-ETC', name: '스포츠잡화', parentCode: 'C-SPORTS'),
        Category(
          code: 'C-SPORTS-WOMEN-WEAR',
          name: '여성스포츠의류',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-MEN-WEAR',
          name: '남성스포츠의류',
          parentCode: 'C-SPORTS',
        ),
        Category(
          code: 'C-SPORTS-KIDS-WEAR',
          name: '유아스포츠의류',
          parentCode: 'C-SPORTS',
        ),
      ],
    ),
    Category(
      code: 'C-ELECTRONICS',
      name: '전자기기',
      children: [
        Category(
          code: 'C-ELECTRONICS-MOBILE',
          name: '휴대폰/태블릿',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-REFRIGERATOR',
          name: '냉장고',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-WASHER',
          name: '세탁기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-DISHWASHER',
          name: '식기세척기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-MICROWAVE',
          name: '전자레인지',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-VACUUM',
          name: '청소기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-TV-VIDEO',
          name: 'TV/영상가전',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-SEASONAL',
          name: '계절가전',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-PC',
          name: '컴퓨터/노트북',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-PRINTER',
          name: '프린터/복합기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-PC-ACCESSORY',
          name: 'PC주변기기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-CAMERA',
          name: '카메라/캠코더',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-SMALL',
          name: '소형전자',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-AUDIO',
          name: '음향기기',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-MOBILE-ACCESSORY',
          name: '휴대폰액세서리',
          parentCode: 'C-ELECTRONICS',
        ),
        Category(
          code: 'C-ELECTRONICS-NAVIGATION',
          name: '네비게이션',
          parentCode: 'C-ELECTRONICS',
        ),
      ],
    ),
    Category(
      code: 'C-AUTO',
      name: '자동차용품',
      children: [
        Category(
          code: 'C-AUTO-CLEANING-CARE',
          name: '세차/관리용품',
          parentCode: 'C-AUTO',
        ),
        Category(code: 'C-AUTO-INTERIOR', name: '차량내부용품', parentCode: 'C-AUTO'),
        Category(code: 'C-AUTO-EXTERIOR', name: '차량외부용품', parentCode: 'C-AUTO'),
        Category(
          code: 'C-AUTO-ELECTRONICS',
          name: '차량용전자기기',
          parentCode: 'C-AUTO',
        ),
        Category(code: 'C-AUTO-SAFETY', name: '안전/보호용품', parentCode: 'C-AUTO'),
        Category(code: 'C-AUTO-ETC', name: '기타 자동차용품', parentCode: 'C-AUTO'),
      ],
    ),
    Category(
      code: 'C-INSTRUMENT',
      name: '악기',
      children: [
        Category(
          code: 'C-INSTRUMENT-GUITAR-BASS',
          name: '기타/베이스',
          parentCode: 'C-INSTRUMENT',
        ),
        Category(
          code: 'C-INSTRUMENT-PIANO-KEYBOARD',
          name: '피아노/키보드',
          parentCode: 'C-INSTRUMENT',
        ),
        Category(
          code: 'C-INSTRUMENT-DRUM-PERCUSSION',
          name: '드럼/타악기',
          parentCode: 'C-INSTRUMENT',
        ),
        Category(
          code: 'C-INSTRUMENT-WIND-STRING',
          name: '관악기/현악기',
          parentCode: 'C-INSTRUMENT',
        ),
        Category(
          code: 'C-INSTRUMENT-AUDIO-ACCESSORY',
          name: '음향장비/악세서리',
          parentCode: 'C-INSTRUMENT',
        ),
        Category(
          code: 'C-INSTRUMENT-ETC',
          name: '기타 악기',
          parentCode: 'C-INSTRUMENT',
        ),
      ],
    ),
    Category(
      code: 'C-BOOK',
      name: '서적',
      children: [
        Category(
          code: 'C-BOOK-NOVEL-ESSAY',
          name: '소설/에세이',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-KIDS-YOUTH',
          name: '아동/청소년',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-ECONOMY-BUSINESS',
          name: '경제/경영',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-SELF-IMPROVEMENT',
          name: '자기계발',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-HUMANITIES-SOCIETY-HISTORY',
          name: '인문/사회/역사',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-SCIENCE-IT',
          name: '과학/IT',
          parentCode: 'C-BOOK',
        ),
        Category(
          code: 'C-BOOK-ART-CULTURE',
          name: '예술/대중문화',
          parentCode: 'C-BOOK',
        ),
        Category(code: 'C-BOOK-ETC', name: '기타 서적', parentCode: 'C-BOOK'),
      ],
    ),
  ];

  static List<Category> getMainCategories() => categories;

  static List<Category> getSubCategories(String mainCategoryCode) {
    final mainCategory = categories.firstWhere(
      (cat) => cat.code == mainCategoryCode,
      orElse: () => Category(code: '', name: ''),
    );
    return mainCategory.children ?? [];
  }

  static Category? findCategoryByCode(String code) {
    for (final cat in categories) {
      if (cat.code == code) return cat;
      if (cat.children != null) {
        for (final subCat in cat.children!) {
          if (subCat.code == code) return subCat;
        }
      }
    }
    return null;
  }

  static String getCategoryName(String code) {
    final category = findCategoryByCode(code);
    return category?.name ?? code;
  }
}
