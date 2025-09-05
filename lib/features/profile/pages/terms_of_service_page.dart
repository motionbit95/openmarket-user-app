import 'package:flutter/material.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '이용약관',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '오픈마켓 이용약관',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '시행일자: 2025년 1월 1일',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              '제1조 (목적)',
              '본 약관은 오픈마켓(이하 "회사"라 함)이 제공하는 전자상거래 관련 서비스를 이용함에 있어 회사와 이용자의 권리, 의무 및 책임사항을 규정함을 목적으로 합니다.',
            ),
            _buildSection(
              context,
              '제2조 (정의)',
              '1. "오픈마켓"이란 회사가 재화 또는 용역(이하 "재화 등"이라 함)에 대한 정보를 제공하고, 이용자가 재화 등을 선택하여 구매할 수 있도록 설정한 가상의 영업장을 말하며, 아울러 전자상거래를 운영하는 사업자의 의미로도 사용합니다.\n'
                  '2. "이용자"란 "오픈마켓"에 접속하여 본 약관에 따라 "오픈마켓"이 제공하는 서비스를 받는 회원 및 비회원을 말합니다.\n'
                  '3. "회원"이라 함은 "오픈마켓"에 회원등록을 한 자로서, 계속적으로 "오픈마켓"이 제공하는 서비스를 이용할 수 있는 자를 말합니다.',
            ),
            _buildSection(
              context,
              '제3조 (약관의 명시와 설명 및 개정)',
              '1. "오픈마켓"은 본 약관의 내용과 상호 및 대표자 성명, 영업소 소재지 주소, 전화번호, 팩스번호, 전자우편주소, 사업자등록번호, 통신판매업 신고번호, 개인정보관리책임자 등을 이용자가 쉽게 알 수 있도록 "오픈마켓"의 초기 서비스화면에 게시합니다.\n'
                  '2. "오픈마켓"은 「전자상거래 등에서의 소비자보호에 관한 법률」, 「약관의 규제에 관한 법률」, 「전자문서 및 전자거래기본법」, 「전자금융거래법」, 「전자서명법」, 「정보통신망 이용촉진 및 정보보호 등에 관한 법률」, 「방문판매 등에 관한 법률」, 「소비자기본법」 등 관련 법을 위배하지 않는 범위에서 본 약관을 개정할 수 있습니다.',
            ),
            _buildSection(
              context,
              '제4조 (서비스의 제공 및 변경)',
              '1. "오픈마켓"은 다음과 같은 업무를 수행합니다:\n'
                  '   - 재화 또는 용역에 대한 정보 제공 및 구매계약의 체결\n'
                  '   - 구매계약이 체결된 재화 또는 용역의 배송\n'
                  '   - 기타 "오픈마켓"이 정하는 업무\n'
                  '2. "오픈마켓"은 재화 또는 용역의 품절 또는 기술적 사양의 변경 등의 경우에는 장차 체결되는 계약에 의해 제공할 재화 또는 용역의 내용을 변경할 수 있습니다.',
            ),
            _buildSection(
              context,
              '제5조 (서비스의 중단)',
              '"오픈마켓"은 컴퓨터 등 정보통신설비의 보수점검, 교체 및 고장, 통신의 두절 등의 사유가 발생한 경우에는 서비스의 제공을 일시적으로 중단할 수 있습니다.',
            ),
            _buildSection(
              context,
              '제6조 (회원가입)',
              '1. 이용자는 "오픈마켓"이 정한 가입 양식에 따라 회원정보를 기입한 후 본 약관에 동의한다는 의사표시를 함으로서 회원가입을 신청합니다.\n'
                  '2. "오픈마켓"은 제1항과 같이 회원으로 가입할 것을 신청한 이용자 중 다음 각 호에 해당하지 않는 한 회원으로 등록합니다:\n'
                  '   - 가입신청자가 본 약관에 의하여 이전에 회원자격을 상실한 적이 있는 경우\n'
                  '   - 등록 내용에 허위, 기재누락, 오기가 있는 경우\n'
                  '   - 기타 회원으로 등록하는 것이 "오픈마켓"의 기술상 현저히 지장이 있다고 판단되는 경우',
            ),
            _buildSection(
              context,
              '제7조 (회원 탈퇴 및 자격 상실 등)',
              '1. 회원은 "오픈마켓"에 언제든지 탈퇴를 요청할 수 있으며 "오픈마켓"은 즉시 회원탈퇴를 처리합니다.\n'
                  '2. 회원이 다음 각 호의 사유에 해당하는 경우, "오픈마켓"은 회원자격을 제한 및 정지시킬 수 있습니다:\n'
                  '   - 가입 신청시에 허위 내용을 등록한 경우\n'
                  '   - "오픈마켓"을 이용하여 구입한 재화 등의 대금, 기타 "오픈마켓"이용에 관련하여 회원이 부담하는 채무를 기일에 지급하지 않는 경우\n'
                  '   - 다른 사람의 "오픈마켓" 이용을 방해하거나 그 정보를 도용하는 등 전자상거래 질서를 위협하는 경우',
            ),
            _buildSection(
              context,
              '제8조 (개인정보보호)',
              '1. "오픈마켓"은 이용자의 개인정보 수집시 서비스제공을 위하여 필요한 범위에서 최소한의 개인정보를 수집합니다.\n'
                  '2. "오픈마켓"은 회원가입시 구매계약이행에 필요한 정보를 미리 수집하지 않습니다. 다만, 관련 법령상 의무이행을 위하여 구매계약 이전에 본인확인이 필요한 경우로서 최소한의 특정 개인정보를 수집하는 경우에는 그러하지 아니합니다.\n'
                  '3. "오픈마켓"은 이용자의 개인정보를 수집·이용하는 때에는 당해 이용자에게 그 목적을 고지하고 동의를 받습니다.',
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '문의사항',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '본 약관에 관한 문의사항이 있으시면 고객센터를 통해 연락해 주시기 바랍니다.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '이메일: support@openmarket.co.kr\n전화: 1588-0000',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}