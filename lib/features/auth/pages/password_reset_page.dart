import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/providers/auth_provider.dart';

class PasswordResetPage extends ConsumerStatefulWidget {
  const PasswordResetPage({super.key});

  @override
  ConsumerState<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends ConsumerState<PasswordResetPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _verificationCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  
  PasswordResetStep _currentStep = PasswordResetStep.email;

  @override
  void dispose() {
    _emailController.dispose();
    _verificationCodeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleNewPasswordVisibility() {
    setState(() {
      _obscureNewPassword = !_obscureNewPassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  Future<void> _sendVerificationCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ref.read(authProvider.notifier).sendPasswordResetCode(
        _emailController.text.trim()
      );
      
      if (!success) {
        throw Exception('비밀번호 재설정 코드 발송에 실패했습니다.');
      }
      
      setState(() {
        _currentStep = PasswordResetStep.verification;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('인증코드가 이메일로 발송되었습니다'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('인증코드 발송 실패: $e')),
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

  Future<void> _verifyCodeAndResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ref.read(authProvider.notifier).resetPassword(
        _emailController.text.trim(),
        _verificationCodeController.text.trim(),
        _newPasswordController.text,
      );
      
      if (success) {
        setState(() {
          _currentStep = PasswordResetStep.success;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('비밀번호가 성공적으로 변경되었습니다')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('인증코드가 올바르지 않습니다')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('비밀번호 변경 실패: $e')),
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

  void _goToLogin() {
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          '비밀번호 찾기',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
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
                const SizedBox(height: AppConstants.defaultPadding),
                
                // Step Indicator
                _buildStepIndicator(),
                const SizedBox(height: AppConstants.largePadding),
                
                // Content based on current step
                _buildStepContent(),
                
                const SizedBox(height: AppConstants.largePadding),
                
                // Action Button
                _buildActionButton(),
                
                if (_currentStep != PasswordResetStep.success) ...[
                  const SizedBox(height: AppConstants.defaultPadding),
                  
                  // Back to Login
                  TextButton(
                    onPressed: _goToLogin,
                    child: const Text('로그인 페이지로 돌아가기'),
                  ),
                ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepItem(1, '이메일', _currentStep.index >= 0),
        _buildStepLine(_currentStep.index >= 1),
        _buildStepItem(2, '인증', _currentStep.index >= 1),
        _buildStepLine(_currentStep.index >= 2),
        _buildStepItem(3, '완료', _currentStep.index >= 2),
      ],
    );
  }

  Widget _buildStepItem(int step, String title, bool isActive) {
    return Column(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: isActive 
              ? Theme.of(context).primaryColor 
              : Colors.grey[300],
          child: Text(
            step.toString(),
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isActive 
                ? Theme.of(context).primaryColor 
                : Colors.grey[600],
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20),
        color: isActive 
            ? Theme.of(context).primaryColor 
            : Colors.grey[300],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case PasswordResetStep.email:
        return _buildEmailStep();
      case PasswordResetStep.verification:
        return _buildVerificationStep();
      case PasswordResetStep.success:
        return _buildSuccessStep();
    }
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '이메일을 입력해주세요',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        
        Text(
          '가입하신 이메일 주소로 비밀번호 재설정을 위한 인증코드를 발송해드립니다.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        CustomTextField(
          controller: _emailController,
          label: '이메일',
          hintText: 'example@email.com',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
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
      ],
    );
  }

  Widget _buildVerificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '인증코드를 입력해주세요',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        
        Text(
          '${_emailController.text}로 발송된 6자리 인증코드를 입력하고 새 비밀번호를 설정해주세요.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        CustomTextField(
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
        const SizedBox(height: AppConstants.defaultPadding),
        
        CustomTextField(
          controller: _newPasswordController,
          label: '새 비밀번호',
          hintText: '새 비밀번호를 입력하세요',
          obscureText: _obscureNewPassword,
          prefixIcon: Icons.lock_outlined,
          suffixIcon: IconButton(
            icon: Icon(_obscureNewPassword 
                ? Icons.visibility_outlined 
                : Icons.visibility_off_outlined),
            onPressed: _toggleNewPasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '새 비밀번호를 입력해주세요';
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
        const SizedBox(height: AppConstants.defaultPadding),
        
        CustomTextField(
          controller: _confirmPasswordController,
          label: '비밀번호 확인',
          hintText: '비밀번호를 다시 입력하세요',
          obscureText: _obscureConfirmPassword,
          prefixIcon: Icons.lock_outlined,
          suffixIcon: IconButton(
            icon: Icon(_obscureConfirmPassword 
                ? Icons.visibility_outlined 
                : Icons.visibility_off_outlined),
            onPressed: _toggleConfirmPasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '비밀번호 확인을 입력해주세요';
            }
            if (value != _newPasswordController.text) {
              return '비밀번호가 일치하지 않습니다';
            }
            return null;
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Resend Code Button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _sendVerificationCode,
            child: const Text('인증코드 재발송'),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      children: [
        Icon(
          Icons.check_circle,
          size: 80,
          color: Colors.green,
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        Text(
          '비밀번호 변경 완료!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        
        Text(
          '비밀번호가 성공적으로 변경되었습니다.\n새 비밀번호로 로그인해주세요.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    switch (_currentStep) {
      case PasswordResetStep.email:
        return CustomButton(
          onPressed: _isLoading ? null : _sendVerificationCode,
          isLoading: _isLoading,
          child: const Text('인증코드 발송'),
        );
      case PasswordResetStep.verification:
        return CustomButton(
          onPressed: _isLoading ? null : _verifyCodeAndResetPassword,
          isLoading: _isLoading,
          child: const Text('비밀번호 변경'),
        );
      case PasswordResetStep.success:
        return CustomButton(
          onPressed: _goToLogin,
          child: const Text('로그인 페이지로'),
        );
    }
  }
}

enum PasswordResetStep {
  email,
  verification,
  success,
}