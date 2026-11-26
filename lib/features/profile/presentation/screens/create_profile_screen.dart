import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';
import '../../application/profile_providers.dart';

class CreateProfileScreen extends ConsumerStatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  ConsumerState<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends ConsumerState<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _specializationController = TextEditingController();
  final _bioController = TextEditingController();

  File? _avatar;
  bool _isSubmitting = false;
  bool? _usernameAvailable;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.dispose();
    _fullNameController.dispose();
    _specializationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _debounce?.cancel();
    setState(() => _usernameAvailable = null);
    if (value.trim().length < 3) return;
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final result = await ref
          .read(profileRepositoryProvider)
          .isUsernameAvailable(value.trim());
      if (!mounted) return;
      if (result case ApiSuccess(:final data)) {
        setState(() => _usernameAvailable = data);
      }
    });
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked != null) setState(() => _avatar = File(picked.path));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final repo = ref.read(profileRepositoryProvider);

    final usernameResult = await repo.updateUsername(
      _usernameController.text.trim(),
    );
    if (usernameResult case ApiError(:final failure)) {
      _showError(failure, l10n);
      setState(() => _isSubmitting = false);
      return;
    }

    final createResult = await repo.createProfile(
      fullName: _fullNameController.text.trim(),
      specialization: _specializationController.text.trim(),
      bio: _bioController.text.trim(),
      profilePicture: _avatar,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    switch (createResult) {
      case ApiSuccess(data: final newToken):
        final session = ref.read(sessionControllerProvider);
        if (session is SessionAuthenticated && newToken.isNotEmpty) {
          await ref
              .read(sessionControllerProvider.notifier)
              .setAuthenticated(accessToken: newToken, userId: session.userId);
        }
        ref.invalidate(myProfileProvider);
        if (mounted) context.go(AppRoutes.home);
      case ApiError(:final failure):
        _showError(failure, l10n);
    }
  }

  void _showError(ApiFailure failure, AppLocalizations l10n) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(failure.detail ?? l10n.commonSomethingWentWrong)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.profileCreateTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.profileCreateSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.15,
                          ),
                          backgroundImage: _avatar != null
                              ? FileImage(_avatar!)
                              : null,
                          child: _avatar == null
                              ? const Icon(
                                  Icons.add_a_photo_outlined,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _usernameController,
                      label: l10n.profileUsernameLabel,
                      hint: l10n.profileUsernameHint,
                      onChanged: _onUsernameChanged,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? l10n.commonRequiredField
                          : null,
                    ),
                    if (_usernameAvailable != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _usernameAvailable!
                            ? l10n.profileUsernameAvailable
                            : l10n.profileUsernameTaken,
                        style: TextStyle(
                          fontSize: 12,
                          color: _usernameAvailable!
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _fullNameController,
                      label: l10n.profileDisplayNameLabel,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.commonRequiredField
                          : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _specializationController,
                      label: l10n.profileSpecializationLabel,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _bioController,
                      label: l10n.profileBioLabel,
                      hint: l10n.profileBioHint,
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      label: l10n.profileContinue,
                      isLoading: _isSubmitting,
                      onPressed: _submit,
                    ),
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
