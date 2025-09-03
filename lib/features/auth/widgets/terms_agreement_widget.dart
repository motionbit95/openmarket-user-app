import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';

class TermsAgreementWidget extends StatefulWidget {
  final bool isAgreed;
  final ValueChanged<bool> onChanged;

  const TermsAgreementWidget({
    super.key,
    required this.isAgreed,
    required this.onChanged,
  });

  @override
  State<TermsAgreementWidget> createState() => _TermsAgreementWidgetState();
}

class _TermsAgreementWidgetState extends State<TermsAgreementWidget> {
  bool _agreeToTerms = false;
  bool _agreeToPrivacy = false;
  bool _agreeToMarketing = false;

  @override
  void initState() {
    super.initState();
    // initState에서 바로 호출하지 말고 다음 프레임에서 호출
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAgreement();
    });
  }

  void _updateAgreement() {
    final allRequired = _agreeToTerms && _agreeToPrivacy;
    widget.onChanged(allRequired);
  }

  void _toggleAllAgreements(bool? value) {
    setState(() {
      _agreeToTerms = value ?? false;
      _agreeToPrivacy = value ?? false;
      _agreeToMarketing = value ?? false;
    });
    _updateAgreement();
  }

  void _showTermsDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allAgreed = _agreeToTerms && _agreeToPrivacy && _agreeToMarketing;
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '약관 동의',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          
          // 전체 동의
          _buildAgreementItem(
            title: '전체 동의',
            isChecked: allAgreed,
            onChanged: _toggleAllAgreements,
            isMain: true,
          ),
          
          const Divider(height: AppConstants.largePadding),
          
          // 이용약관 동의 (필수)
          _buildAgreementItem(
            title: '이용약관 동의',
            isChecked: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
              });
              _updateAgreement();
            },
            isRequired: true,
            hasDetail: true,
            onDetailTap: () => _showTermsDialog(
              '이용약관',
              _getTermsOfServiceContent(),
            ),
          ),
          
          // 개인정보 처리방침 동의 (필수)
          _buildAgreementItem(
            title: '개인정보 처리방침 동의',
            isChecked: _agreeToPrivacy,
            onChanged: (value) {
              setState(() {
                _agreeToPrivacy = value ?? false;
              });
              _updateAgreement();
            },
            isRequired: true,
            hasDetail: true,
            onDetailTap: () => _showTermsDialog(
              '개인정보 처리방침',
              _getPrivacyPolicyContent(),
            ),
          ),
          
          // 마케팅 정보 수신 동의 (선택)
          _buildAgreementItem(
            title: '마케팅 정보 수신 동의',
            isChecked: _agreeToMarketing,
            onChanged: (value) {
              setState(() {
                _agreeToMarketing = value ?? false;
              });
              _updateAgreement();
            },
            isRequired: false,
            subtitle: '이벤트, 쿠폰, 할인 혜택 등의 정보를 받아보실 수 있습니다.',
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
        children: [
          Checkbox(
            value: isChecked,
            onChanged: onChanged,
            activeColor: Theme.of(context).primaryColor,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isMain ? 16 : 14,
                        fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
                        color: isMain 
                            ? Theme.of(context).primaryColor 
                            : Colors.black87,
                      ),
                    ),
                    if (isRequired) ...[
                      const SizedBox(width: 4),
                      Text(
                        '(필수)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                    if (hasDetail) ...[
                      const Spacer(),
                      TextButton(
                        onPressed: onDetailTap,
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          '보기',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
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

  String _getTermsOfServiceContent() {
    return '''
제1조 (목적)
이 약관은 오픈마켓(이하 "회사")이 제공하는 온라인 쇼핑몰 서비스의 이용조건 및 절차, 회사와 회원간의 권리, 의무, 책임사항과 기타 필요한 사항을 규정함을 목적으로 합니다.

제2조 (정의)
1. "서비스"라 함은 회사가 제공하는 모든 서비스를 의미합니다.
2. "회원"이라 함은 회사의 서비스에 접속하여 이 약관에 따라 회사와 이용계약을 체결하고 회사가 제공하는 서비스를 이용하는 고객을 말합니다.

제3조 (약관의 공시와 개정)
1. 회사는 이 약관의 내용과 상호 및 대표자 성명, 영업소 소재지 주소, 전화번호, 모사전송번호, 전자우편주소, 사업자등록번호, 통신판매업 신고번호, 개인정보보호책임자 등을 이용자가 쉽게 알 수 있도록 서비스 초기화면에 게시합니다.

제4조 (서비스의 제공 및 변경)
1. 회사는 다음과 같은 업무를 수행합니다.
   가. 재화 또는 용역에 대한 정보 제공 및 구매계약의 체결
   나. 구매계약이 체결된 재화 또는 용역의 배송
   다. 기타 회사가 정하는 업무

제5조 (서비스의 중단)
1. 회사는 컴퓨터 등 정보통신설비의 보수점검, 교체 및 고장, 통신의 두절 등의 사유가 발생한 경우에는 서비스의 제공을 일시적으로 중단할 수 있습니다.

이용약관의 전체 내용은 서비스 내에서 확인하실 수 있습니다.
''';
  }

  String _getPrivacyPolicyContent() {
    return '''
개인정보보호방침

1. 개인정보의 처리목적
오픈마켓은 다음의 목적을 위하여 개인정보를 처리합니다.
- 회원가입 및 관리
- 민원사무 처리
- 재화 또는 서비스 제공
- 마케팅 및 광고에의 활용

2. 개인정보의 처리 및 보유기간
- 회원가입정보: 회원탈퇴시까지
- 계약 또는 청약철회 등에 관한 기록: 5년
- 대금결제 및 재화 등의 공급에 관한 기록: 5년
- 소비자의 불만 또는 분쟁처리에 관한 기록: 3년

3. 개인정보의 제3자 제공
회사는 원칙적으로 이용자의 개인정보를 외부에 제공하지 않습니다. 다만, 다음의 경우에는 예외로 합니다.
- 이용자들이 사전에 동의한 경우
- 법령의 규정에 의거하거나, 수사 목적으로 법령에 정해진 절차와 방법에 따라 수사기관의 요구가 있는 경우

4. 개인정보처리의 위탁
회사는 원활한 개인정보 업무처리를 위하여 다음과 같이 개인정보 처리업무를 위탁하고 있습니다.
- 배송업무
- 결제서비스

5. 정보주체의 권리·의무 및 행사방법
이용자는 언제든지 등록되어 있는 자신의 개인정보를 조회하거나 수정할 수 있으며 가입해지를 요청할 수 있습니다.

개인정보보호방침의 전체 내용은 서비스 내에서 확인하실 수 있습니다.
''';
  }
}