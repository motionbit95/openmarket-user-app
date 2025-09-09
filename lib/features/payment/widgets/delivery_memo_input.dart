import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DeliveryMemoInput extends StatefulWidget {
  final String? memo;
  final Function(String) onMemoChanged;

  const DeliveryMemoInput({
    super.key,
    required this.memo,
    required this.onMemoChanged,
  });

  @override
  State<DeliveryMemoInput> createState() => _DeliveryMemoInputState();
}

class _DeliveryMemoInputState extends State<DeliveryMemoInput> {
  late TextEditingController _controller;
  String? _selectedPresetMemo;

  final List<String> _presetMemos = [
    '문 앞에 놓아주세요',
    '경비실에 맡겨주세요',
    '택배함에 넣어주세요',
    '부재시 연락 후 배송해주세요',
    '배송 전 연락주세요',
    '직접 수령하겠습니다',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.memo ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '배송 메모',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            // 자주 사용하는 메모 선택
            const Text(
              '자주 사용하는 메모',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetMemos.map((memo) {
                final isSelected = _selectedPresetMemo == memo;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedPresetMemo = null;
                        _controller.text = '';
                      } else {
                        _selectedPresetMemo = memo;
                        _controller.text = memo;
                      }
                    });
                    widget.onMemoChanged(_controller.text);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
                      ),
                    ),
                    child: Text(
                      memo,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // 직접 입력
            const Text(
              '직접 입력',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 3,
              maxLength: 100,
              decoration: InputDecoration(
                hintText: '배송 시 요청사항을 입력해주세요',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.primaryColor),
                ),
                counterText: '${_controller.text.length}/100',
                contentPadding: const EdgeInsets.all(12),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedPresetMemo = null;
                });
                widget.onMemoChanged(value);
              },
            ),
            
            const SizedBox(height: 8),
            Text(
              '※ 배송 메모는 배송기사님께 전달되는 메시지입니다.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}