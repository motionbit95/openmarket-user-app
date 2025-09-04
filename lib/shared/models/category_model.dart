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

// 카테고리 데이터 정의 - 실제 백엔드와 일치
class CategoryData {
  static final List<Category> categories = [
    Category(
      id: 'FOOD',
      name: '식품',
      level: 0,
      iconName: 'restaurant',
      children: [
        Category(id: 'C-FOOD-FRUIT', name: '과일', parentId: 'FOOD', level: 1),
        Category(id: 'C-FOOD-FRESH-VEGETABLE', name: '신선채소', parentId: 'FOOD', level: 1),
        Category(id: 'C-FOOD-MEAT-EGG', name: '육류/계란류', parentId: 'FOOD', level: 1),
        Category(id: 'C-FOOD-SEAFOOD-DRIED', name: '수산물/건어물', parentId: 'FOOD', level: 1),
        Category(id: 'C-FOOD-POWDER-SEASONING-OIL', name: '양념/조미료/오일', parentId: 'FOOD', level: 1),
      ],
    ),
    Category(
      id: 'FASHION',
      name: '패션',
      level: 0,
      iconName: 'checkroom',
      children: [
        Category(id: 'C-FASHION-CLOTHING-WOMEN', name: '여성의류', parentId: 'FASHION', level: 1),
        Category(id: 'C-FASHION-CLOTHING-MEN', name: '남성의류', parentId: 'FASHION', level: 1),
        Category(id: 'C-FASHION-SHOES', name: '신발', parentId: 'FASHION', level: 1),
      ],
    ),
    Category(
      id: 'DIGITAL',
      name: '디지털',
      level: 0,
      iconName: 'smartphone',
      children: [
        Category(id: 'C-DIGITAL-PHONE', name: '휴대폰/태블릿', parentId: 'DIGITAL', level: 1),
      ],
    ),
    Category(
      id: 'HOME',
      name: '홈·리빙',
      level: 0,
      iconName: 'home',
      children: [
        Category(id: 'C-HOME-KITCHEN', name: '주방용품', parentId: 'HOME', level: 1),
      ],
    ),
    Category(
      id: 'BEAUTY',
      name: '뷰티',
      level: 0,
      iconName: 'face',
      children: [
        Category(id: 'C-BEAUTY-SKINCARE', name: '스킨케어', parentId: 'BEAUTY', level: 1),
        Category(id: 'C-BEAUTY-COSMETIC', name: '화장품', parentId: 'BEAUTY', level: 1),
      ],
    ),
    Category(
      id: 'SPORTS',
      name: '스포츠',
      level: 0,
      iconName: 'sports_soccer',
      children: [
        Category(id: 'C-SPORTS-FITNESS', name: '스포츠/피트니스', parentId: 'SPORTS', level: 1),
      ],
    ),
    Category(
      id: 'PET',
      name: '반려동물',
      level: 0,
      iconName: 'pets',
      children: [
        Category(id: 'C-PET-DOG', name: '강아지용품', parentId: 'PET', level: 1),
      ],
    ),
    Category(
      id: 'BOOK',
      name: '도서',
      level: 0,
      iconName: 'menu_book',
      children: [
        Category(id: 'C-BOOK-NOVEL', name: '소설', parentId: 'BOOK', level: 1),
      ],
    ),
  ];

  static List<Category> getMainCategories() {
    return categories.where((cat) => cat.level == 0).toList();
  }

  static List<Category> getSubCategories(String mainCategoryId) {
    final mainCategory = categories.firstWhere(
      (cat) => cat.id == mainCategoryId,
      orElse: () => Category(id: '', name: '', level: 0),
    );
    return mainCategory.children ?? [];
  }

  static Category? findCategoryById(String id) {
    // 메인 카테고리에서 찾기
    for (var cat in categories) {
      if (cat.id == id) return cat;
      // 서브 카테고리에서 찾기
      if (cat.children != null) {
        for (var subCat in cat.children!) {
          if (subCat.id == id) return subCat;
        }
      }
    }
    return null;
  }

  static String getCategoryName(String id) {
    final category = findCategoryById(id);
    return category?.name ?? id;
  }
}