import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Standard labeled Caretendy [TextFormField] with visible external label,
/// reserved helper/error space to prevent layout jumps, and `forceErrorText`
/// support for server validation errors.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.forceErrorText,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.autofillHints,
    this.autovalidateMode = AutovalidateMode.onUserInteractionIfError,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.maxLines = 1,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.onTap,
    this.textStyle,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? forceErrorText;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final AutovalidateMode autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final int maxLines;
  final bool isRequired;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final VoidCallback? onTap;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                '*',
                style: AppTypography.labelLarge.copyWith(
                  color: colors.stateError,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          forceErrorText: forceErrorText,
          onSaved: onSaved,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          autovalidateMode: autovalidateMode,
          inputFormatters: inputFormatters,
          maxLines: obscureText ? 1 : maxLines,
          enabled: enabled,
          readOnly: readOnly,
          obscureText: obscureText,
          onTap: onTap,
          style:
              textStyle ??
              AppTypography.body.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText ?? ' ',
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            prefixText: prefixText,
            prefixStyle: AppTypography.body.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Password input with accessible show/hide visibility toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.label = 'Password',
    this.controller,
    this.focusNode,
    this.hintText = 'Enter your password',
    this.helperText,
    this.forceErrorText,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.onFieldSubmitted,
    this.textInputAction = TextInputAction.done,
    this.autofillHints,
    this.isNewPassword = false,
    this.isRequired = true,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? forceErrorText;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool isNewPassword;
  final bool isRequired;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      helperText: widget.helperText,
      forceErrorText: widget.forceErrorText,
      validator: widget.validator,
      onSaved: widget.onSaved,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints:
          widget.autofillHints ??
          (widget.isNewPassword
              ? const [AutofillHints.newPassword]
              : const [AutofillHints.password]),
      obscureText: _obscure,
      isRequired: widget.isRequired,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

/// Search field for filtering asset lists (non-Form search control).
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    this.hintText = 'Search assets...',
    this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: AppTypography.body.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: colors.textSecondary,
              size: 20,
            ),
            suffixIcon: value.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                      onClear?.call();
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      color: colors.textSecondary,
                      size: 18,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// Currency input defaulting to IDR (`Rp `) with tabular numerals.
class MoneyInputField extends StatelessWidget {
  const MoneyInputField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.currencyPrefix = 'Rp ',
    this.hintText = '0',
    this.helperText,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.isRequired = false,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String currencyPrefix;
  final String hintText;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppTextField(
      label: label,
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      helperText: helperText,
      validator: validator,
      onSaved: onSaved,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      isRequired: isRequired,
      prefixText: currencyPrefix,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      textStyle: AppTypography.tabular(
        AppTypography.body.copyWith(color: colors.textPrimary),
      ),
    );
  }
}

/// Read-only date selector opening Material's date picker with formatted date.
class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.firstDate,
    this.lastDate,
    this.hintText = 'Select date',
    this.helperText,
    this.validator,
    this.isRequired = false,
  });

  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String hintText;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final bool isRequired;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: firstDate ?? DateTime(1990),
      lastDate: lastDate ?? DateTime(now.year + 25),
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final formatted = selectedDate != null
        ? DateFormat.yMMMMd('en_US').format(selectedDate!)
        : '';

    return FormField<String>(
      initialValue: formatted,
      validator: validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.labelLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isRequired) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '*',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.stateError,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              button: true,
              label: '$label, ${formatted.isEmpty ? hintText : formatted}',
              child: InkWell(
                borderRadius: AppRadius.control,
                onTap: () async {
                  await _pickDate(context);
                  if (selectedDate != null) {
                    state.didChange(
                      DateFormat.yMMMMd('en_US').format(selectedDate!),
                    );
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    hintText: hintText,
                    helperText: helperText ?? ' ',
                    errorText: state.errorText,
                    suffixIcon: Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
                  isEmpty: formatted.isEmpty,
                  child: Text(
                    formatted,
                    style: AppTypography.tabular(
                      AppTypography.body.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
