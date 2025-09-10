import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';

import '../../../shared/models/user_model.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _verificationCodeController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isEmailVerificationSent = false;
  bool _isEmailVerified = false;
  bool _isTermsAgreed = false;
  bool _agreeToMarketing = false;

  @override
  void initState() {
    super.initState();
    _isTermsAgreed = true; // 약관 동의 페이지를 거쳐왔으므로 true
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 약관 동의 페이지에서 전달받은 마케팅 동의 정보
    final args = GoRouterState.of(context).extra as Map<String, dynamic>?;
    if (args != null) {
      _agreeToMarketing = args['agreeToMarketing'] ?? false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _verificationCodeController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  Future<void> _sendEmailVerification() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('이메일을 먼저 입력해주세요'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!RegExp(
      r'^[^@]+@[^@]+\.[^@]+',
    ).hasMatch(_emailController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('올바른 이메일 형식을 입력해주세요'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 실제 API 호출
      final success = await ref
          .read(authProvider.notifier)
          .sendEmailVerification(_emailController.text.trim());

      if (!success) {
        throw Exception(ref.read(authProvider).error ?? '인증코드 발송에 실패했습니다');
      }

      setState(() {
        _isEmailVerificationSent = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('인증코드가 이메일로 발송되었습니다'),
            backgroundColor: Colors.green[400],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('인증코드 발송 실패: $e'),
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

  Future<void> _verifyEmailCode() async {
    if (_verificationCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('인증코드를 입력해주세요'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 실제 API 호출
      final isValid = await ref
          .read(authProvider.notifier)
          .verifyEmailCode(
            _emailController.text.trim(),
            _verificationCodeController.text.trim(),
          );

      if (isValid) {
        setState(() {
          _isEmailVerified = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('이메일 인증이 완료되었습니다'),
              backgroundColor: Colors.green[400],
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('인증코드가 올바르지 않습니다'),
              backgroundColor: Colors.red[400],
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('인증 실패: $e'),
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

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('이메일 인증을 완료해주세요'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_isTermsAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('약관에 동의해주세요'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 실제 회원가입 API 호출
      final success = await ref
          .read(authProvider.notifier)
          .signup(
            SignupRequest(
              user_name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              phone: _phoneController.text.trim().isNotEmpty
                  ? _phoneController.text.trim()
                  : null,
            ),
          );

      if (success && mounted) {
        // 회원가입 성공 후 자동 로그인 시도
        final loginSuccess = await ref
            .read(authProvider.notifier)
            .login(_emailController.text.trim(), _passwordController.text);

        if (loginSuccess) {
          context.go('/'); // 홈으로 이동
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('회원가입이 완료되었습니다! 환영합니다!'),
              backgroundColor: Colors.green[400],
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          // 자동 로그인 실패 시 로그인 페이지로
          context.go('/login');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('회원가입이 완료되었습니다. 로그인해주세요.'),
              backgroundColor: Colors.green[400],
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else if (mounted) {
        final error = ref.read(authErrorProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('회원가입 실패: ${error ?? '알 수 없는 오류'}'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('회원가입 실패: $e'),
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

  Widget _buildTextFieldSection(BuildContext context) {
    return Column(
      children: [
        // Email Field with Verification
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _emailController,
                    label: '이메일',
                    hintText: 'example@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    enabled: !_isEmailVerified,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '이메일을 입력해주세요';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return '올바른 이메일 형식을 입력해주세요';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  height: 48, // 기존 44에서 48로 height를 약간 늘림
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: CustomButton(
                      onPressed: _isEmailVerified
                          ? null
                          : _sendEmailVerification,
                      isLoading: _isLoading,
                      type: ButtonType.outlined,
                      child: Text(
                        _isEmailVerified ? '완료' : '인증',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isEmailVerificationSent && !_isEmailVerified) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _verificationCodeController,
                      label: '인증코드',
                      hintText: '6자리 인증코드',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.verified_user_outlined,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '인증코드를 입력해주세요';
                        }
                        if (value.length != 6) {
                          return '6자리 인증코드를 입력해주세요';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 80,
                    height: 48, // 이메일 인증 버튼과 동일한 높이
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: CustomButton(
                        onPressed: _verifyEmailCode,
                        isLoading: _isLoading,
                        type: ButtonType.elevated,
                        child: const Text('확인', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_isEmailVerified) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Theme.of(context).primaryColor,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '이메일 인증 완료',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),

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
              color: Colors.grey[500],
            ),
            onPressed: _togglePasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '비밀번호를 입력해주세요';
            }
            if (value.length < 8) {
              return '비밀번호는 8자 이상이어야 합니다';
            }
            if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
              return '비밀번호는 영문과 숫자를 포함해야 합니다';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        // Confirm Password Field
        CustomTextField(
          controller: _confirmPasswordController,
          label: '비밀번호 확인',
          hintText: '비밀번호를 다시 입력하세요',
          obscureText: _obscureConfirmPassword,
          prefixIcon: Icons.lock_outlined,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: Colors.grey[500],
            ),
            onPressed: _toggleConfirmPasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '비밀번호 확인을 입력해주세요';
            }
            if (value != _passwordController.text) {
              return '비밀번호가 일치하지 않습니다';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        // Name Field
        CustomTextField(
          controller: _nameController,
          label: '이름',
          hintText: '이름을 입력하세요',
          prefixIcon: Icons.person_outlined,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '이름을 입력해주세요';
            }
            if (value.length < 2) {
              return '이름은 2자 이상이어야 합니다';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        // Phone Field (필수, 인증 없이, 하이픈(-)을 포함하여 입력하도록 안내)
        // CustomTextField가 inputFormatters를 지원하지 않으므로, 하이픈 포함 입력을 안내하고 validator에서만 포맷 체크.
        CustomTextField(
          controller: _phoneController,
          label: '휴대폰 번호',
          hintText: '하이픈(-)을 포함하여 입력해주세요',
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '휴대폰 번호를 입력해주세요';
            }
            if (!RegExp(r'^010-\d{4}-\d{4}$').hasMatch(value)) {
              return '올바른 휴대폰 번호 형식을 입력해주세요 (010-1234-5678)';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildButtonSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        CustomButton(
          onPressed: _isLoading ? null : _signup,
          isLoading: _isLoading,
          child: const Text('회원가입'),
        ),
        // 로그인/계정 안내 제거됨
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // 모바일 친화적이고 상용급으로 깔끔한 스타일 적용
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('회원정보 입력'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextFieldSection(context),
                    _buildButtonSection(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
