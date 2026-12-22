import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../support/cancelable_delay.dart';
import '../test_repository.dart';
import '../widgets/editorial/editorial_media_frame.dart';

/// Componente de Action Card
/// Um card com imagem, título e botões de ação.
/// Agora integrado com o sistema de Ações e Eventos da Etapa 9.
class ActionCardComponent extends ComponentDefinition {
  @override
  String get type => 'action_card';
  @override
  String get name => 'Card de Ação';
  @override
  String get description => 'Card com imagem e botões interativos';
  @override
  bool get acceptsChildren => false;

  @override
  Future<void> onInit(BuildContext context, WidgetNode node) async {
    final data = await delayForNode(
      node.id,
      const Duration(milliseconds: 500),
      TestRepository.payload,
    );
    if (data == null) return; // cancelado (componente desmontado)
    SchemaComponentController.dispatchDataById(node.id, data);
  }

  @override
  void onDispose(WidgetNode node) => cancelDelayForNode(node.id);

  @override
  FutureOr<Object?> onReceiveAction(
    BuildContext context,
    WidgetNode node,
    String action,
    Object? data,
  ) {
    if (action == 'get_title') {
      // Exemplo de retorno de dado do componente para o Host
      return 'Título capturado via ação';
    }
    return null;
  }

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final bus = SchemaActionScope.of(context);

    final ds = TrTheme.of(context);
    final bannerHeight = (p['height'] as num?)?.toDouble() ?? 140;
    final titleColor = p['titleColor'] != null
        ? Color(
            int.parse(
              p['titleColor'].toString().replaceAll('#', '0xFF'),
            ),
          )
        : ds.colors.onSurface;

    return Material(
      color: ds.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: ds.borderRadius.lg,
        side: BorderSide(color: ds.colors.outlineVariant, width: ds.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              ds.spacing.xs,
              ds.spacing.xs,
              ds.spacing.xs,
              0,
            ),
            child: EditorialMediaFrame.networkBanner(
              context,
              url: p['imageUrl'] as String? ?? 'https://picsum.photos/400/200',
              height: bannerHeight,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(ds.spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p['title'] as String? ?? 'Título do Card',
                  style: ds.typography.titleMedium.copyWith(color: titleColor),
                ),
                const SizedBox(height: 6),
                Text(
                  p['subtitle'] as String? ??
                      'Subtítulo detalhado do card para descrever a ação.',
                  style: ds.typography.bodyMedium.copyWith(
                    color: ds.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: ds.colors.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () {
                    // Notifica observadores externos (Analytics, Logs, etc)
                    SchemaComponentController.updateExternalState(
                      node.id,
                      type,
                      {'event': 'cancel'},
                    );
                    // Mantém compatibilidade com o sistema de ações via Scope se necessário
                    bus.emit(node, 'card_cancel', {'id': node.id});
                  },
                  child: const Text('CANCELAR'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    final eventData = {
                      'id': node.id,
                      'timestamp': DateTime.now().toIso8601String(),
                      'event': 'confirm',
                    };
                    // Notifica observadores externos
                    SchemaComponentController.updateExternalState(
                      node.id,
                      type,
                      eventData,
                    );
                    // Emite evento via Scope
                    bus.emit(node, 'card_confirm', eventData);
                  },
                  child: const Text('CONFIRMAR'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  };
}
