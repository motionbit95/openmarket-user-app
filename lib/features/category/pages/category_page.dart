import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class CategoryPage extends ConsumerWidget {
  final String? categoryId;
  
  const CategoryPage({
    super.key,
    this.categoryId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryId != null ? '카테고리 상품' : '전체 카테고리'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('카테고리 페이지 (구현 예정)'),
            SizedBox(height: 200),
            Center(
              child: Text('카테고리 그리드와 상품 목록이 여기에 표시됩니다.'),
            ),
          ],
        ),
      ),
    );
  }
}