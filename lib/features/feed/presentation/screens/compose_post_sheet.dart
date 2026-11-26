import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/feed_controller.dart';

/// Text-only post composer — the backend has no media-upload path wired
/// into `POST Posts` from the client yet, and there's no Communities
/// feature in the app, so this only supports posting to one's own profile.
class ComposePostSheet extends ConsumerStatefulWidget {
  const ComposePostSheet({super.key});

  @override
  ConsumerState<ComposePostSheet> createState() => _ComposePostSheetState();
}

class _ComposePostSheetState extends ConsumerState<ComposePostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    ApiResult<void>? result;
    try {
      result = await ref
          .read(feedControllerProvider.notifier)
          .createPost(
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
          );
    } catch (e) {
      // `createPost`/`guardApiCall` already convert any exception into an
      // `ApiError`, but this is a last-resort net so a genuinely
      // unexpected throw still surfaces as a snackbar instead of crashing
      // to the red/black error overlay.
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.commonSomethingWentWrong)));
      return;
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    switch (result) {
      case ApiSuccess():
        Navigator.of(context).pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.feedPostPublished)));
      case ApiError(:final failure):
        final message = failure.kind == ApiFailureKind.notFound
            ? l10n.feedPostCreateNotFound
            : failure.debugMessage;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.feedComposeTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _titleController,
              label: l10n.feedPostTitleLabel,
              hint: l10n.feedPostTitleHint,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.commonRequiredField
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _contentController,
              label: l10n.feedPostContentLabel,
              hint: l10n.feedPostContentHint,
              maxLines: 5,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.commonRequiredField
                  : null,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: l10n.feedPublish,
              isLoading: _isSubmitting,
              onPressed: _publish,
            ),
          ],
        ),
      ),
    );
  }
}
