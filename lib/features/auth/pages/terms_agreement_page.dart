import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';

class TermsAgreementPage extends StatefulWidget {
  const TermsAgreementPage({super.key});

  @override
  State<TermsAgreementPage> createState() => _TermsAgreementPageState();
}

class _TermsAgreementPageState extends State<TermsAgreementPage> {
  bool _agreeToTerms = false;
  bool _agreeToPrivacy = false;
  bool _agreeToMarketing = false;
  bool _agreeToAge = false;

  bool get _canProceed => _agreeToTerms && _agreeToPrivacy && _agreeToAge;
  bool get _allAgreed => _agreeToTerms && _agreeToPrivacy && _agreeToMarketing && _agreeToAge;

  void _toggleAllAgreements(bool? value) {
    setState(() {
      _agreeToTerms = value ?? false;
      _agreeToPrivacy = value ?? false;
      _agreeToMarketing = value ?? false;
      _agreeToAge = value ?? false;
    });
  }

  void _showTermsDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.6,
          child: SingleChildScrollView(
            child: Text(
              content,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _proceedToSignup() {
    if (!_canProceed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('필수 약관에 모두 동의해주세요'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 동의한 약관 정보와 함께 회원가입 페이지로 이동
    context.push('/signup', extra: {
      'agreeToMarketing': _agreeToMarketing,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: '약관 동의',
        showBackButton: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildTermsSection(),
                ],
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withValues(alpha: 0.1),
            AppTheme.primaryColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppConstants.appName} 가입을 환영합니다!',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '서비스 이용을 위해 약관에 동의해주세요',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 전체 동의
          _buildAgreementItem(
            title: '모든 약관에 동의합니다',
            isChecked: _allAgreed,
            onChanged: _toggleAllAgreements,
            isMain: true,
          ),
          
          const Divider(height: AppConstants.largePadding),
          
          // 필수 약관들
          _buildAgreementItem(
            title: '이용약관 동의',
            isChecked: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
              });
            },
            isRequired: true,
            hasDetail: true,
            onDetailTap: () => _showTermsDialog(
              '이용약관',
              _getTermsOfServiceContent(),
            ),
          ),
          
          _buildAgreementItem(
            title: '개인정보 수집 및 이용 동의',
            isChecked: _agreeToPrivacy,
            onChanged: (value) {
              setState(() {
                _agreeToPrivacy = value ?? false;
              });
            },
            isRequired: true,
            hasDetail: true,
            onDetailTap: () => _showTermsDialog(
              '개인정보 수집 및 이용',
              _getPrivacyPolicyContent(),
            ),
          ),
          
          _buildAgreementItem(
            title: '만 14세 이상입니다',
            isChecked: _agreeToAge,
            onChanged: (value) {
              setState(() {
                _agreeToAge = value ?? false;
              });
            },
            isRequired: true,
            subtitle: '만 14세 미만은 서비스 이용이 제한됩니다',
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // 선택 약관
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildAgreementItem(
              title: '마케팅 정보 수신 동의',
              isChecked: _agreeToMarketing,
              onChanged: (value) {
                setState(() {
                  _agreeToMarketing = value ?? false;
                });
              },
              isRequired: false,
              subtitle: '할인 쿠폰, 이벤트 소식 등을 받아보실 수 있습니다',
              hasDetail: true,
              onDetailTap: () => _showTermsDialog(
                '마케팅 정보 수신',
                _getMarketingContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgreementItem({
    required String title,
    required bool isChecked,
    required ValueChanged<bool?> onChanged,
    bool isMain = false,
    bool isRequired = false,
    String? subtitle,
    bool hasDetail = false,
    VoidCallback? onDetailTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isMain ? 0 : AppConstants.smallPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: isChecked,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isMain ? 16 : 14,
                          fontWeight: isMain ? FontWeight.bold : FontWeight.w500,
                          color: isMain 
                              ? AppTheme.primaryColor 
                              : Colors.black87,
                        ),
                      ),
                    ),
                    if (isRequired) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Text(
                          '필수',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.red[600],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (hasDetail)
                      InkWell(
                        onTap: onDetailTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '보기',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (!_canProceed) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[600], size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '필수 약관에 모두 동의하셔야 회원가입을 진행할 수 있습니다',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          CustomButton(
            onPressed: _canProceed ? _proceedToSignup : null,
            child: const Text('회원가입 계속하기'),
          ),
        ],
      ),
    );
  }

  String _getTermsOfServiceContent() {
    return '''
OpenMarket 이용약관

제1조 (목적)
이 약관은 OpenMarket(이하 "회사")이 제공하는 온라인 쇼핑몰 서비스의 이용조건 및 절차, 회사와 회원간의 권리, 의무, 책임사항과 기타 필요한 사항을 규정함을 목적으로 합니다.

제2조 (정의)
1. "서비스"라 함은 회사가 제공하는 모든 서비스를 의미합니다.
2. "회원"이라 함은 회사의 서비스에 접속하여 이 약관에 따라 회사와 이용계약을 체결하고 회사가 제공하는 서비스를 이용하는 고객을 말합니다.
3. "비회원"이라 함은 회원에 가입하지 않고 회사가 제공하는 서비스를 이용하는 자를 말합니다.

제3조 (약관의 공시와 개정)
1. 회사는 이 약관의 내용과 상호 및 대표자 성명, 영업소 소재지 주소, 전화번호, 전자우편주소, 사업자등록번호, 통신판매업 신고번호 등을 이용자가 쉽게 알 수 있도록 서비스 초기화면에 게시합니다.
2. 회사는 약관의규제에관한법률, 전자상거래등에서의소비자보호에관한법률, 전자서명법, 정보통신망이용촉진및정보보호등에관한법률 등 관련법을 위배하지 않는 범위에서 이 약관을 개정할 수 있습니다.

제4조 (서비스의 제공 및 변경)
1. 회사는 다음과 같은 업무를 수행합니다.
   가. 재화 또는 용역에 대한 정보 제공 및 구매계약의 체결
   나. 구매계약이 체결된 재화 또는 용역의 배송
   다. 기타 회사가 정하는 업무
2. 회사는 재화의 품절 또는 기술적 사양의 변경 등의 경우에는 장차 체결되는 계약에 의해 제공할 재화·용역의 내용을 변경할 수 있습니다.

제5조 (서비스의 중단)
1. 회사는 컴퓨터 등 정보통신설비의 보수점검·교체 및 고장, 통신의 두절 등의 사유가 발생한 경우에는 서비스의 제공을 일시적으로 중단할 수 있습니다.
2. 제1항의 사유로 서비스의 제공이 일시적으로 중단됨으로 인하여 이용자 또는 제3자가 입은 손해에 대하여 회사는 배상하지 않습니다.

제6조 (회원가입)
1. 이용자는 회사가 정한 가입 양식에 따라 회원정보를 기입한 후 이 약관에 동의한다는 의사표시를 함으로서 회원가입을 신청합니다.
2. 회사는 제1항과 같이 회원으로 가입할 것을 신청한 이용자 중 다음 각호에 해당하지 않는 한 회원으로 등록합니다.
   가. 이전에 이 약관에 의하여 회원자격을 상실한 적이 있는 자
   나. 등록 내용에 허위, 기재누락, 오기가 있는 자
   다. 기타 회원으로 등록하는 것이 회사의 기술상 현저히 지장이 있다고 판단되는 자

제7조 (회원탈퇴 및 자격 상실)
1. 회원은 회사에 언제든지 탈퇴를 요청할 수 있으며 회사는 즉시 회원탈퇴를 처리합니다.
2. 회원이 다음 각호의 사유에 해당하는 경우, 회사는 회원자격을 제한 및 정지시킬 수 있습니다.
   가. 가입 신청시에 허위 내용을 등록한 경우
   나. 다른 사람의 서비스 이용을 방해하거나 그 정보를 도용하는 등 전자상거래 질서를 위협하는 경우
   다. 서비스를 이용하여 법령 또는 이 약관이 금지하거나 공서양속에 반하는 행위를 하는 경우

제8조 (개인정보보호)
회사는 이용자의 정보수집시 구매계약 이행에 필요한 최소한의 정보를 수집합니다. 개인정보보호에 관한 자세한 내용은 개인정보처리방침을 참조하시기 바랍니다.

부칙
이 약관은 2024년 1월 1일부터 시행합니다.
''';
  }

  String _getPrivacyPolicyContent() {
    return '''
OpenMarket 개인정보 수집 및 이용 동의

1. 개인정보의 수집 및 이용 목적
OpenMarket(이하 "회사")은 다음의 목적을 위하여 개인정보를 수집 및 이용합니다.

가. 회원 관리
- 회원제 서비스 이용에 따른 본인확인, 개인식별, 불량회원의 부정이용 방지와 비인가 사용방지, 가입의사 확인, 연령확인, 만14세 미만 아동 개인정보 수집 시 법정 대리인 동의여부 확인

나. 재화 또는 서비스 제공
- 물품배송, 서비스 제공, 계약서·청구서 발송, 콘텐츠 제공, 맞춤서비스 제공, 본인인증, 연령인증, 요금결제·정산

다. 고충처리
- 민원인의 신원 확인, 민원사항 확인, 사실조사를 위한 연락·통지, 처리결과 통보

2. 수집하는 개인정보의 항목
가. 필수항목
- 이름, 이메일주소, 비밀번호, 휴대전화번호
- 서비스 이용기록, 접속 로그, 쿠키, 접속 IP 정보, 결제기록

나. 선택항목
- 생년월일, 성별, 주소
- 마케팅 수신동의 여부

3. 개인정보의 보유 및 이용 기간
가. 원칙
- 개인정보 수집 및 이용목적이 달성된 후에는 해당 정보를 지체없이 파기합니다.

나. 예외사항
다음의 정보에 대해서는 아래의 이유로 명시한 기간 동안 보존합니다.

- 부정이용기록
  보존항목: 부정이용기록
  보존근거: 부정 이용 방지
  보존기간: 1년

- 계약 또는 청약철회 등에 관한 기록: 5년 (전자상거래등에서의소비자보호에관한법률)
- 대금결제 및 재화 등의 공급에 관한 기록: 5년 (전자상거래등에서의소비자보호에관한법률)
- 소비자의 불만 또는 분쟁처리에 관한 기록: 3년 (전자상거래등에서의소비자보호에관한법률)
- 신용정보의 수집/처리 및 이용 등에 관한 기록: 3년 (신용정보의이용및보호에관한법률)
- 본인확인에 관한 기록: 6개월 (정보통신망이용촉진및정보보호등에관한법률)

4. 개인정보의 제3자 제공
회사는 이용자의 개인정보를 원칙적으로 외부에 제공하지 않습니다. 다만, 다음의 경우에는 예외로 합니다.
- 이용자들이 사전에 동의한 경우
- 법령의 규정에 의거하거나, 수사 목적으로 법령에 정해진 절차와 방법에 따라 수사기관의 요구가 있는 경우

5. 개인정보처리의 위탁
회사는 서비스 향상을 위해서 아래와 같이 개인정보를 위탁하고 있으며, 관계 법령에 따라 위탁계약 시 개인정보가 안전하게 관리될 수 있도록 필요한 사항을 규정하고 있습니다.

- 배송업무 위탁: CJ대한통운, 로젠택배 등
- 결제서비스 위탁: 이니시스, KG모빌리언스 등

6. 정보주체의 권리·의무 및 행사방법
- 이용자는 언제든지 등록되어 있는 자신의 개인정보를 조회하거나 수정할 수 있으며 가입해지를 요청할 수도 있습니다.
- 이용자의 개인정보 조회, 수정을 위해서는 '개인정보변경'(또는 '회원정보수정' 등)을 가입해지(동의철회)를 위해서는 "회원탈퇴"를 클릭하여 본인 확인 절차를 거치신 후 직접 열람, 정정 또는 탈퇴가 가능합니다.
- 혹은 개인정보보호책임자에게 서면, 전화 또는 이메일로 연락하시면 지체없이 조치하겠습니다.

7. 개인정보의 파기
회사는 원칙적으로 개인정보 처리목적이 달성된 경우에는 지체없이 해당 개인정보를 파기합니다. 파기절차 및 방법은 다음과 같습니다.

가. 파기절차
- 이용자가 회원가입 등을 위해 입력한 정보는 목적이 달성된 후 별도의 DB로 옮겨져(종이의 경우 별도의 서류함) 내부 방침 및 기타 관련 법령에 의한 정보보호 사유에 따라(보유 및 이용기간 참조) 일정 기간 저장된 후 파기됩니다.

나. 파기방법
- 전자적 파일형태로 저장된 개인정보는 기록을 재생할 수 없는 기술적 방법을 사용하여 삭제합니다.
- 종이에 출력된 개인정보는 분쇄기로 분쇄하거나 소각을 통하여 파기합니다.
''';
  }

  String _getMarketingContent() {
    return '''
마케팅 정보 수신 동의

1. 목적
OpenMarket에서 제공하는 다양한 혜택 정보, 이벤트 소식, 신상품 정보, 맞춤형 상품 추천 등의 마케팅 정보를 제공하기 위함

2. 수집 항목
- 이메일 주소, 휴대전화번호
- 서비스 이용 내역, 구매 내역
- 관심 카테고리, 선호 브랜드

3. 수신 방법
- 이메일
- SMS/MMS
- 앱 푸시 알림
- 우편물 (주소 제공 시)

4. 수신 정보 유형
- 할인 쿠폰 및 프로모션 정보
- 신상품 및 추천 상품 정보  
- 이벤트 및 기획전 정보
- 서비스 업데이트 소식
- 고객 만족도 조사

5. 보유 및 이용 기간
- 동의일로부터 회원 탈퇴 시 또는 동의 철회 시까지
- 관련 법령에 따라 보관이 필요한 경우 해당 기간 동안 보관

6. 동의 철회
- 언제든지 마이페이지 > 알림설정에서 수신 거부 가능
- 수신 거부 처리 시 마케팅 정보 발송이 중단됩니다.
- 단, 주문/배송 관련 필수 알림은 계속 발송됩니다.

※ 본 동의는 선택사항이며, 동의하지 않으셔도 서비스 이용에는 제한이 없습니다.
※ 마케팅 수신 동의 시에도 광고성 정보 전송 시간은 오후 9시부터 오전 8시까지는 제한됩니다.
''';
  }
}