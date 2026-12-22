import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../widgets/json_schema_view.dart';
import '../schema_editor_state.dart';

/// Menu lateral 2 — edição do item selecionado + JSON ao vivo (abas).
///
/// Pode ser recolhido: quando [collapsed] é true, exibe apenas ícones de ação
/// (expandir, limpar seleção, remover componente).
class InspectorRail extends StatefulWidget {
  const InspectorRail({
    super.key,
    required this.state,
    this.collapsed = false,
    this.onToggle,
  });

  final SchemaEditorState state;
  final bool collapsed;
  final VoidCallback? onToggle;

  static const width = 320.0;
  static const collapsedWidth = 56.0;
  static const collapseTooltip = 'Recolher painel do inspector';
  static const expandTooltip = 'Expandir painel do inspector';

  @override
  State<InspectorRail> createState() => _InspectorRailState();
}

class _InspectorRailState extends State<InspectorRail>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetWidth = widget.collapsed
        ? InspectorRail.collapsedWidth
        : InspectorRail.width;
    final ds = TrTheme.of(context);
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.base),
      curve: Curves.easeOutCubic,
      width: targetWidth,
      decoration: BoxDecoration(
        color: ds.colors.surface,
        border: Border(left: BorderSide(color: ds.colors.outlineVariant)),
        boxShadow: [ds.shadows.sm],
      ),
      // Layouta o conteúdo na largura-alvo e recorta durante a animação,
      // evitando overflows transitórios de RenderFlex.
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: targetWidth,
          maxWidth: targetWidth,
          child: SizedBox(width: targetWidth, child: _buildContent()),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final ds = TrTheme.of(context);
    return widget.collapsed
        ? _CollapsedInspectorRail(
            state: widget.state,
            onToggle: widget.onToggle,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 0, 0),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 20,
                      color: ds.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inspector',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: ds.colors.onSurface,
                            ),
                          ),
                          Text(
                            'Menu 2 · edição e JSON',
                            style: TextStyle(
                              fontSize: 11,
                              color: ds.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Limpar seleção',
                      onPressed: () => widget.state.clearSelection(),
                      icon: const Icon(Icons.deselect, size: 20),
                    ),
                    if (widget.onToggle != null)
                      IconButton(
                        tooltip: InspectorRail.collapseTooltip,
                        onPressed: widget.onToggle,
                        icon: const Icon(Icons.chevron_right, size: 22),
                      ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabs,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                tabs: const [
                  Tab(text: 'Componente'),
                  Tab(text: 'JSON'),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _ComponentInspectorTab(state: widget.state),
                    _LiveJsonTab(state: widget.state),
                  ],
                ),
              ),
            ],
          );
  }
}

/// Estado recolhido do inspector: apenas ícones essenciais.
class _CollapsedInspectorRail extends StatelessWidget {
  const _CollapsedInspectorRail({required this.state, this.onToggle});

