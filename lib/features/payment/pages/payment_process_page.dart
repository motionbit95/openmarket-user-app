import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/payment_models.dart';
import '../../../shared/providers/payment_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'payment_success_page.dart';
import 'payment_failure_page.dart';
import 'dart:convert';
import 'dart:async';
// 웹에서만 사용
import 'dart:html' as html;

class PaymentProcessPage extends StatefulWidget {
  final PaymentResponse paymentResponse;

  const PaymentProcessPage({super.key, required this.paymentResponse});

  @override
  State<PaymentProcessPage> createState() => _PaymentProcessPageState();
}

class _PaymentProcessPageState extends State<PaymentProcessPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    // 웹 플랫폼에서는 webview 대신 테스트 결제 시뮬레이션
    if (kIsWeb) {
      _simulateWebPayment();
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            // 콜백 URL 감지
            if (request.url.contains('/payment/callback') ||
                request.url.contains('callback')) {
              _handlePaymentCallback(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _error = '결제 페이지 로딩 중 오류가 발생했습니다: ${error.description}';
              _isLoading = false;
            });
          },
        ),
      );

    _loadPaymentPage();
  }

  void _simulateWebPayment() async {
    if (!kIsWeb) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 이니시스 결제 페이지를 새 창으로 열기
      final paymentUrl = widget.paymentResponse.paymentUrl;
      final params = widget.paymentResponse.params;

      // 현재 페이지에 숨겨진 폼을 생성해서 POST 요청
      _createAndSubmitForm(paymentUrl, params);

      // 결제 완료 확인을 위한 주기적 체크
      _startPaymentPolling();
    } catch (e) {
      setState(() {
        _error = '웹 결제 실행 실패: $e';
        _isLoading = false;
      });
    }
  }

  void _createAndSubmitForm(String actionUrl, Map<String, dynamic> params) {
    // 기존 폼이 있으면 제거
    final existingForm = html.document.getElementById('payment_form');
    existingForm?.remove();

    // 새로운 폼 생성
    final form = html.FormElement()
      ..id = 'payment_form'
      ..method = 'POST'
      ..action = actionUrl
      ..target =
          '_blank' // 새 창에서 열기
      ..style.display = 'none';

    // 폼 필드들 추가
    params.forEach((key, value) {
      final input = html.InputElement()
        ..type = 'hidden'
        ..name = key
        ..value = value.toString();
      form.append(input);
    });

    // DOM에 폼 추가
    html.document.body?.append(form);

    // 폼 제출
    form.submit();
  }

  String _generateWebPaymentForm(
    String actionUrl,
    Map<String, dynamic> params,
  ) {
    final formFields = params.entries
        .map((entry) {
          return '<input type="hidden" name="${entry.key}" value="${entry.value}">';
        })
        .join('\n');

    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="EUC-KR">
    <title>결제 진행</title>
</head>
<body onload="document.payment_form.submit();">
    <div style="text-align:center; padding:50px; font-family:Arial;">
        <h3>결제 페이지로 이동 중...</h3>
        <p>잠시만 기다려주세요.</p>
    </div>
    <form name="payment_form" method="POST" action="$actionUrl">
        $formFields
    </form>
</body>
</html>
    ''';
  }

  void _startPaymentPolling() {
    // 결제창 상태 확인을 위한 타이머
    Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        // 30초 후에는 자동으로 취소 처리
        if (timer.tick >= 15) {
          timer.cancel();

          if (mounted) {
            // 결제 취소로 처리
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PaymentFailurePage(
                  errorMessage: '결제가 취소되었거나 시간이 초과되었습니다.',
                  order: null,
                ),
              ),
            );
          }
          return;
        }

        // 실제로는 여기서 백엔드 API를 통해 결제 상태 확인
        // 현재는 사용자가 직접 성공/취소 선택할 수 있도록 UI 제공
      } catch (e) {
        timer.cancel();
        if (mounted) {
          setState(() {
            _error = '결제 상태 확인 실패: $e';
            _isLoading = false;
          });
        }
      }
    });
  }

  void _handlePaymentSuccess() {
    // 결제 성공 처리
    final testCallbackParams = {
      'P_STATUS': '00', // 성공
      'P_TID': 'WEB_SUCCESS_${DateTime.now().millisecondsSinceEpoch}',
      'P_OID': widget.paymentResponse.order.orderNumber,
      'P_AMT': '1000', // 테스트 금액
      'P_RMESG1': '결제가 완료되었습니다',
      'P_FN_CD1': 'CARD',
    };

    _handlePaymentCallback(
      'http://localhost/callback?' +
          testCallbackParams.entries
              .map((e) => '${e.key}=${e.value}')
              .join('&'),
    );
  }

  void _handlePaymentCancel() {
    // 결제 취소 처리
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PaymentFailurePage(errorMessage: '사용자가 결제를 취소했습니다.', order: null),
      ),
    );
  }

  void _loadPaymentPage() {
    // 이니시스 결제 페이지에 POST 요청을 보내기 위한 HTML 생성
    final html = _generatePaymentHtml();

    _controller.loadHtmlString(html);
  }

  String _generatePaymentHtml() {
    final params = widget.paymentResponse.params;

    // 폼 필드들을 동적으로 생성
    final formFields = params.entries
        .map((entry) {
          return '<input type="hidden" name="${entry.key}" value="${entry.value}">';
        })
        .join('\n');

    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="${widget.paymentResponse.charset}">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>결제 진행</title>
    <style>
      body {
        margin: 0;
        padding: 20px;
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', system-ui, sans-serif;
        background-color: #f5f5f5;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        min-height: 100vh;
      }
      .loading-container {
        text-align: center;
        background: white;
        padding: 40px;
        border-radius: 12px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.1);
      }
      .spinner {
        width: 40px;
        height: 40px;
        border: 4px solid #f3f3f3;
        border-top: 4px solid #FF6000;
        border-radius: 50%;
        animation: spin 1s linear infinite;
        margin: 0 auto 20px;
      }
      @keyframes spin {
        0% { transform: rotate(0deg); }
        100% { transform: rotate(360deg); }
      }
      .loading-text {
        color: #333;
        font-size: 16px;
        margin-bottom: 10px;
      }
      .loading-subtitle {
        color: #666;
        font-size: 14px;
        line-height: 1.4;
      }
      .amount {
        color: #FF6000;
        font-weight: bold;
        font-size: 18px;
        margin: 20px 0;
      }
    </style>
</head>
<body>
    <div class="loading-container">
      <div class="spinner"></div>
      <div class="loading-text">결제 페이지로 이동 중...</div>
      <div class="amount">${_formatCurrency((widget.paymentResponse.order.finalAmount).toInt())}원</div>
      <div class="loading-subtitle">
        잠시 후 결제 페이지가 표시됩니다.<br>
        페이지를 닫지 마시고 기다려 주세요.
      </div>
    </div>

    <form id="paymentForm" method="${widget.paymentResponse.method}" action="${widget.paymentResponse.paymentUrl}" accept-charset="${widget.paymentResponse.charset}">
        $formFields
    </form>

    <script>
        // 페이지 로드 후 자동으로 폼 제출
        window.onload = function() {
            setTimeout(function() {
                document.getElementById('paymentForm').submit();
            }, 2000);
        };

        // 모바일에서 뒤로가기 방지
        history.pushState(null, null, location.href);
        window.onpopstate = function () {
            if (confirm('결제를 취소하시겠습니까?')) {
                window.parent.postMessage('payment_cancelled', '*');
            } else {
                history.go(1);
            }
        };
    </script>
</body>
</html>
    ''';
  }

  void _handlePaymentCallback(String url) async {
    try {
      // URL에서 쿼리 파라미터 추출
      final uri = Uri.parse(url);
      final params = Map<String, String>.from(uri.queryParameters);

      // 결제 결과 처리
      final paymentProvider = Provider.of<PaymentProvider>(
        context,
        listen: false,
      );
      await paymentProvider.processPaymentResult(params);

      // 결과에 따라 페이지 이동
      if (paymentProvider.paymentResult?.success == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessPage(
              order: paymentProvider.paymentResult!.order!,
              paymentInfo: paymentProvider.paymentResult!.payment,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentFailurePage(
              errorMessage:
                  paymentProvider.paymentResult?.error ?? '결제에 실패했습니다.',
              order: paymentProvider.currentOrder,
            ),
          ),
        );
      }
    } catch (e) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentFailurePage(
            errorMessage: '결제 결과 처리 중 오류가 발생했습니다: $e',
            order: Provider.of<PaymentProvider>(
              context,
              listen: false,
            ).currentOrder,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _showCancelConfirmDialog();
        return shouldPop ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('결제'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              final shouldCancel = await _showCancelConfirmDialog();
              if (shouldCancel == true) {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: Stack(
          children: [
            // 웹 플랫폼에서는 WebView 대신 메시지 표시
            if (kIsWeb)
              Container(
                color: Colors.white,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.payment,
                        size: 64,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        '결제 페이지 연결 중...',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${_formatCurrency(widget.paymentResponse.order.finalAmount.toInt())}원',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_isLoading)
                        Column(
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            const Text(
                              '새 창에서 결제를 진행해주세요.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              '결제를 완료하셨나요?',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _handlePaymentSuccess(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('결제 완료'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _handlePaymentCancel(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('결제 취소'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              )
            else
              WebViewWidget(controller: _controller),

            // 로딩 인디케이터 (모바일용)
            if (_isLoading && !kIsWeb)
              Container(
                color: Colors.white.withOpacity(0.9),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('결제 페이지 로딩 중...', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),

            // 에러 화면
            if (_error != null)
              Container(
                color: Colors.white,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _error = null;
                                    _isLoading = true;
                                  });
                                  _loadPaymentPage();
                                },
                                child: const Text('다시 시도'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                ),
                                child: const Text('취소'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),

        // 하단 결제 정보
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('주문번호'),
                  Text(
                    widget.paymentResponse.order.orderNumber,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('결제금액'),
                  Text(
                    '${_formatCurrency(widget.paymentResponse.order.finalAmount.toInt())}원',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showCancelConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('결제 취소'),
        content: const Text('결제를 취소하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('계속 결제'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('결제 취소'),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
