import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A titled group of form fields.
class FormSection extends StatelessWidget {
  /// Creates a section with a [title], an optional [trailing] widget next to
  /// the title, and its [children].
  const FormSection({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  /// Section header.
  final String title;

  /// Optional widget shown at the end of the header row.
  final Widget? trailing;

  /// The fields of the section.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A text field bound to a draft value.
///
/// Uses [initialValue] and reports every change through [onChanged]. The
/// owning form is rebuilt with a new key when the draft is replaced, which
/// resets the initial value.
class AppTextField extends StatelessWidget {
  /// Creates a text field.
  ///
  /// [errorText] is shown below the field. [maxLength] shows a character
  /// counter and limits input. [numeric] shows a number keyboard and accepts
  /// digits only. [monospace] uses a code font, for JSON.
  const AppTextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.hintText,
    this.maxLength,
    this.minLines = 1,
    this.maxLines = 1,
    this.numeric = false,
    this.monospace = false,
    this.keyboardType,
  });

  /// Field label.
  final String label;

  /// Value when the field is created.
  final String initialValue;

  /// Called with the new text on every change.
  final ValueChanged<String> onChanged;

  /// Error shown below the field, or `null`.
  final String? errorText;

  /// Helper shown below the field when there is no error.
  final String? helperText;

  /// Hint shown when empty.
  final String? hintText;

  /// Maximum number of characters, or `null` for no limit.
  final int? maxLength;

  /// Minimum visible lines.
  final int minLines;

  /// Maximum visible lines.
  final int maxLines;

  /// Whether only digits are accepted.
  final bool numeric;

  /// Whether a monospace font is used.
  final bool monospace;

  /// Keyboard type override.
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType:
          keyboardType ??
          (numeric
              ? TextInputType.number
              : maxLines > 1
              ? TextInputType.multiline
              : TextInputType.text),
      inputFormatters: numeric
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      style: monospace
          ? const TextStyle(fontFamily: 'monospace', fontSize: 13)
          : null,
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 3,
        helperText: helperText,
        helperMaxLines: 2,
        hintText: hintText,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

/// A dropdown with a label, bound to [value].
class LabeledDropdown<T> extends StatelessWidget {
  /// Creates a dropdown that shows [items] using [labelOf].
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.helperText,
  });

  /// Field label.
  final String label;

  /// Selected value.
  final T value;

  /// Selectable values.
  final List<T> items;

  /// Returns the display text of a value.
  final String Function(T value) labelOf;

  /// Called with the newly selected value.
  final ValueChanged<T> onChanged;

  /// Helper shown below the field.
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        helperMaxLines: 2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: [
            for (final item in items)
              DropdownMenuItem<T>(value: item, child: Text(labelOf(item))),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}

/// A small error line, for errors that do not belong to a single field.
class InlineError extends StatelessWidget {
  /// Creates an error line showing [message].
  const InlineError(this.message, {super.key});

  /// The error message.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.error,
      ),
    );
  }
}
