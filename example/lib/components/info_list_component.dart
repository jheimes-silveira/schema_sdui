import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../support/cancelable_delay.dart';
import '../test_repository.dart';
import '../widgets/editorial/editorial_media_frame.dart';

/// Componente de Info List
/// Uma lista que exibe itens com ícone, título, descrição e URL de imagem.
class InfoListComponent extends ComponentDefinition {
  @override
  String get type => 'info_list';
  @override
  String get name => 'Lista de Informações';
  @override
  String get description => 'Lista com itens ricos';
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
  ComponentBuilder get builder => (context, node, children, {data}) {
    List<dynamic> items = [];

    if (data is List) {
      items = data;
    } else if (data is Map<String, dynamic> && data.containsKey('items')) {
      items = data['items'] as List<dynamic>;
    }

    if (items.isEmpty) {
      items = [
        {
          'title': 'Item Padrão',
          'description': 'Descrição do item padrão',
          'imageUrl': 'https://picsum.photos/50/50',
          'icon': Icons.info_outline,
        },
      ];
    }

    final ds = TrTheme.of(context);
    return Column(
      children: items.map((item) {
        final itemData = item as Map<String, dynamic>;
        final imageUrl = itemData['imageUrl'] as String? ?? '';
        return ListTile(
          leading: imageUrl.isNotEmpty
              ? EditorialMediaFrame.network(
                  context,
                  url: imageUrl,
                  width: 40,
                  mediaSize: EditorialMediaSize.thumbnail,
                  errorIcon:
                      itemData['icon'] as IconData? ?? Icons.help_outline,
                )
              : Icon(
                  itemData['icon'] as IconData? ?? Icons.help_outline,
                  color: ds.colors.onSurfaceVariant,
                ),
          title: Text(
            itemData['title'] as String? ?? '',
            style: ds.typography.labelLarge.copyWith(
              color: ds.colors.onSurface,
            ),
          ),
          subtitle: Text(
            itemData['description'] as String? ?? '',
            style: ds.typography.bodySmall.copyWith(
              color: ds.colors.onSurfaceVariant,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            size: 16,
            color: ds.colors.onSurfaceVariant,
          ),
          dense: true,
        );
      }).toList(),
    );
  };
}
