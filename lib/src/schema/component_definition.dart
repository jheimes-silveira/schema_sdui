import 'dart:async';

import 'package:flutter/material.dart';

import '../models/widget_node.dart';

/// Signature for the function that builds a widget from data and children.
typedef ComponentBuilder = Widget Function(
  BuildContext context,
  WidgetNode node,
  List<Widget> children, {
  Object? data,
});

/// Tipo de um valor editável de propriedade de componente.
enum PropertyType { string, number, boolean, choice }

/// Metadados de uma propriedade editável no inspector do editor.
///
/// Permite que o editor renderize o controle adequado (slider, dropdown,
/// switch, campo de texto) e faça coerção/validação sem heurísticas
/// hardcoded por nome de chave.
class PropertyMeta {
  const PropertyMeta({
    required this.key,
    this.label,
    this.type = PropertyType.string,
    this.min,
    this.max,
    this.options,
    this.defaultValue,
    this.help,
  });

  /// Chave usada em `WidgetNode.properties`.
  final String key;

  /// Rótulo exibido no inspector (usa [key] quando ausente).
  final String? label;

  final PropertyType type;

  /// Limites para [PropertyType.number].
  final num? min;
  final num? max;

  /// Opções válidas para [PropertyType.choice].
  final List<String>? options;

  /// Valor padrão aplicado quando a chave ainda não está no nó.
  final Object? defaultValue;

  /// Texto de ajuda opcional exibido no inspector.
  final String? help;

  String get displayLabel => label ?? key;

  /// Converte [raw] para o tipo desta propriedade.
  ///
  /// Lança [FormatException] com mensagem amigável quando o valor é inválido.
  Object? coerce(Object? raw) {
    switch (type) {
      case PropertyType.string:
        return raw?.toString() ?? '';
      case PropertyType.number:
        num? value;
        if (raw is num) {
          value = raw;
        } else if (raw is String) {
          value = num.tryParse(raw.replaceAll(',', '.'));
        }
        if (value == null) {
          throw FormatException(
            '"${displayLabel}" precisa ser um número (recebido: "$raw").',
          );
        }
        if (min != null && value < min!) {
          throw FormatException(
            '"${displayLabel}" deve ser no mínimo ${_fmt(min!)}.',
          );
        }
        if (max != null && value > max!) {
          throw FormatException(
            '"${displayLabel}" deve ser no máximo ${_fmt(max!)}.',
          );
        }
        return value;
      case PropertyType.boolean:
        if (raw is bool) return raw;
        if (raw is String) {
          final normalized = raw.trim().toLowerCase();
          if (normalized == 'true' ||
              normalized == 'sim' ||
              normalized == '1') {
            return true;
          }
          if (normalized == 'false' ||
              normalized == 'nao' ||
              normalized == 'não' ||
              normalized == '0') {
            return false;
          }
        }
        throw FormatException(
          '"${displayLabel}" precisa ser verdadeiro ou falso.',
        );
      case PropertyType.choice:
        final text = raw?.toString() ?? '';
        if (options != null && !options!.contains(text)) {
          throw FormatException(
            '"${displayLabel}" deve ser uma das opções: ${options!.join(', ')}.',
          );
        }
        return text;
    }
  }

  static String _fmt(num value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}

/// Defines a component that can be used in the schema editor and renderer.
abstract class ComponentDefinition {
  /// Unique identifier for the component type (e.g., 'container').
  String get type;

  /// Human-readable name in the palette.
  String get name;

  /// Short description of the component.
  String get description;

  /// Indicates whether this component can contain other widgets.
  bool get acceptsChildren;

  /// The actual builder function that returns the Flutter widget.
  ComponentBuilder get builder;

  /// Default properties for this component type.
  ///
  /// These properties are copied to the [WidgetNode] when it's created.
  Map<String, dynamic>? get properties => null;

  /// Schema das propriedades editáveis no inspector do editor.
  ///
  /// O padrão deriva de [properties], inferindo o tipo pelo valor default.
  /// Componentes que querem limites, opções (choice) ou rótulos amigáveis
  /// devem sobrescrever este getter.
  List<PropertyMeta> get propertySchema {
    final defaults = properties;
    if (defaults == null) return const [];
    return [
      for (final entry in defaults.entries) _inferMeta(entry.key, entry.value),
    ];
  }

  static PropertyMeta _inferMeta(String key, Object? value) {
    if (value is num) {
      return PropertyMeta(
        key: key,
        type: PropertyType.number,
        defaultValue: value,
      );
    }
    if (value is bool) {
      return PropertyMeta(
        key: key,
        type: PropertyType.boolean,
        defaultValue: value,
      );
    }
    return PropertyMeta(
      key: key,
      type: PropertyType.string,
      defaultValue: value,
    );
  }

  /// Initializes the component.
  ///
  /// Called exactly once when the component is inserted into the tree (controller's initState).
  /// Use this method to perform initial setup, API calls, or register listeners.
  ///
  /// To update the component's UI, use [SchemaComponentController.dispatchDataById].
  Future<void> onInit(BuildContext context, WidgetNode node) async {}

  /// Handles actions sent by the App Host or other components.
  ///
  /// Returns a [FutureOr] with the result of the action.
  FutureOr<Object?> onReceiveAction(
    BuildContext context,
    WidgetNode node,
    String action,
    Object? data,
  ) => null;

  /// Called when the component's controller is disposed (nó desmontado).
  ///
  /// Use para cancelar timers, subscriptions, controllers e outros recursos
  /// que manteriam trabalho vivo depois que o componente saiu da árvore.
  void onDispose(WidgetNode node) {}
}
