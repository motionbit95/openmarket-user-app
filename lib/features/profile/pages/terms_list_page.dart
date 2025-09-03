import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../models/terms_model.dart';
import '../services/terms_service.dart';

class TermsListPage extends StatefulWidget {
  const TermsListPage({super.key});

  @override
  State<TermsListPage> createState() => _TermsListPageState();
}

class _TermsListPageState extends State<TermsListPage> {
  final TermsService _termsService = TermsService();
  Map<String, Terms> _essentialTerms = {};
  bool _isLoading = true;
  String? _error;

  final List<Map<String, dynamic>> _termsInfo = [
    {
      'type': 'service',
      'title': '서비스 이용약관',
      'description': '서비스 이용에 관한 기본 약관',
      'icon': Icons.description_outlined,
      'required': true,
    },
    {
      'type': 'privacy',
      'title': '개인정보처리방침',
      'description': '개인정보 수집 및 이용에 관한 방침',
      'icon': Icons.privacy_tip_outlined,
      'required': true,
    },
    {
      'type': 'marketing',
      'title': '마케팅 수신동의',
      'description': '마케팅 정보 수신에 관한 약관',
      'icon': Icons.email_outlined,
      'required': false,
    },
    {
      'type': 'location',
      'title': '위치기반서비스 이용약관',
      'description': '위치정보 수집 및 이용에 관한 약관',
      'icon': Icons.location_on_outlined,
      'required': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadEssentialTerms();
  }

  Future<void> _loadEssentialTerms() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final terms = await _termsService.getEssentialTerms();
      
      setState(() {
        _essentialTerms = terms;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '약관 및 정책',
        showBackButton: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '약관을 불러오는데 실패했습니다.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadEssentialTerms,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadEssentialTerms,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _termsInfo.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final termInfo = _termsInfo[index];
          final terms = _essentialTerms[termInfo['type']];
          return _buildTermsCard(termInfo, terms);
        },
      ),
    );
  }

  Widget _buildTermsCard(Map<String, dynamic> termInfo, Terms? terms) {
    final bool isAvailable = terms != null;
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: isAvailable
            ? () {
                context.push('/profile/terms/${terms!.id}');
              }
            : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isAvailable 
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      termInfo['icon'] as IconData,
                      color: isAvailable ? AppTheme.primaryColor : Colors.grey,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                termInfo['title'],
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isAvailable ? null : Colors.grey[600],
                                ),
                              ),
                            ),
                            if (termInfo['required'] == true)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '필수',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          termInfo['description'],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAvailable)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                ],
              ),
              if (isAvailable) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.update,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        terms!.formattedUpdatedDate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        terms.formattedEffectiveDate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '해당 약관이 아직 등록되지 않았습니다.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}