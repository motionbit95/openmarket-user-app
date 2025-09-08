import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';
import '../services/notification_settings_service.dart';
import '../models/notification_settings_model.dart';
import '../../../shared/widgets/loading_indicator.dart';

class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends ConsumerState<NotificationSettingsPage> {
  final NotificationSettingsService _settingsService = NotificationSettingsService();
  NotificationSettings? _settings;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final authState = ref.read(authProvider);
      if (authState.user?.id != null) {
        final settings = await _settingsService.getNotificationSettings(authState.user!.id);
        setState(() {
          _settings = settings;
        });
      }
    } catch (e) {
      setState(() {
        _error = '설정을 불러오는데 실패했습니다.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSetting(Function(String) updateFunction) async {
    final authState = ref.read(authProvider);
    if (authState.user?.id != null) {
      final success = await updateFunction(authState.user!.id);
      if (success) {
        await _loadSettings();
      } else {
        _showErrorSnackBar('설정 저장에 실패했습니다.');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _selectTime(String title, TimeOfDay? currentTime, Function(TimeOfDay?) onTimeSelected) async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: currentTime ?? const TimeOfDay(hour: 22, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selectedTime != null) {
      onTimeSelected(selectedTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('알림설정'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              final authState = ref.read(authProvider);
              if (authState.user?.id != null) {
                bool success = false;
                switch (value) {
                  case 'enable_all':
                    success = await _settingsService.enableAllNotifications(authState.user!.id);
                    break;
                  case 'disable_all':
                    success = await _settingsService.disableAllNotifications(authState.user!.id);
                    break;
                  case 'reset':
                    success = await _settingsService.resetToDefault(authState.user!.id);
                    break;
                }
                if (success) {
                  await _loadSettings();
                } else {
                  _showErrorSnackBar('설정 변경에 실패했습니다.');
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'enable_all',
                child: Text('모든 알림 켜기'),
              ),
              const PopupMenuItem(
                value: 'disable_all',
                child: Text('모든 알림 끄기'),
              ),
              const PopupMenuItem(
                value: 'reset',
                child: Text('기본설정으로'),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSettings,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    if (_settings == null) {
      return const Center(child: Text('설정을 불러올 수 없습니다.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('푸시 알림'),
        _buildSwitchTile(
          title: '푸시 알림',
          subtitle: '앱 푸시 알림 전체 설정',
          value: _settings!.pushNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updatePushNotifications(userId, value));
          },
        ),
        const Divider(),
        
        _buildSectionHeader('알림 유형'),
        _buildSwitchTile(
          title: '주문/배송 알림',
          subtitle: '주문 확인, 배송 시작, 배송 완료 알림',
          value: _settings!.orderNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateOrderNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '배송 알림',
          subtitle: '배송 상태 변경 알림',
          value: _settings!.deliveryNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateDeliveryNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '프로모션 알림',
          subtitle: '할인, 쿠폰, 이벤트 알림',
          value: _settings!.promotionNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updatePromotionNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '시스템 알림',
          subtitle: '공지사항, 업데이트 알림',
          value: _settings!.systemNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateSystemNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '리뷰 알림',
          subtitle: '리뷰 작성 요청, 답변 알림',
          value: _settings!.reviewNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateReviewNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '문의 알림',
          subtitle: '문의 답변 알림',
          value: _settings!.inquiryNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateInquiryNotifications(userId, value));
          },
        ),
        const Divider(),

        _buildSectionHeader('기타 알림'),
        _buildSwitchTile(
          title: '이메일 알림',
          subtitle: '이메일로 알림 받기',
          value: _settings!.emailNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateEmailNotifications(userId, value));
          },
        ),
        _buildSwitchTile(
          title: 'SMS 알림',
          subtitle: '문자메시지로 알림 받기',
          value: _settings!.smsNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateSmsNotifications(userId, value));
          },
        ),
        const Divider(),

        _buildSectionHeader('야간 알림'),
        _buildSwitchTile(
          title: '야간 알림 방해금지',
          subtitle: '설정한 시간에는 알림을 받지 않습니다',
          value: _settings!.nightTimeNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateNightTimeNotifications(userId, value));
          },
        ),
        if (_settings!.nightTimeNotifications) ...[
          ListTile(
            title: const Text('방해금지 시작'),
            subtitle: Text(_settings!.quietHourStart != null 
              ? '${_settings!.quietHourStart!.hour.toString().padLeft(2, '0')}:${_settings!.quietHourStart!.minute.toString().padLeft(2, '0')}'
              : '설정안함'),
            trailing: const Icon(Icons.access_time),
            onTap: () {
              _selectTime('방해금지 시작시간', _settings!.quietHourStart, (time) {
                final authState = ref.read(authProvider);
                if (authState.user?.id != null) {
                  _settingsService.updateQuietHours(authState.user!.id, time, _settings!.quietHourEnd)
                    .then((success) {
                      if (success) _loadSettings();
                    });
                }
              });
            },
          ),
          ListTile(
            title: const Text('방해금지 종료'),
            subtitle: Text(_settings!.quietHourEnd != null 
              ? '${_settings!.quietHourEnd!.hour.toString().padLeft(2, '0')}:${_settings!.quietHourEnd!.minute.toString().padLeft(2, '0')}'
              : '설정안함'),
            trailing: const Icon(Icons.access_time),
            onTap: () {
              _selectTime('방해금지 종료시간', _settings!.quietHourEnd, (time) {
                final authState = ref.read(authProvider);
                if (authState.user?.id != null) {
                  _settingsService.updateQuietHours(authState.user!.id, _settings!.quietHourStart, time)
                    .then((success) {
                      if (success) _loadSettings();
                    });
                }
              });
            },
          ),
        ],
        const Divider(),

        _buildSectionHeader('마케팅 정보 수신'),
        _buildSwitchTile(
          title: '마케팅 정보 수신 동의',
          subtitle: '혜택, 이벤트, 신상품 정보 알림',
          value: _settings!.marketingConsent,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateMarketingConsent(userId, value));
          },
        ),
        _buildSwitchTile(
          title: '이벤트 알림',
          subtitle: '특가 이벤트, 타임딜 알림',
          value: _settings!.eventNotifications,
          onChanged: (value) {
            _updateSetting((userId) => 
              _settingsService.updateEventNotifications(userId, value));
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[600]),
      ),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }
}