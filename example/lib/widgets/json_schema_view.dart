import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

/// Adaptador read-only para exibir JSON de schema na vitrine.
///
/// A TECH_SPEC cita `TrJsonView`; na versão atual do `trama_ui` (0.1.1) usamos
/// texto formatado com tokens do tema até o componente estar disponível.
class JsonSchemaView extends StatelessWidget {
  const JsonSchemaView({super.key, required this.value, this.readOnly = true});

  final Object? value;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    if (value == null) {
      return Text(
        '—',
        style: ds.typography.bodyMedium.copyWith(
          color: ds.colors.onSurfaceVariant,
        ),
      );
    }

    final encoded = const JsonEncoder.withIndent('  ').convert(value);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: ds.colors.surfaceContainerHighest,
        borderRadius: ds.borderRadius.md,
        border: Border.all(color: ds.colors.outlineVariant),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(ds.spacing.md),
        child: SelectableText(
          encoded,
          style: ds.typography.bodySmall.copyWith(
            fontFamily: 'monospace',
            height: 1.35,
          ),
        ),
      ),
    );
  }
}
