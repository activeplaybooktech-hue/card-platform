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
    this.errorMaxLines = 3,
    this.helperMaxLines = 3,
    this.showLabel = true,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.maxLength,
    this.showCounter = true,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final String? helperText;
  final int errorMaxLines;
  final int helperMaxLines;
  final bool showLabel;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool showCounter;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final Widget field = TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: showLabel ? label : null,
        errorText: errorText,
        errorMaxLines: errorMaxLines,
        helperText: helperText,
        helperMaxLines: helperMaxLines,
        hintText: hintText,
        counterText: showCounter ? null : '',
        prefixIcon: prefixIcon,
      ),
    );
    return showLabel
        ? field
        : Semantics(textField: true, label: label, child: field);
  }
}

final class ApOtpField extends StatelessWidget {
  const ApOtpField({
    required this.label,
    this.length,
    this.controller,
    this.errorText,
    this.helperText,
    this.hintText,
    this.showLabelAbove = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final int? length;
  final TextEditingController? controller;
  final String? errorText;
  final String? helperText;
  final String? hintText;
  final bool showLabelAbove;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final Widget field = ApTextField(
      label: label,
      showLabel: !showLabelAbove,
      controller: controller,
      errorText: errorText,
      helperText: helperText,
      hintText: hintText,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const <String>[AutofillHints.oneTimeCode],
      maxLength: length,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      prefixIcon: prefixIcon,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
    );
    if (!showLabelAbove) {
      return field;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: ApSpacing.cardSmall / 2),
        field,
      ],
    );
  }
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
    this.enabled = true,
    this.helperText,
    this.errorText,
    this.hintText,
    super.key,
  });

  final String label;
  final Map<String, String> items;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final bool enabled;
  final String? helperText;
  final String? errorText;
  final String? hintText;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      hintText: hintText,
      helperMaxLines: 3,
      errorMaxLines: 3,
    ),
    items: <DropdownMenuItem<String>>[
      for (final MapEntry<String, String> item in items.entries)
        DropdownMenuItem<String>(value: item.key, child: Text(item.value)),
    ],
    onChanged: enabled ? onChanged : null,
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
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    ),
  );
}

final class ApSwitch extends StatelessWidget {
  const ApSwitch({
    required this.label,
    required this.value,
    this.description,
    this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final String? description;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: description == null ? null : Text(description!),
      value: value,
      onChanged: onChanged,
    ),
  );
}

final class ApRadioOption<T> {
  const ApRadioOption({
    required this.value,
    required this.label,
    this.description,
  });

  final T value;
  final String label;
  final String? description;
}

final class ApRadioGroup<T> extends StatelessWidget {
  const ApRadioGroup({
    required this.label,
    required this.options,
    required this.value,
    this.onChanged,
    this.helperText,
    this.errorText,
    this.columns,
    this.showDescriptions = false,
    super.key,
  });

  final String label;
  final List<ApRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? helperText;
  final String? errorText;
  final int? columns;
  final bool showDescriptions;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ApColorTokens.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: ApSpacing.cardSmall / 2),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int? requestedColumns = columns;
            final double optionSpacing =
                requestedColumns != null && requestedColumns >= 3
                ? ApSpacing.cardSmall
                : ApSpacing.ctaGap;
            final double? optionWidth =
                requestedColumns == null || requestedColumns < 1
                ? null
                : (constraints.maxWidth -
                          (optionSpacing * (requestedColumns - 1))) /
                      requestedColumns;
            return Wrap(
              spacing: optionSpacing,
              runSpacing: ApSpacing.ctaGap,
              children: <Widget>[
                for (final ApRadioOption<T> option in options)
                  SizedBox(
                    width: optionWidth,
                    child: ChoiceChip(
                      showCheckmark: false,
                      labelPadding: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ApSpacing.cardSmall / 2,
                        vertical: ApSpacing.cardSmall / 2,
                      ),
                      label: SizedBox(
                        width: double.infinity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if ((columns ?? 0) > 1)
                              SizedBox(
                                height: 18,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    option.label,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              )
                            else
                              Text(
                                option.label,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                              ),
                            if (showDescriptions)
                              if (option.description
                                  case final String description) ...<Widget>[
                                const SizedBox(height: ApSpacing.cardSmall / 4),
                                if ((columns ?? 0) > 1)
                                  SizedBox(
                                    height: 16,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        description,
                                        maxLines: 1,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    description,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                              ],
                          ],
                        ),
                      ),
                      selected: option.value == value,
                      onSelected: onChanged == null
                          ? null
                          : (bool selected) {
                              if (selected) {
                                onChanged!(option.value);
                              }
                            },
                    ),
                  ),
              ],
            );
          },
        ),
        if (errorText case final String message) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApInlineFieldError(message: message),
        ] else if (helperText case final String message) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall / 2),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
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
