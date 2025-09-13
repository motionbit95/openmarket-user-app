import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:openmarket_user_app/main.dart' as app;

/// PG사 심사를 위한 통합 테스트
/// 실제 앱 환경에서 전체 결제 플로우를 테스트합니다.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('PG사 심사용 결제 플로우 통합 테스트', () {
    
    testWidgets('전체 결제 플로우 시나리오 테스트', (WidgetTester tester) async {
      // 앱 시작
      app.main();
      await tester.pumpAndSettle();

      // 1단계: 로그인
      await _performLogin(tester);
      
      // 2단계: 상품 검색 및 선택
      await _selectProduct(tester);
      
      // 3단계: 상품 상세 확인
      await _viewProductDetail(tester);
      
      // 4단계: 장바구니 추가
      await _addToCart(tester);
      
      // 5단계: 장바구니에서 주문
      await _proceedFromCart(tester);
      
      // 6단계: 주문 확인 및 배송지 입력
      await _confirmOrder(tester);
      
      // 7단계: 결제 수단 선택
      await _selectPaymentMethod(tester);
      
      // 8단계: 결제 처리
      await _processPayment(tester);
      
      // 9단계: 결제 완료 확인
      await _verifyPaymentSuccess(tester);
      
      // 결과 스크린샷 저장
      await tester.binding.takeScreenshot('payment_success');
    });

    testWidgets('바로 구매 플로우 테스트', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 로그인
      await _performLogin(tester);
      
      // 상품 선택
      await _selectProduct(tester);
      
      // 바로 구매 버튼 클릭
      await _performDirectPurchase(tester);
      
      // 주문 확인
      await _confirmOrder(tester);
      
      // 결제 완료
      await _selectPaymentMethod(tester);
      await _processPayment(tester);
      await _verifyPaymentSuccess(tester);
    });

    testWidgets('결제 실패 시나리오 테스트', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await _performLogin(tester);
      await _selectProduct(tester);
      await _addToCart(tester);
      await _proceedFromCart(tester);
      await _confirmOrder(tester);
      await _selectPaymentMethod(tester);
      
      // 의도적으로 결제 실패 시뮬레이션
      await _processFailedPayment(tester);
      
      // 실패 페이지 확인
      await _verifyPaymentFailure(tester);
    });

    testWidgets('반응형 디자인 테스트', (WidgetTester tester) async {
      // 모바일 화면 크기로 테스트
      await tester.binding.setSurfaceSize(const Size(375, 667));
      
      app.main();
      await tester.pumpAndSettle();
      
      await _performLogin(tester);
      await _selectProduct(tester);
      
      // 모바일에서 스크린샷
      await tester.binding.takeScreenshot('mobile_view');
      
      // 태블릿 화면 크기로 변경
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      await tester.pumpAndSettle();
      
      // 태블릿에서 스크린샷
      await tester.binding.takeScreenshot('tablet_view');
      
      // 데스크탑 화면 크기로 변경
      await tester.binding.setSurfaceSize(const Size(1920, 1080));
      await tester.pumpAndSettle();
      
      // 데스크탑에서 스크린샷
      await tester.binding.takeScreenshot('desktop_view');
    });

    testWidgets('성능 테스트', (WidgetTester tester) async {
      final stopwatch = Stopwatch();
      
      // 앱 시작 시간 측정
      stopwatch.start();
      app.main();
      await tester.pumpAndSettle();
      stopwatch.stop();
      
      final appStartTime = stopwatch.elapsedMilliseconds;
      print('앱 시작 시간: ${appStartTime}ms');
      
      // 각 페이지 전환 시간 측정
      await _performLogin(tester);
      
      stopwatch.reset();
      stopwatch.start();
      await _selectProduct(tester);
      stopwatch.stop();
      
      final productPageTime = stopwatch.elapsedMilliseconds;
      print('상품 페이지 로딩 시간: ${productPageTime}ms');
      
      // 성능 기준 검증 (3초 이내)
      expect(appStartTime, lessThan(3000));
      expect(productPageTime, lessThan(3000));
    });
  });

  group('에러 핸들링 테스트', () {
    testWidgets('네트워크 오프라인 시나리오', (WidgetTester tester) async {
      // 네트워크 연결 시뮬레이션 필요
      app.main();
      await tester.pumpAndSettle();
      
      // 오프라인 상태에서 로그인 시도
      await _attemptOfflineLogin(tester);
      
      // 오프라인 메시지 확인
      expect(find.text('네트워크 연결을 확인해주세요'), findsOneWidget);
    });

    testWidgets('잘못된 입력값 처리 테스트', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // 잘못된 이메일로 로그인 시도
      await _attemptInvalidLogin(tester);
      
      // 유효성 검사 메시지 확인
      expect(find.text('올바른 이메일 형식을 입력해주세요'), findsOneWidget);
    });
  });
}

