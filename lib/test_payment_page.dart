import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/navigation/app_router.dart';

class TestPaymentPage extends StatelessWidget {
  const TestPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('결제 테스트'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '결제 실패 페이지 테스트',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            
            // 결제 실패 - 승인 거절
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.go('${AppRoutes.paymentFailure}?error=카드%20승인이%20거절되었습니다&reason=한도%20초과%20또는%20잔액%20부족');
                },
                child: const Text('결제 실패 테스트 (승인 거절)'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 결제 실패 - 네트워크 오류
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.go('${AppRoutes.paymentFailure}?error=네트워크%20오류가%20발생했습니다&reason=인터넷%20연결을%20확인해주세요');
                },
                child: const Text('결제 실패 테스트 (네트워크 오류)'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 결제 실패 - 일반 오류
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.go('${AppRoutes.paymentFailure}?error=결제%20처리%20중%20오류가%20발생했습니다&reason=');
                },
                child: const Text('결제 실패 테스트 (일반 오류)'),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // 홈으로 가기
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  context.go(AppRoutes.home);
                },
                child: const Text('홈으로 가기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}