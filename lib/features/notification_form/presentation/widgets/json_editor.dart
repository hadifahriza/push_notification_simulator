import 'package:material_ui/material_ui.dart';

import '../../../../core/strings.dart';
import '../../../../core/validators.dart';
import 'form_fields.dart';

/// A multi-line JSON object editor with live syntax validation.
///
/// Shows the parser error as soon as the content is invalid, or
/// [Strings.jsonValid] when it parses. [errorText] (from form validation)
/// takes precedence, for example to report a missing required value.
class JsonEditor extends StatelessWidget {
  /// Creates an editor.
  const JsonEditor({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onFormat,
    this.errorText,
  });

  /// Field label.
  final String label;

  /// Current JSON text.
  final String value;

  /// Called with the new text on every change.
  final ValueChanged<String> onChanged;

  /// Called when the user asks to pretty-print the JSON.
  final VoidCallback onFormat;

  /// Error from form validation, or `null`.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final liveError = value.trim().isEmpty
        ? null
        : Validators.jsonObject(value);
    final isValid = value.trim().isNotEmpty && liveError == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: label,
          initialValue: value,
          onChanged: onChanged,
          minLines: 4,
          maxLines: 10,
          monospace: true,
          hintText: '{\n  "key": "value"\n}',
          keyboardType: TextInputType.multiline,
          errorText: errorText ?? liveError,
          helperText: isValid ? Strings.jsonValid : null,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: isValid ? onFormat : null,
            icon: const Icon(Icons.format_align_left, size: 18),
            label: const Text(Strings.formatJson),
          ),
        ),
      ],
    );
  }
}
