import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/auth_provider.dart';
import '../models/inquiry_model.dart';
import '../services/inquiry_service.dart';

class InquiryListPage extends ConsumerStatefulWidget {
  const InquiryListPage({super.key});

  @override
  ConsumerState<InquiryListPage> createState() => _InquiryListPageState();
}

class _InquiryListPageState extends ConsumerState<InquiryListPage> {
  final InquiryService _inquiryService = InquiryService();
  List<Inquiry> _inquiries = [];
  bool _isLoading = true;
  String? _error;

  String get _userId => ref.read(authProvider).user?.id ?? '';

  @override
  void initState() {
    super.initState();
    _loadInquiries();
  }

  Future<void> _loadInquiries() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final inquiries = await _inquiryService.getUserInquiries(_userId);
      
      setState(() {
        _inquiries = inquiries;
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
        title: '1:1 문의',
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: () {
              context.push('/profile/inquiry/create').then((_) {
                _loadInquiries(); // 문의 작성 후 목록 새로고침
              });
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/profile/inquiry/create').then((_) {
            _loadInquiries(); // 문의 작성 후 목록 새로고침
          });
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.edit, color: Colors.white),
      ),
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
              '문의 내역을 불러오는데 실패했습니다.',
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
              onPressed: _loadInquiries,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    if (_inquiries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.support_agent_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '문의 내역이 없습니다.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '궁금한 것이 있으시면 언제든지 문의해주세요!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.push('/profile/inquiry/create').then((_) {
                  _loadInquiries();
                });
              },
              icon: const Icon(Icons.edit),
              label: const Text('문의하기'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInquiries,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _inquiries.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final inquiry = _inquiries[index];
          return _buildInquiryCard(inquiry);
        },
      ),
    );
  }

  Widget _buildInquiryCard(Inquiry inquiry) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          context.push('/profile/inquiry/${inquiry.id}');
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(inquiry.category).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      inquiry.categoryDisplayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getCategoryColor(inquiry.category),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  _buildStatusChip(inquiry.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                inquiry.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                inquiry.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 14,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    inquiry.formattedDate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  if (inquiry.attachments.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.attach_file,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    Text(
                      '첨부 ${inquiry.attachments.length}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  if (inquiry.isSecret) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.lock,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    Text(
                      '비공개',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (inquiry.hasReply)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 12,
                            color: Colors.green[700],
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '답변완료',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(InquiryStatus status) {
    Color color;
    switch (status) {
      case InquiryStatus.pending:
        color = Colors.orange;
        break;
      case InquiryStatus.processing:
        color = Colors.blue;
        break;
      case InquiryStatus.completed:
        color = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getCategoryColor(InquiryCategory category) {
    switch (category) {
      case InquiryCategory.general:
        return Colors.blue;
      case InquiryCategory.product:
        return Colors.purple;
      case InquiryCategory.order:
        return Colors.green;
      case InquiryCategory.payment:
        return Colors.orange;
      case InquiryCategory.account:
        return Colors.teal;
      case InquiryCategory.technical:
        return Colors.red;
      case InquiryCategory.other:
        return Colors.grey;
    }
  }
}