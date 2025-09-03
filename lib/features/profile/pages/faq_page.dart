import 'package:flutter/material.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../models/faq_model.dart';
import '../services/faq_service.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> with TickerProviderStateMixin {
  final FaqService _faqService = FaqService();
  List<Faq> _faqs = [];
  List<Faq> _filteredFaqs = [];
  Map<FaqType, List<Faq>> _groupedFaqs = {};
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  
  // All 탭을 포함한 탭 목록
  final List<FaqType?> _tabTypes = [
    null, // 전체
    FaqType.general,
    FaqType.order,
    FaqType.delivery,
    FaqType.refund,
    FaqType.product,
    FaqType.account,
    FaqType.etc,
  ];

  final List<String> _tabLabels = [
    '전체',
    '일반',
    '주문/결제',
    '배송',
    '취소/환불',
    '상품',
    '계정',
    '기타',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTypes.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadFaqs();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _filterFaqs();
    }
  }

  Future<void> _loadFaqs() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final faqs = await _faqService.getUserFaqs();
      
      setState(() {
        _faqs = faqs;
        _groupedFaqs = _faqService.groupFaqsByType(faqs);
        _isLoading = false;
      });
      
      _filterFaqs();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterFaqs() {
    setState(() {
      List<Faq> faqs = _faqs;
      
      // 탭 필터링
      final selectedType = _tabTypes[_tabController.index];
      if (selectedType != null) {
        faqs = faqs.where((faq) => faq.faqType == selectedType).toList();
      }
      
      // 검색 필터링
      if (_searchQuery.isNotEmpty) {
        faqs = _faqService.searchFaqs(faqs, _searchQuery);
      }
      
      _filteredFaqs = faqs;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterFaqs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '자주 묻는 질문',
        showBackButton: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'FAQ 검색...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: _tabLabels.map((label) => Tab(text: label)).toList(),
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: AppTheme.primaryColor,
              ),
            ],
          ),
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
              'FAQ를 불러오는데 실패했습니다.',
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
              onPressed: _loadFaqs,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    if (_filteredFaqs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.help_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? '검색 결과가 없습니다.'
                  : 'FAQ가 없습니다.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '"$_searchQuery" 에 대한 검색 결과가 없습니다.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFaqs,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredFaqs.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final faq = _filteredFaqs[index];
          return _buildFaqCard(faq);
        },
      ),
    );
  }

  Widget _buildFaqCard(Faq faq) {
    return Card(
      elevation: 2,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: _getFaqTypeColor(faq.faqType).withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              faq.faqType.displayName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _getFaqTypeColor(faq.faqType),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          title: Text(
            faq.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              faq.formattedDate,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '답변',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      faq.content,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFaqTypeColor(FaqType type) {
    switch (type) {
      case FaqType.general:
        return Colors.blue;
      case FaqType.order:
        return Colors.green;
      case FaqType.delivery:
        return Colors.orange;
      case FaqType.refund:
        return Colors.red;
      case FaqType.product:
        return Colors.purple;
      case FaqType.account:
        return Colors.teal;
      case FaqType.etc:
        return Colors.grey;
    }
  }
}