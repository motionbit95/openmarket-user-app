import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../models/notice_model.dart';
import '../services/notice_service.dart';

class NoticeListPage extends StatefulWidget {
  const NoticeListPage({super.key});

  @override
  State<NoticeListPage> createState() => _NoticeListPageState();
}

class _NoticeListPageState extends State<NoticeListPage> with TickerProviderStateMixin {
  final NoticeService _noticeService = NoticeService();
  List<Notice> _notices = [];
  List<Notice> _pinnedNotices = [];
  bool _isLoading = true;
  String? _error;
  
  late TabController _tabController;
  final List<NoticeType?> _tabTypes = [
    null, // 전체
    NoticeType.general,
    NoticeType.system,
    NoticeType.event,
    NoticeType.maintenance,
    NoticeType.update,
    NoticeType.policy,
  ];

  final List<String> _tabLabels = [
    '전체',
    '일반공지',
    '시스템',
    '이벤트',
    '점검',
    '업데이트',
    '정책',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTypes.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadNotices();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadNotices();
    }
  }

  Future<void> _loadNotices() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final selectedType = _tabTypes[_tabController.index];
      
      // Load notices based on selected tab
      final notices = await _noticeService.getAllNotices(
        type: selectedType,
      );
      
      // Load pinned notices separately if on "전체" tab
      List<Notice> pinnedNotices = [];
      if (selectedType == null) {
        pinnedNotices = await _noticeService.getPinnedNotices();
      }
      
      setState(() {
        _notices = notices;
        _pinnedNotices = pinnedNotices;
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
        title: '공지사항',
        showBackButton: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _tabLabels.map((label) => Tab(text: label)).toList(),
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: AppTheme.primaryColor,
        ),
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
              '공지사항을 불러오는데 실패했습니다.',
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
              onPressed: _loadNotices,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    if (_notices.isEmpty && _pinnedNotices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '등록된 공지사항이 없습니다.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotices,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _pinnedNotices.length + _notices.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index < _pinnedNotices.length) {
            final notice = _pinnedNotices[index];
            return _buildNoticeCard(notice, isPinned: true);
          } else {
            final notice = _notices[index - _pinnedNotices.length];
            return _buildNoticeCard(notice);
          }
        },
      ),
    );
  }

  Widget _buildNoticeCard(Notice notice, {bool isPinned = false}) {
    return Card(
      elevation: isPinned ? 3 : 2,
      color: isPinned ? AppTheme.primaryColor.withOpacity(0.05) : null,
      child: InkWell(
        onTap: () {
          _noticeService.incrementViewCount(notice.id);
          context.push('/profile/notices/${notice.id}');
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (notice.isPinned) ...[
                    Icon(
                      Icons.push_pin,
                      size: 16,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (notice.isImportant) ...[
                    Icon(
                      Icons.priority_high,
                      size: 16,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      notice.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: notice.isPinned ? AppTheme.primaryColor : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getTypeColor(notice.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      notice.typeDisplayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getTypeColor(notice.type),
                        fontWeight: FontWeight.w500,
                      ),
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
              const SizedBox(height: 8),
              Text(
                notice.content,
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
                    notice.formattedDate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.visibility,
                    size: 14,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${notice.viewCount}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  if (notice.hasAttachments) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.attach_file,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    Text(
                      '첨부 ${notice.attachments.length}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(NoticeType type) {
    switch (type) {
      case NoticeType.general:
        return Colors.blue;
      case NoticeType.system:
        return Colors.red;
      case NoticeType.event:
        return Colors.purple;
      case NoticeType.maintenance:
        return Colors.orange;
      case NoticeType.update:
        return Colors.green;
      case NoticeType.policy:
        return Colors.grey;
    }
  }
}