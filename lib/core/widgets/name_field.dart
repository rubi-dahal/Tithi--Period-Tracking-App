import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// The "What should we call you?" field, shared by onboarding and Settings.
/// The keyboard is asked not to learn from it, and no autofill service is
/// offered the name.
class NameField extends StatelessWidget {
  const NameField({required this.controller, this.onDone, super.key});

  final TextEditingController controller;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      key: const Key('nameField'),
      controller: controller,
      maxLength: AppSettings.maxNameLength,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      onSubmitted: (_) => onDone?.call(),
      decoration: InputDecoration(
        labelText: l10n.nameLabel,
        helperText: l10n.nameHelper,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