  final SchemaEditorState state;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: IconButton(
              tooltip: InspectorRail.expandTooltip,
              icon: const Icon(Icons.chevron_left),
              onPressed: onToggle,
            ),
          ),
        ),
        Divider(height: 1, color: TrTheme.of(context).colors.outlineVariant),
        const SizedBox(height: 8),
        IconButton(
          tooltip: 'Limpar seleção',
          icon: const Icon(Icons.deselect, size: 20),
          onPressed: () => state.clearSelection(),
        ),
        ListenableBuilder(
          listenable: state.selectionChanged,
          builder: (context, _) {
            final selected = state.selectedWidgetId;
            if (selected == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: IconButton(
                tooltip: 'Remover componente',
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => state.removeWidget(selected),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ComponentInspectorTab extends StatelessWidget {
  const _ComponentInspectorTab({required this.state});

  final SchemaEditorState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        state,
        state.selectionChanged,
        state.propertiesChanged,
      ]),
      builder: (context, _) {
        final selected = state.selectedWidget;
        if (selected == null) {
          return const _EmptyInspector(
            icon: Icons.touch_app_outlined,
            message:
                'Toque em um bloco no device para editar propriedades aqui.',
          );
        }

        final definition = Schemas.manager.getDefinition(selected.type);
        final metas = _propertyMetas(definition, selected);
        final siblings = selected.parentId == null
            ? state.rootNodes
            : (state.findNodeById(selected.parentId!)?.children ??
                  const <WidgetNode>[]);
        final index = siblings.indexWhere((s) => s.id == selected.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                definition?.name ?? selected.type,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                selected.id,
                style: TextStyle(
                  fontSize: 11,
                  color: TrTheme.of(context).colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const _SectionLabel('Propriedades'),
              const SizedBox(height: 8),
              if (metas.isEmpty)
                Text(
                  'Sem propriedades editáveis neste componente.',
                  style: TextStyle(
                    fontSize: 13,
                    color: TrTheme.of(context).colors.onSurfaceVariant,
                  ),
                )
              else
                for (final meta in metas)
                  _PropertyEditor(
                    key: ValueKey('${selected.id}-${meta.key}'),
                    meta: meta,
                    value: selected.properties.containsKey(meta.key)
                        ? selected.properties[meta.key]
                        : (meta.defaultValue ??
                              definition?.properties?[meta.key]),
                    onChanged: (coerced) {
                      state.updateWidgetProperties(selected.id, {
                        meta.key: coerced,
                      });
                    },
                  ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: index > 0
                          ? () => _move(state, selected, -1, siblings)
                          : null,
                      icon: const Icon(Icons.arrow_upward, size: 16),
                      label: const Text('Subir'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: index >= 0 && index < siblings.length - 1
                          ? () => _move(state, selected, 1, siblings)
                          : null,
                      icon: const Icon(Icons.arrow_downward, size: 16),
                      label: const Text('Descer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => state.removeWidget(selected.id),
                style: FilledButton.styleFrom(
                  backgroundColor: TrTheme.of(context).colors.errorContainer,
                  foregroundColor: TrTheme.of(context).colors.onErrorContainer,
                  elevation: 0,
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Remover do device'),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Move o nó selecionado uma posição para cima/baixo entre os irmãos.
///
/// Alternativa acessível ao arrasto (WCAG 2.5.7): `reorderWidgets` espera os
/// índices no formato do `ReorderableListView`.
void _move(
  SchemaEditorState state,
  WidgetNode node,
  int delta,
  List<WidgetNode> siblings,
) {
  final index = siblings.indexWhere((s) => s.id == node.id);
  final target = index + delta;
  if (index < 0 || target < 0 || target >= siblings.length) return;
  state.reorderWidgets(
    index,
    delta < 0 ? target : target + 1,
    parentId: node.parentId,
  );
}

List<PropertyMeta> _propertyMetas(
  ComponentDefinition? definition,
  WidgetNode node,
) {
  final metas = <String, PropertyMeta>{};
  if (definition != null) {
    for (final meta in definition.propertySchema) {
      metas[meta.key] = meta;
    }
  }
  for (final entry in node.properties.entries) {
    metas.putIfAbsent(entry.key, () {
      final v = entry.value;
      if (v is num) {
        return PropertyMeta(
          key: entry.key,
          type: PropertyType.number,
          defaultValue: v,
        );
      }
      if (v is bool) {
        return PropertyMeta(
          key: entry.key,
          type: PropertyType.boolean,
          defaultValue: v,
        );
      }
      return PropertyMeta(
        key: entry.key,
        type: PropertyType.string,
        defaultValue: v,
      );
    });
  }
  return metas.values.toList();
}

/// Editor de uma propriedade: escolhe o controle adequado pelo [PropertyMeta].
class _PropertyEditor extends StatelessWidget {
  const _PropertyEditor({
    super.key,
    required this.meta,
    required this.value,
    required this.onChanged,
  });

  final PropertyMeta meta;
  final Object? value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final Widget control;
    switch (meta.type) {
      case PropertyType.number:
        if (meta.min != null && meta.max != null) {
          control = _NumberSliderField(
            meta: meta,
            value: _asNumber(value, meta),
            onChanged: onChanged,
          );
        } else {
          control = _TextPropertyField(
            meta: meta,
            initialValue: _formatValue(value ?? meta.defaultValue),
            onChanged: onChanged,
          );
        }
      case PropertyType.choice:
        control = _ChoicePropertyField(
          meta: meta,
          value: value?.toString() ?? meta.defaultValue?.toString() ?? '',
          onChanged: onChanged,
        );
      case PropertyType.boolean:
        control = _BooleanPropertyField(
          meta: meta,
          value: value == true,
          onChanged: onChanged,
        );
      case PropertyType.string:
        control = _TextPropertyField(
          meta: meta,
          initialValue:
              value?.toString() ?? meta.defaultValue?.toString() ?? '',
          onChanged: onChanged,
        );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          control,
          if (meta.help != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                meta.help!,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }
}

class _NumberSliderField extends StatefulWidget {
  const _NumberSliderField({
    required this.meta,
    required this.value,
    required this.onChanged,
  });

  final PropertyMeta meta;
  final num value;
  final ValueChanged<Object?> onChanged;

  @override
  State<_NumberSliderField> createState() => _NumberSliderFieldState();
}

class _NumberSliderFieldState extends State<_NumberSliderField> {
  late num _local;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _local = widget.value;
  }

  @override
  void didUpdateWidget(covariant _NumberSliderField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sincroniza com o estado externo apenas quando não está arrastando.
    if (!_dragging && oldWidget.value != widget.value) {
      _local = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = widget.meta;
    final min = meta.min!.toDouble();
    final max = meta.max!.toDouble();
    final clamped = _local.clamp(meta.min!, meta.max!);
    final divisions = math.max(1, (max - min).round());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                meta.displayLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              _formatValue(clamped),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.blue.shade700,
              ),
            ),
          ],
        ),
        Slider(
          value: clamped.toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          label: _formatValue(clamped),
          // Atualiza só o estado local durante o arraste (sem tocar na árvore).
          onChanged: (v) => setState(() {
            _dragging = true;
            _local = v;
          }),
          // Commit único ao soltar: 1 rebuild do nó em vez de N.
          onChangeEnd: (v) {
            _dragging = false;
            widget.onChanged(v);
          },
        ),
      ],
    );
  }
}

class _ChoicePropertyField extends StatelessWidget {
  const _ChoicePropertyField({
    required this.meta,
    required this.value,
    required this.onChanged,
  });

  final PropertyMeta meta;
  final String value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = meta.options ?? const <String>[];
    final selected = options.contains(value) ? value : null;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: meta.displayLabel,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isDense: true,
          isExpanded: true,
          hint: Text(
            'Selecione…',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          items: [
            for (final option in options)
              DropdownMenuItem<String>(
                value: option,
                child: Text(option, style: const TextStyle(fontSize: 13)),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _BooleanPropertyField extends StatelessWidget {
  const _BooleanPropertyField({
    required this.meta,
    required this.value,
    required this.onChanged,
  });

  final PropertyMeta meta;
  final bool value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(
        meta.displayLabel,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _TextPropertyField extends StatefulWidget {
  const _TextPropertyField({
    required this.meta,
    required this.initialValue,
    required this.onChanged,
  });

  final PropertyMeta meta;
  final String initialValue;
  final ValueChanged<Object?> onChanged;

  @override
  State<_TextPropertyField> createState() => _TextPropertyFieldState();
}

class _TextPropertyFieldState extends State<_TextPropertyField> {
  static const _commitDebounce = Duration(milliseconds: 180);

  late final TextEditingController _controller;
  Timer? _debounce;
  Object? _pending;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _TextPropertyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        _controller.text != widget.initialValue) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String raw) {
    try {
      final coerced = widget.meta.coerce(raw);
      if (_errorText != null) {
        setState(() => _errorText = null);
      }
      // Debounce: não reconstrói o canvas a cada tecla digitada.
      _pending = coerced;
      _debounce?.cancel();
      _debounce = Timer(_commitDebounce, _commit);
    } on FormatException catch (e) {
      _debounce?.cancel();
      setState(() => _errorText = e.message);
    }
  }

  void _commit() {
    final value = _pending;
    if (value == null) return;
    _pending = null;
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: widget.meta.type == PropertyType.number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: widget.meta.displayLabel,
        isDense: true,
        border: const OutlineInputBorder(),
        errorText: _errorText,
      ),
      onChanged: _handleChanged,
      onSubmitted: (_) {
        _debounce?.cancel();
        _commit();
      },
    );
  }
}

num _asNumber(Object? value, PropertyMeta meta) {
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value.replaceAll(',', '.'));
    if (parsed != null) return parsed;
  }
  if (meta.defaultValue is num) return meta.defaultValue! as num;
  return meta.min ?? 0;
}

String _formatValue(Object? value) {
  if (value is num) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }
  return value?.toString() ?? '';
}

class _LiveJsonTab extends StatefulWidget {
  const _LiveJsonTab({required this.state});

  final SchemaEditorState state;

  @override
  State<_LiveJsonTab> createState() => _LiveJsonTabState();
}

class _LiveJsonTabState extends State<_LiveJsonTab> {
  static const _debounceDuration = Duration(milliseconds: 300);

  Timer? _debounce;
  late Map<String, dynamic> _schema;

  @override
  void initState() {
    super.initState();
    _schema = widget.state.toSchema();
    widget.state.addListener(_scheduleRefresh);
    widget.state.propertiesChanged.addListener(_scheduleRefresh);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.state.removeListener(_scheduleRefresh);
    widget.state.propertiesChanged.removeListener(_scheduleRefresh);
    super.dispose();
  }

  /// Re-serializa no máximo a cada 300 ms (evita custo por tecla).
  void _scheduleRefresh() {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () {
      if (!mounted) return;
      setState(() => _schema = widget.state.toSchema());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Schema gerado em tempo real',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: TrTheme.of(context).colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: JsonSchemaView(value: _schema)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
        color: ds.colors.onSurfaceVariant,
      ),
    );
  }
}

class _EmptyInspector extends StatelessWidget {
  const _EmptyInspector({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: ds.colors.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ds.colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
