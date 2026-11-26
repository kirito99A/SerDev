import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/profile_providers.dart';
import '../../data/profile_models.dart';

class EditBasicInfoSheet extends ConsumerStatefulWidget {
  const EditBasicInfoSheet({super.key, required this.detail});
  final ProfileDetail detail;

  @override
  ConsumerState<EditBasicInfoSheet> createState() => _EditBasicInfoSheetState();
}

class _EditBasicInfoSheetState extends ConsumerState<EditBasicInfoSheet> {
  late final _fullNameController = TextEditingController(
    text: widget.detail.fullName,
  );
  late final _specializationController = TextEditingController(
    text: widget.detail.specialization ?? '',
  );
  late final _bioController = TextEditingController(
    text: widget.detail.bio ?? '',
  );
  late final _locationController = TextEditingController(
    text: widget.detail.location ?? '',
  );

  bool _isSaving = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _specializationController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .updateBasicInformation(
          fullName: _fullNameController.text.trim(),
          specialization: _specializationController.text.trim(),
          bio: _bioController.text.trim(),
          location: _locationController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (result) {
      case ApiSuccess():
        Navigator.of(context).pop();
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.detail ?? l10n.commonSomethingWentWrong),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.profileEditTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _fullNameController,
              label: l10n.profileDisplayNameLabel,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _specializationController,
              label: l10n.profileSpecializationLabel,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _bioController,
              label: l10n.profileBioLabel,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _locationController,
              label: l10n.profileLocationLabel,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: l10n.commonSave,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
