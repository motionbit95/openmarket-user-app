import 'dart:convert';

class FAQ {
  final String id;
  final String category;
  final String question;
  final String answer;
  final int viewCount;
  final bool isPopular;
  final DateTime createdAt;
  final DateTime updatedAt;

  FAQ({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    this.viewCount = 0,
    this.isPopular = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FAQ.fromJson(Map<String, dynamic> json) {
    return FAQ(
      id: json['id']?.toString() ?? '',
      category: json['type']?.toString() ?? 'GENERAL',
      question: json['title']?.toString() ?? '',
      answer: json['content']?.toString() ?? '',
      viewCount: json['view_count'] ?? 0,
      isPopular: (json['view_count'] ?? 0) > 100, // Consider popular if more than 100 views
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': category,
      'title': question,
      'content': answer,
      'view_count': viewCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}

class FAQCategory {
  final String id;
  final String name;
  final int count;

  FAQCategory({
    required this.id,
    required this.name,
    this.count = 0,
  });

  factory FAQCategory.fromJson(Map<String, dynamic> json) {
    return FAQCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'count': count,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}