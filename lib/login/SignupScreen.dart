import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _pwController = TextEditingController();
  final _pwConfirmController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isSubmitting = false;
  bool _isVerificationStep = false;
  String _registeredEmail = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _pwController.dispose();
    _pwConfirmController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String? _validateSignupForm() {
    final nickname = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _pwController.text;
    final passwordConfirm = _pwConfirmController.text;

    if (nickname.isEmpty) return '닉네임을 입력해 주세요.';
    if (email.isEmpty) return '이메일을 입력해 주세요.';
    if (!email.contains('@')) return '올바른 이메일 형식을 입력해 주세요.';
    if (password.length < 8) return '비밀번호는 8자 이상이어야 합니다.';
    if (password != passwordConfirm) return '비밀번호가 일치하지 않습니다.';
    return null;
  }

  Future<void> _submitSignup() async {
    final validationError = _validateSignupForm();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    final email = _emailController.text.trim();
    final password = _pwController.text;
    final nickname = _nameController.text.trim();

    setState(() => _isSubmitting = true);

    final signupResult = await ApiService().signup(email, password, nickname);
    if (!mounted) return;

    if (!signupResult.success) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(signupResult.message)));
      return;
    }

    final sendResult = await ApiService().sendVerificationEmail(email);
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _isVerificationStep = true;
      _registeredEmail = email;
    });

    if (!sendResult.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${sendResult.message}\n인증 화면에서 다시 발송할 수 있습니다.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$email 로 인증 코드를 발송했습니다.')),
    );
  }

  Future<void> _resendVerificationCode() async {
    if (_registeredEmail.isEmpty) return;

    setState(() => _isSubmitting = true);
    final result = await ApiService().sendVerificationEmail(_registeredEmail);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? '인증 코드를 다시 발송했습니다.'
              : result.message,
        ),
      ),
    );
  }

  Future<void> _submitVerification() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('인증 코드를 입력해 주세요.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await ApiService().verifyEmailCode(_registeredEmail, code);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('회원가입이 완료되었습니다. 로그인해 주세요.')),
    );
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (_isVerificationStep) {
              setState(() => _isVerificationStep = false);
              return;
            }
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: _isVerificationStep ? _buildVerificationStep() : _buildSignupStep(),
        ),
      ),
    );
  }

  Widget _buildSignupStep() {
    return Column(
      children: [
        const Text(
          '회원가입',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3467A5)),
        ),
        const SizedBox(height: 12),
        const Text(
          '정보 입력 후 이메일 인증을 진행합니다.',
          style: TextStyle(color: Color(0xFF8B95A1), fontSize: 14),
        ),
        const SizedBox(height: 40),
        _buildField(_nameController, '닉네임', false),
        const SizedBox(height: 16),
        _buildField(_emailController, '이메일', false, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _buildField(_pwController, '비밀번호 (8자 이상)', true),
        const SizedBox(height: 16),
        _buildField(_pwConfirmController, '비밀번호 확인', true),
        const SizedBox(height: 40),
        _buildPrimaryButton(
          label: _isSubmitting ? '처리 중...' : '다음',
          onPressed: _isSubmitting ? null : _submitSignup,
        ),
      ],
    );
  }

  Widget _buildVerificationStep() {
    return Column(
      children: [
        const Text(
          '이메일 인증',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3467A5)),
        ),
        const SizedBox(height: 12),
        Text(
          '$_registeredEmail 로 발송된\n인증 코드를 입력해 주세요.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF8B95A1), fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 40),
        _buildField(
          _codeController,
          '인증 코드 6자리',
          false,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _isSubmitting ? null : _resendVerificationCode,
          child: const Text('인증 코드 다시 받기'),
        ),
        const SizedBox(height: 24),
        _buildPrimaryButton(
          label: _isSubmitting ? '확인 중...' : '인증 완료',
          onPressed: _isSubmitting ? null : _submitVerification,
        ),
      ],
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String hint,
    bool obscure, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextAlign textAlign = TextAlign.start,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textAlign: textAlign,
        style: TextStyle(
          fontSize: textAlign == TextAlign.center ? 24 : 16,
          letterSpacing: textAlign == TextAlign.center ? 8 : 0,
          fontWeight: textAlign == TextAlign.center ? FontWeight.bold : FontWeight.normal,
        ),
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3467A5),
        disabledBackgroundColor: const Color(0xFF3467A5).withValues(alpha: 0.5),
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
