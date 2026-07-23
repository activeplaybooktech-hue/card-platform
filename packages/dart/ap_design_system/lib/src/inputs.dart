import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'foundations.dart';
import 'tokens.dart';

class ApTextField extends StatelessWidget {
  const ApTextField({
    required this.label,
    this.controller,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final String? helperText;
  final bool enabled;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
    maxLength: maxLength,
    decoration: InputDecoration(
      labelText: label,
      errorText: errorText,
      helperText: helperText,
      prefixIcon: prefixIcon,
    ),
  );
}

final class ApOtpField extends StatelessWidget {
  const ApOtpField({
    required this.label,
    required this.length,
    this.controller,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final String label;
  final int length;
  final TextEditingController? controller;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) => ApTextField(
    label: label,
    controller: controller,
    errorText: errorText,
    enabled: enabled,
    keyboardType: TextInputType.number,
    maxLength: length,
    inputFormatters: <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ],
  );
}

final class ApSearchField extends StatelessWidget {
  const ApSearchField({
    required this.label,
    required this.iconSemanticLabel,
    this.controller,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String iconSemanticLabel;
  final TextEditingController? controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) => ApTextField(
    label: label,
    controller: controller,
    enabled: enabled,
    prefixIcon: ApIcon(ApIcons.search, semanticLabel: iconSemanticLabel),
  );
}

final class ApSelectField extends StatelessWidget {
  const ApSelectField({
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final Map<String, String> items;
  final String? value;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: <DropdownMenuItem<String>>[
      for (final MapEntry<String, String> item in items.entries)
        DropdownMenuItem<String>(value: item.key, child: Text(item.value)),
    ],
    onChanged: onChanged,
  );
}

final class ApCheckbox extends StatelessWidget {
  const ApCheckbox({
    required this.label,
    required this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: value,
    onChanged: onChanged,
  );
}

final class ApSwitch extends StatelessWidget {
  const ApSwitch({
    required this.label,
    required this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: value,
    onChanged: onChanged,
  );
}

final class ApRadioOption<T> {
  const ApRadioOption({required this.value, required this.label});

  final T value;
  final String label;
}

final class ApRadioGroup<T> extends StatelessWidget {
  const ApRadioGroup({
    required this.label,
    required this.options,
    required this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final List<ApRadioOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    child: Wrap(
      spacing: ApSpacing.ctaGap,
      runSpacing: ApSpacing.ctaGap,
      children: <Widget>[
        for (final ApRadioOption<T> option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == value,
            onSelected: onChanged == null
                ? null
                : (bool selected) {
                    if (selected) {
                      onChanged!(option.value);
                    }
                  },
          ),
      ],
    ),
  );
}

final class ApFormSection extends StatelessWidget {
  const ApFormSection({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    header: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: ApSpacing.cardSmall),
        ...children,
      ],
    ),
  );
}

final class ApInlineFieldError extends StatelessWidget {
  const ApInlineFieldError({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
