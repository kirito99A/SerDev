import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/profile_providers.dart';
import '../../data/profile_models.dart';

class EditSocialLinksSheet extends ConsumerStatefulWidget {
  const EditSocialLinksSheet({super.key, required this.links});
  final SocialLinks links;

  @override
  ConsumerState<EditSocialLinksSheet> createState() =>
      _EditSocialLinksSheetState();
}

class _EditSocialLinksSheetState extends ConsumerState<EditSocialLinksSheet> {
  late final _gitHubController = TextEditingController(
    text: widget.links.gitHubUrl ?? '',
  );
  late final _linkedInController = TextEditingController(
    text: widget.links.linkedInUrl ?? '',
  );
  late final _facebookController = TextEditingController(
    text: widget.links.facebookUrl ?? '',
  );
  late final _xController = TextEditingController(
    text: widget.links.xUrl ?? '',
  );
  late final _websiteController = TextEditingController(
    text: widget.links.website ?? '',
  );

  bool _isSaving = false;

  @override
  void dispose() {
    _gitHubController.dispose();
    _linkedInController.dispose();
    _facebookController.dispose();
    _xController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .updateSocialLinks(
          SocialLinks(
            gitHubUrl: _gitHubController.text.trim(),
            linkedInUrl: _linkedInController.text.trim(),
            facebookUrl: _facebookController.text.trim(),
            xUrl: _xController.text.trim(),
            website: _websiteController.text.trim(),
          ),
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
              l10n.profileSocialLinksTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _gitHubController,
              label: 'GitHub',
              prefixIcon: const Icon(Icons.code),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _linkedInController,
              label: 'LinkedIn',
              prefixIcon: const Icon(Icons.business_center_outlined),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _xController,
              label: 'X',
              prefixIcon: const Icon(Icons.alternate_email),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _facebookController,
              label: 'Facebook',
              prefixIcon: const Icon(Icons.facebook_outlined),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _websiteController,
              label: 'Website',
              prefixIcon: const Icon(Icons.link),
              keyboardType: TextInputType.url,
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
