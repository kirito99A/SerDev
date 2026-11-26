import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../application/auth_providers.dart';
import 'verify_email_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _showPassword = false;

  // Real-time username validation states
  Timer? _debounce;
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;
  String? _usernameError;

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    final username = value.trim();

    if (username.isEmpty) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = null;
        _usernameError = null;
      });
      return;
    }

    // التحقق من الطول وشروط الحروف محلياً أولاً
    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
        _usernameError = 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
      });
      return;
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
        _usernameError =
            'يسمح فقط بالحروف الإنجليزية والأرقام والشرطة السفلية (_)';
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
      _isUsernameAvailable = null;
      _usernameError = null;
    });

    // الانتظار 500ms بعد انتهاء المستخدم من الكتابة (Debounce) قبل طلب الـ API
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        // يمكنك ربط هذه النقطة بـ Endpoint الفحص الخاص بكم
        // final isAvailable = await ref.read(authRepositoryProvider).checkUsername(username);

        // محاكاة مؤقتة للـ API Check (مقبول إذا لم يكن محجوزاً)
        await Future.delayed(const Duration(milliseconds: 300));
        final isAvailable =
            username.toLowerCase() != 'admin' &&
            username.toLowerCase() != 'test';

        if (!mounted) return;

        setState(() {
          _isCheckingUsername = false;
          _isUsernameAvailable = isAvailable;
          _usernameError = isAvailable
              ? null
              : 'اسم المستخدم هذا مستخدم بالفعل';
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _isCheckingUsername = false;
          _isUsernameAvailable = null;
          _usernameError = null;
        });
      }
    });
  }

  void _showMessage(
    String message, {
    bool isError = false,
    SnackBarAction? action,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        action: action,
        duration: action != null
            ? const Duration(seconds: 8)
            : const Duration(seconds: 4),
      ),
    );
  }

  void _handleRegisterError(AppLocalizations l10n, ApiFailure failure) {
    if (failure.statusCode == 409) {
      _showMessage(
        l10n.authEmailAlreadyRegistered,
        isError: true,
        action: SnackBarAction(
          label: l10n.authSignInNow,
          onPressed: () => context.pop(),
        ),
      );
      return;
    }
    final message = switch (failure.kind) {
      ApiFailureKind.network ||
      ApiFailureKind.server ||
      ApiFailureKind.methodNotAllowed =>
        'تعذر الاتصال بالخادم، يرجى المحاولة لاحقاً',
      ApiFailureKind.validation ||
      ApiFailureKind.unauthorized ||
      ApiFailureKind.forbidden =>
        'تعذر إنشاء الحساب، يرجى التحقق من البيانات المدخلة',
      _ => l10n.commonSomethingWentWrong,
    };
    _showMessage(message, isError: true);
  }

  Future<void> _handleRegister() async {
    final l10n = AppLocalizations.of(context);
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage(l10n.commonRequiredField, isError: true);
      return;
    }

    if (_isUsernameAvailable == false) {
      _showMessage(
        _usernameError ?? 'الرجاء اختيار اسم مستخدم متاح',
        isError: true,
      );
      return;
    }

    if (password != confirmPassword) {
      _showMessage(l10n.authPasswordsDontMatch, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ref
        .read(authRepositoryProvider)
        .register(email: email, password: password);
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case ApiSuccess(data: final registration):
        context.push(
          AppRoutes.verifyEmail,
          extra: VerifyEmailArgs(
            email: email,
            userId: registration.userId,
            token: registration.token,
          ),
        );
      case ApiError(:final failure):
        _handleRegisterError(l10n, failure);
    }
  }

  Widget? _buildUsernameSuffixIcon() {
    if (_isCheckingUsername) {
      return const Padding(
        padding: EdgeInsets.all(12.0),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_isUsernameAvailable == true) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    if (_isUsernameAvailable == false) {
      return const Icon(Icons.cancel, color: Colors.red);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.authJoinTitle),
        actions: const [LanguageToggleButton()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.authJoinSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  // حقل اسم المستخدم
                  AppTextField(
                    controller: _usernameController,
                    label: 'اسم المستخدم',
                    hint: 'اختر اسم مستخدم فريد (e.g. alex_dev)',
                    onChanged: _onUsernameChanged,
                    suffixIcon: _buildUsernameSuffixIcon(),
                  ),
                  if (_usernameError != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _usernameError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  if (_isUsernameAvailable == true) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'متاح! يمكنك استخدام اسم المستخدم هذا.',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ],

                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _emailController,
                    label: l10n.authEmailLabel,
                    hint: l10n.authEmailHint,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _passwordController,
                    label: l10n.authPasswordLabel,
                    obscureText: !_showPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _confirmPasswordController,
                    label: l10n.authConfirmPasswordLabel,
                    hint: l10n.authConfirmPasswordHint,
                    obscureText: !_showPassword,
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: l10n.authCreateAccount,
                    isLoading: _isLoading,
                    onPressed: _handleRegister,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.authAlreadyHaveAccount,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: Text(l10n.authSignInNow),
                      ),
                    ],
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