/// 테스트 헬퍼 함수들
Future<void> _performLogin(WidgetTester tester) async {
  print('✅ 1단계: 로그인 시작');
  
  // 로그인 버튼 찾기 및 클릭
  if (find.text('로그인').evaluate().isEmpty) {
    await tester.tap(find.byIcon(Icons.account_circle));
    await tester.pumpAndSettle();
  }
  
  // 테스트 계정 정보 입력
  await tester.enterText(find.byType(TextFormField).first, 'test@openmarket.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'test123456');
  
  // 로그인 버튼 클릭
  await tester.tap(find.widgetWithText(ElevatedButton, '로그인'));
  await tester.pumpAndSettle(const Duration(seconds: 2));
  
  // 로그인 성공 확인
  expect(find.text('홈'), findsOneWidget);
  print('✅ 로그인 완료');
}

Future<void> _selectProduct(WidgetTester tester) async {
  print('✅ 2단계: 상품 선택 시작');
  
  // 상품 목록에서 첫 번째 상품 선택
  await tester.tap(find.byType(Card).first);
  await tester.pumpAndSettle();
  
  print('✅ 상품 선택 완료');
}

Future<void> _viewProductDetail(WidgetTester tester) async {
  print('✅ 3단계: 상품 상세 확인');
  
  // 상품 상세 정보가 표시되는지 확인
  expect(find.byType(Image), findsAtLeastNWidgets(1));
  expect(find.text('원'), findsAtLeastNWidgets(1)); // 가격 표시
  
  print('✅ 상품 상세 확인 완료');
}

Future<void> _addToCart(WidgetTester tester) async {
  print('✅ 4단계: 장바구니 담기');
  
  // 수량 선택 (옵션)
  final quantityButton = find.text('+');
  if (quantityButton.evaluate().isNotEmpty) {
    await tester.tap(quantityButton);
    await tester.pumpAndSettle();
  }
  
  // 장바구니 담기 버튼 클릭
  await tester.tap(find.textContaining('장바구니'));
  await tester.pumpAndSettle();
  
  // 장바구니 담기 성공 확인
  expect(find.textContaining('장바구니에 담았습니다'), findsOneWidget);
  print('✅ 장바구니 담기 완료');
}

Future<void> _proceedFromCart(WidgetTester tester) async {
  print('✅ 5단계: 장바구니에서 주문하기');
  
  // 장바구니 페이지로 이동
  await tester.tap(find.byIcon(Icons.shopping_cart));
  await tester.pumpAndSettle();
  
  // 주문하기 버튼 클릭
  await tester.tap(find.textContaining('주문하기'));
  await tester.pumpAndSettle();
  
  print('✅ 장바구니에서 주문 시작');
}

Future<void> _performDirectPurchase(WidgetTester tester) async {
  print('✅ 바로 구매 시작');
  
  // 바로 구매 버튼 클릭
  await tester.tap(find.textContaining('바로 구매'));
  await tester.pumpAndSettle();
  
  print('✅ 바로 구매 완료');
}

Future<void> _confirmOrder(WidgetTester tester) async {
  print('✅ 6단계: 주문 확인 및 배송지 입력');
  
  // 배송지 선택 또는 입력
  final addressButton = find.textContaining('배송지');
  if (addressButton.evaluate().isNotEmpty) {
    await tester.tap(addressButton);
    await tester.pumpAndSettle();
    
    // 기본 배송지 선택
    final defaultAddress = find.text('기본 배송지').first;
    if (defaultAddress.evaluate().isNotEmpty) {
      await tester.tap(defaultAddress);
      await tester.pumpAndSettle();
    }
  }
  
  // 쿠폰 선택 (옵션)
  final couponButton = find.textContaining('쿠폰');
  if (couponButton.evaluate().isNotEmpty) {
    await tester.tap(couponButton);
    await tester.pumpAndSettle();
    
    // 첫 번째 쿠폰 선택
    final firstCoupon = find.byType(RadioListTile).first;
    if (firstCoupon.evaluate().isNotEmpty) {
      await tester.tap(firstCoupon);
      await tester.pumpAndSettle();
    }
  }
  
  // 결제하기 버튼 클릭
  await tester.tap(find.textContaining('결제하기'));
  await tester.pumpAndSettle();
  
  print('✅ 주문 확인 완료');
}

Future<void> _selectPaymentMethod(WidgetTester tester) async {
  print('✅ 7단계: 결제 수단 선택');
  
  // 결제 수단 선택 페이지 확인
  expect(find.text('결제수단 선택'), findsOneWidget);
  
  // 신용카드 선택
  await tester.tap(find.textContaining('신용카드'));
  await tester.pumpAndSettle();
  
  // 카드 정보 입력 (테스트용)
  final cardFields = find.byType(TextFormField);
  if (cardFields.evaluate().isNotEmpty) {
    await tester.enterText(cardFields.first, '4111-1111-1111-1111');
    await tester.enterText(cardFields.at(1), '12/25');
    await tester.enterText(cardFields.at(2), '123');
    await tester.pumpAndSettle();
  }
  
  // 약관 동의
  final agreementCheckbox = find.byType(Checkbox);
  if (agreementCheckbox.evaluate().isNotEmpty) {
    await tester.tap(agreementCheckbox.first);
    await tester.pumpAndSettle();
  }
  
  print('✅ 결제 수단 선택 완료');
}

Future<void> _processPayment(WidgetTester tester) async {
  print('✅ 8단계: 결제 처리');
  
  // 최종 결제 버튼 클릭
  await tester.tap(find.textContaining('결제하기'));
  await tester.pumpAndSettle();
  
  // 결제 처리 페이지에서 대기
  await tester.pumpAndSettle(const Duration(seconds: 3));
  
  // 테스트 결제 시뮬레이션에서 승인 선택
  final approveButton = find.textContaining('승인');
  if (approveButton.evaluate().isNotEmpty) {
    await tester.tap(approveButton);
    await tester.pumpAndSettle();
  }
  
  print('✅ 결제 처리 완료');
}

Future<void> _processFailedPayment(WidgetTester tester) async {
  print('⚠️ 결제 실패 시뮬레이션');
  
  // 최종 결제 버튼 클릭
  await tester.tap(find.textContaining('결제하기'));
  await tester.pumpAndSettle();
  
  // 테스트 결제 시뮬레이션에서 거부 선택
  final rejectButton = find.textContaining('거부');
  if (rejectButton.evaluate().isNotEmpty) {
    await tester.tap(rejectButton);
    await tester.pumpAndSettle();
  }
  
  print('⚠️ 결제 실패 시뮬레이션 완료');
}

Future<void> _verifyPaymentSuccess(WidgetTester tester) async {
  print('✅ 9단계: 결제 완료 확인');
  
  // 결제 성공 페이지 확인
  expect(find.textContaining('결제완료'), findsOneWidget);
  expect(find.textContaining('주문번호'), findsOneWidget);
  expect(find.textContaining('원'), findsAtLeastNWidgets(1));
  
  // 주문 상세 정보 확인
  expect(find.textContaining('배송'), findsOneWidget);
  expect(find.textContaining('상품'), findsOneWidget);
  
  print('✅ 결제 완료 확인 완료');
  print('🎉 전체 결제 플로우 테스트 성공!');
}

Future<void> _verifyPaymentFailure(WidgetTester tester) async {
  print('⚠️ 결제 실패 확인');
  
  // 결제 실패 페이지 확인
  expect(find.textContaining('결제실패'), findsOneWidget);
  expect(find.textContaining('다시 시도'), findsOneWidget);
  
  print('⚠️ 결제 실패 시나리오 완료');
}

Future<void> _attemptOfflineLogin(WidgetTester tester) async {
  // 오프라인 상태 시뮬레이션 로그인
  await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  await tester.tap(find.widgetWithText(ElevatedButton, '로그인'));
  await tester.pumpAndSettle();
}

Future<void> _attemptInvalidLogin(WidgetTester tester) async {
  // 잘못된 이메일 형식으로 로그인 시도
  await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  await tester.tap(find.widgetWithText(ElevatedButton, '로그인'));
  await tester.pump();
}

/// 테스트 결과 보고서 생성
class TestReporter {
  static void generateReport(Map<String, bool> testResults) {
    print('\n📊 PG사 심사용 테스트 결과 보고서');
    print('=' * 50);
    
    int passedTests = 0;
    int totalTests = testResults.length;
    
    testResults.forEach((testName, passed) {
      final status = passed ? '✅ PASS' : '❌ FAIL';
      print('$status $testName');
      if (passed) passedTests++;
    });
    
    print('=' * 50);
    print('총 테스트: $totalTests');
    print('통과: $passedTests');
    print('실패: ${totalTests - passedTests}');
    print('성공률: ${((passedTests / totalTests) * 100).toStringAsFixed(1)}%');
    
    if (passedTests == totalTests) {
      print('🎉 모든 테스트 통과! PG사 심사 준비 완료');
    } else {
      print('⚠️ 일부 테스트 실패. 수정 후 재테스트 필요');
    }
  }
}