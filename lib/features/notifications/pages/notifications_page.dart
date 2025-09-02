import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('알림'),
        actions: [
          TextButton(
            onPressed: () {
              // Mark all as read
            },
            child: const Text('모두 읽음'),
          ),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('알림 페이지 (구현 예정)'),
            SizedBox(height: 200),
            Center(
              child: Text('알림 목록이 여기에 표시됩니다.'),
            ),
          ],
        ),
      ),
    );
  }
}