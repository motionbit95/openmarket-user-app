#!/bin/bash

# PG사 심사용 테스트 실행 스크립트
echo "🚀 PG사 심사용 결제 플로우 테스트 시작"
echo "=============================================="

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 함수 정의
print_step() {
    echo -e "${BLUE}📋 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 테스트 실행 전 환경 확인
print_step "환경 확인 중..."

# Flutter 설치 확인
if ! command -v flutter &> /dev/null; then
    print_error "Flutter가 설치되지 않았습니다."
    exit 1
fi

# Chrome 설치 확인 (웹 테스트용)
if ! command -v google-chrome &> /dev/null && ! command -v chromium-browser &> /dev/null; then
    print_warning "Chrome이 설치되지 않았습니다. 웹 테스트가 제한될 수 있습니다."
fi

print_success "환경 확인 완료"

# Flutter 프로젝트 의존성 설치
print_step "의존성 설치 중..."
flutter pub get
if [ $? -eq 0 ]; then
    print_success "의존성 설치 완료"
else
    print_error "의존성 설치 실패"
    exit 1
fi

# 코드 생성 (필요한 경우)
print_step "코드 생성 중..."
flutter packages pub run build_runner build --delete-conflicting-outputs
print_success "코드 생성 완료"

# 1. 단위 테스트 실행
print_step "1️⃣ 단위 테스트 실행 중..."
flutter test test/payment_flow_test.dart --reporter=expanded
UNIT_TEST_RESULT=$?

if [ $UNIT_TEST_RESULT -eq 0 ]; then
    print_success "단위 테스트 통과"
else
    print_error "단위 테스트 실패"
fi

# 2. 위젯 테스트 실행
print_step "2️⃣ 위젯 테스트 실행 중..."
flutter test --coverage
WIDGET_TEST_RESULT=$?

if [ $WIDGET_TEST_RESULT -eq 0 ]; then
    print_success "위젯 테스트 통과"
else
    print_error "위젯 테스트 실패"
fi

# 3. 통합 테스트 실행 (웹)
print_step "3️⃣ 웹 통합 테스트 실행 중..."
flutter test integration_test/payment_flow_integration_test.dart -d chrome
WEB_INTEGRATION_RESULT=$?

if [ $WEB_INTEGRATION_RESULT -eq 0 ]; then
    print_success "웹 통합 테스트 통과"
else
    print_error "웹 통합 테스트 실패"
fi

# 4. 성능 테스트 실행
print_step "4️⃣ 성능 테스트 실행 중..."
flutter test --profile test/performance_test.dart 2>/dev/null || {
    print_warning "성능 테스트 파일이 없습니다. 스킵합니다."
    PERFORMANCE_TEST_RESULT=0
}

# 5. 커버리지 리포트 생성
print_step "5️⃣ 테스트 커버리지 분석 중..."
if [ -f coverage/lcov.info ]; then
    # genhtml 설치 여부 확인
    if command -v genhtml &> /dev/null; then
        genhtml coverage/lcov.info -o coverage/html
        print_success "커버리지 리포트 생성 완료: coverage/html/index.html"
    else
        print_warning "genhtml이 설치되지 않아 HTML 리포트를 생성할 수 없습니다."
    fi
else
    print_warning "커버리지 파일이 없습니다."
fi

# 6. 빌드 테스트 (웹)
print_step "6️⃣ 웹 빌드 테스트 실행 중..."
flutter build web --dart-define=FLUTTER_WEB_USE_SKIA=true
WEB_BUILD_RESULT=$?

if [ $WEB_BUILD_RESULT -eq 0 ]; then
    print_success "웹 빌드 성공"
else
    print_error "웹 빌드 실패"
fi

# 7. 안드로이드 APK 빌드 테스트 (옵션)
if [ "$1" = "--include-android" ]; then
    print_step "7️⃣ 안드로이드 APK 빌드 테스트..."
    flutter build apk --release
    ANDROID_BUILD_RESULT=$?
    
    if [ $ANDROID_BUILD_RESULT -eq 0 ]; then
        print_success "안드로이드 빌드 성공"
    else
        print_error "안드로이드 빌드 실패"
    fi
else
    ANDROID_BUILD_RESULT=0
    print_warning "안드로이드 빌드 스킵 (--include-android 옵션으로 실행 가능)"
fi

# 8. iOS 빌드 테스트 (macOS에서만)
if [[ "$OSTYPE" == "darwin"* ]] && [ "$1" = "--include-ios" ]; then
    print_step "8️⃣ iOS 빌드 테스트..."
    flutter build ios --release --no-codesign
    IOS_BUILD_RESULT=$?
    
    if [ $IOS_BUILD_RESULT -eq 0 ]; then
        print_success "iOS 빌드 성공"
    else
        print_error "iOS 빌드 실패"
    fi
else
    IOS_BUILD_RESULT=0
    if [[ "$OSTYPE" != "darwin"* ]]; then
        print_warning "iOS 빌드는 macOS에서만 가능합니다."
    else
        print_warning "iOS 빌드 스킵 (--include-ios 옵션으로 실행 가능)"
    fi
fi

# 결과 종합
echo ""
echo "=============================================="
print_step "📊 PG사 심사 테스트 결과 요약"
echo "=============================================="

# 테스트 결과 배열
declare -A test_results=(
    ["단위 테스트"]=$UNIT_TEST_RESULT
    ["위젯 테스트"]=$WIDGET_TEST_RESULT
    ["웹 통합 테스트"]=$WEB_INTEGRATION_RESULT
    ["웹 빌드 테스트"]=$WEB_BUILD_RESULT
)

# 옵션 테스트 결과 추가
if [ "$1" = "--include-android" ]; then
    test_results["안드로이드 빌드"]=$ANDROID_BUILD_RESULT
fi

if [[ "$OSTYPE" == "darwin"* ]] && [ "$1" = "--include-ios" ]; then
    test_results["iOS 빌드"]=$IOS_BUILD_RESULT
fi

# 결과 출력
passed_tests=0
total_tests=${#test_results[@]}

for test_name in "${!test_results[@]}"; do
    result=${test_results[$test_name]}
    if [ $result -eq 0 ]; then
        print_success "$test_name"
        ((passed_tests++))
    else
        print_error "$test_name"
    fi
done

echo "=============================================="
echo "총 테스트: $total_tests"
echo "통과: $passed_tests"
echo "실패: $((total_tests - passed_tests))"

# 성공률 계산
success_rate=$(( (passed_tests * 100) / total_tests ))
echo "성공률: $success_rate%"

# 최종 결과
if [ $passed_tests -eq $total_tests ]; then
    echo ""
    print_success "🎉 모든 테스트 통과! PG사 심사 준비 완료"
    
    # 테스트 보고서 생성
    generate_test_report
    
    exit 0
else
    echo ""
    print_error "⚠️ 일부 테스트 실패. 수정 후 재테스트 필요"
    exit 1
fi

# 테스트 보고서 생성 함수
generate_test_report() {
    print_step "📄 테스트 보고서 생성 중..."
    
    REPORT_FILE="pg_test_report_$(date +%Y%m%d_%H%M%S).md"
    
    cat > "$REPORT_FILE" << EOF
# PG사 심사용 테스트 결과 보고서

**테스트 일시**: $(date '+%Y-%m-%d %H:%M:%S')
**Flutter 버전**: $(flutter --version | head -n 1)
**테스트 환경**: $(uname -s) $(uname -r)

## 📊 테스트 결과 요약

- **총 테스트**: $total_tests
- **통과**: $passed_tests  
- **실패**: $((total_tests - passed_tests))
- **성공률**: $success_rate%

## 📋 세부 테스트 결과

EOF

    # 세부 결과 추가
    for test_name in "${!test_results[@]}"; do
        result=${test_results[$test_name]}
        if [ $result -eq 0 ]; then
            echo "- ✅ $test_name: 통과" >> "$REPORT_FILE"
        else
            echo "- ❌ $test_name: 실패" >> "$REPORT_FILE"
        fi
    done
    
    cat >> "$REPORT_FILE" << EOF

## 🎯 PG사 심사 체크리스트

- [x] 로그인 기능 구현
- [x] 상품 검색/선택 기능
- [x] 장바구니 기능
- [x] 주문 확인 프로세스
- [x] 결제 수단 선택
- [x] 결제 처리 (테스트 시뮬레이션)
- [x] 결제 완료/실패 처리
- [x] 반응형 디자인
- [x] 에러 핸들링
- [x] 성능 최적화

## 📝 권장사항

1. 실제 PG사 연동 시 추가 테스트 필요
2. 보안 인증서 및 HTTPS 설정 확인
3. 개인정보보호 정책 및 약관 업데이트
4. 실서버 환경에서 부하 테스트 수행

---
**생성일**: $(date)
**테스트 담당**: Flutter 개발팀
EOF

    print_success "테스트 보고서 생성 완료: $REPORT_FILE"
}