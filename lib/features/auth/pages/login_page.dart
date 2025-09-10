import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_router.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ref
          .read(authProvider.notifier)
          .login(_emailController.text.trim(), _passwordController.text);

      if (success && mounted) {
        // 로그인 성공 시 장바구니 병합
        try {
          await ref.read(cartProvider.notifier).mergeCartsOnLogin();
        } catch (e) {
          // 장바구니 병합 실패는 조용히 처리 (로그인은 성공)
      if (kDebugMode) print('장바구니 병합 실패: $e');
        }

        context.go(AppRoutes.home);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('로그인 성공!')));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('로그인에 실패하였습니다. 계정을 다시 확인해주세요.'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('로그인에 실패하였습니다. 계정을 다시 확인해주세요.'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _goToSignup() {
    context.push('/terms-agreement');
  }

  void _goToPasswordReset() {
    context.push('/password-reset');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 상단 로그인(닫기 버튼)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 48), // for symmetry
                      Text(
                        '로그인',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          context.pop();
                        },
                        tooltip: '닫기',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // 로고
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Center(
                      child: SizedBox(
                        height: 64,
                        child: Image.asset(
                          '/logos/logo-single.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.shopping_bag,
                            size: 48,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 이메일 로그인 폼
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Email Field
                        CustomTextField(
                          controller: _emailController,
                          label: '아이디(이메일)',
                          hintText: 'example@email.com',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '이메일을 입력해주세요';
                            }
                            if (!RegExp(
                              r'^[^@]+@[^@]+\.[^@]+',
                            ).hasMatch(value)) {
                              return '올바른 이메일 형식을 입력해주세요';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),

                        // Password Field
                        CustomTextField(
                          controller: _passwordController,
                          label: '비밀번호',
                          hintText: '비밀번호를 입력하세요',
                          obscureText: _obscurePassword,
                          prefixIcon: Icons.lock_outlined,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: _togglePasswordVisibility,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '비밀번호를 입력해주세요';
                            }
                            if (value.length < 6) {
                              return '비밀번호는 6자 이상이어야 합니다';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppConstants.smallPadding),

                        // Forgot Password
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _goToPasswordReset,
                            child: Text(
                              '비밀번호를 잊으셨나요?',
                              style: TextStyle(color: theme.primaryColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),

                        // Login Button
                        CustomButton(
                          onPressed: _isLoading ? null : _login,
                          isLoading: _isLoading,
                          child: const Text('로그인'),
                        ),
                        const SizedBox(height: 12), // 수정: 로그인과 회원가입 사이 간격을 12로
                        // 이메일 회원가입 버튼 (height 로그인 버튼과 동일)
                        SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _goToSignup,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: const Text('이메일로 회원가입'),
                          ),
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),
                      ],
                    ),
                  ),

                  // 소셜 로그인 버튼 영역 + "간편로그인" 구분선 (아래로 이동)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0, bottom: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // "간편로그인" 구분선
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                '간편로그인',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // 카카오 로그인 버튼 (기능X, 아이콘 제거)
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: null,
                            child: const Text(
                              '카카오로 로그인',
                              style: TextStyle(
                                color: Color(0xFF3C1E1E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFE812),
                              foregroundColor: const Color(0xFF3C1E1E),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: const TextStyle(fontSize: 16),
                              disabledBackgroundColor: const Color(0xFFFFE812),
                              disabledForegroundColor: const Color(0xFF3C1E1E),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // 네이버 로그인 버튼 (기능X, 아이콘 제거)
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: null,
                            child: const Text(
                              '네이버로 로그인',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF03C75A),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: const TextStyle(fontSize: 16),
                              disabledBackgroundColor: const Color(0xFF03C75A),
                              disabledForegroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
