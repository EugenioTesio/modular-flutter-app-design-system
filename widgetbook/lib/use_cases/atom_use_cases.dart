import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'use_case_frame.dart';

/// Use cases of the atoms: DsButton, DsTextField, and DsLoadingIndicator.
abstract final class AtomUseCases {
  /// Use cases of [DsButton], one per variant and state.
  static List<WidgetbookUseCase> get button => [
    WidgetbookUseCase(
      name: 'Primary',
      builder: (_) => const _ButtonUseCase(variant: DsButtonVariant.primary),
    ),
    WidgetbookUseCase(
      name: 'Secondary',
      builder: (_) => const _ButtonUseCase(variant: DsButtonVariant.secondary),
    ),
    WidgetbookUseCase(
      name: 'Tertiary',
      builder: (_) => const _ButtonUseCase(variant: DsButtonVariant.tertiary),
    ),
    WidgetbookUseCase(
      name: 'With icon',
      builder: (_) => const _ButtonUseCase(withIcon: true),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (_) => const _ButtonUseCase(enabled: false),
    ),
    WidgetbookUseCase(
      name: 'Loading',
      builder: (_) => const _ButtonUseCase(isLoading: true),
    ),
    WidgetbookUseCase(
      name: 'Expanded',
      builder: (_) => const _ButtonUseCase(expand: true),
    ),
  ];

  /// Use cases of [DsTextField], one per state.
  static List<WidgetbookUseCase> get textField => [
    WidgetbookUseCase(
      name: 'Label only',
      builder: (_) => const _TextFieldUseCase(),
    ),
    WidgetbookUseCase(
      name: 'Hint and helper',
      builder: (_) => const _TextFieldUseCase(
        hintText: 'name@example.com',
        helperText: 'We send the receipt here.',
      ),
    ),
    WidgetbookUseCase(
      name: 'Error',
      builder: (_) =>
          const _TextFieldUseCase(errorText: 'Enter a valid email address.'),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (_) => const _TextFieldUseCase(enabled: false),
    ),
    WidgetbookUseCase(
      name: 'Obscured',
      builder: (_) =>
          const _TextFieldUseCase(label: 'Password', obscureText: true),
    ),
    WidgetbookUseCase(
      name: 'Character counter',
      builder: (_) =>
          const _TextFieldUseCase(label: 'Reference', maxLength: 20),
    ),
  ];

  /// Use cases of [DsLoadingIndicator].
  static List<WidgetbookUseCase> get loadingIndicator => [
    WidgetbookUseCase(
      name: 'Default',
      builder: (_) => const _LoadingIndicatorUseCase(),
    ),
    WidgetbookUseCase(
      name: 'Large size',
      builder: (_) => const _LoadingIndicatorUseCase(size: DsIconSizeStep.lg),
    ),
  ];
}

final class _ButtonUseCase extends StatelessWidget {
  const _ButtonUseCase({
    this.variant = DsButtonVariant.primary,
    this.enabled = true,
    this.withIcon = false,
    this.isLoading = false,
    this.expand = false,
  });

  final DsButtonVariant variant;
  final bool enabled;
  final bool withIcon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final knobs = context.knobs;
    return UseCaseFrame(
      child: DsButton(
        label: knobs.string(label: 'label', initialValue: 'Transfer'),
        variant: knobs.object.dropdown(
          label: 'variant',
          options: DsButtonVariant.values,
          initialOption: variant,
          labelBuilder: (value) => value.name,
        ),
        icon: knobs.boolean(label: 'icon', initialValue: withIcon)
            ? Icons.send
            : null,
        isLoading: knobs.boolean(label: 'isLoading', initialValue: isLoading),
        expand: knobs.boolean(label: 'expand', initialValue: expand),
        onPressed: knobs.boolean(label: 'enabled', initialValue: enabled)
            ? () {}
            : null,
      ),
    );
  }
}

final class _TextFieldUseCase extends StatelessWidget {
  const _TextFieldUseCase({
    this.label = 'Email',
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.maxLength,
  });

  final String label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool obscureText;
  final int? maxLength;

  // TextInputType is not an enum, so the knob lists the common types by name.
  static final Map<TextInputType, String> _keyboardTypes = {
    TextInputType.text: 'text',
    TextInputType.emailAddress: 'emailAddress',
    TextInputType.number: 'number',
    TextInputType.phone: 'phone',
    TextInputType.url: 'url',
    TextInputType.multiline: 'multiline',
  };

  @override
  Widget build(BuildContext context) {
    final knobs = context.knobs;
    return UseCaseFrame(
      child: DsTextField(
        label: knobs.string(label: 'label', initialValue: label),
        hintText: knobs.stringOrNull(label: 'hintText', initialValue: hintText),
        helperText: knobs.stringOrNull(
          label: 'helperText',
          initialValue: helperText,
        ),
        errorText: knobs.stringOrNull(
          label: 'errorText',
          initialValue: errorText,
        ),
        enabled: knobs.boolean(label: 'enabled', initialValue: enabled),
        obscureText: knobs.boolean(
          label: 'obscureText',
          initialValue: obscureText,
        ),
        keyboardType: knobs.objectOrNull.dropdown(
          label: 'keyboardType',
          options: _TextFieldUseCase._keyboardTypes.keys.toList(),
          labelBuilder: (value) => _TextFieldUseCase._keyboardTypes[value]!,
        ),
        textInputAction: knobs.objectOrNull.dropdown(
          label: 'textInputAction',
          options: TextInputAction.values,
          labelBuilder: (value) => value.name,
        ),
        autofillHints: [
          ?knobs.objectOrNull.dropdown(
            label: 'autofillHints',
            options: const [
              AutofillHints.email,
              AutofillHints.password,
              AutofillHints.name,
              AutofillHints.telephoneNumber,
              AutofillHints.postalCode,
            ],
          ),
        ],
        maxLength: knobs.intOrNull.input(
          label: 'maxLength',
          initialValue: maxLength,
        ),
        textCapitalization: knobs.object.dropdown(
          label: 'textCapitalization',
          options: TextCapitalization.values,
          initialOption: TextCapitalization.none,
          labelBuilder: (value) => value.name,
        ),
        autocorrect: knobs.booleanOrNull(
          label: 'autocorrect',
          defaultToNull: true,
        ),
        enableSuggestions: knobs.booleanOrNull(
          label: 'enableSuggestions',
          defaultToNull: true,
        ),
      ),
    );
  }
}

final class _LoadingIndicatorUseCase extends StatelessWidget {
  const _LoadingIndicatorUseCase({this.size = DsIconSizeStep.md});

  final DsIconSizeStep size;

  @override
  Widget build(BuildContext context) {
    final knobs = context.knobs;
    return UseCaseFrame(
      child: DsLoadingIndicator(
        semanticsLabel: knobs.string(
          label: 'semanticsLabel',
          initialValue: 'Loading accounts',
        ),
        size: knobs.object.dropdown(
          label: 'size',
          options: DsIconSizeStep.values,
          initialOption: size,
          labelBuilder: (step) => step.name,
        ),
      ),
    );
  }
}
