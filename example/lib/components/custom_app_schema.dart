import 'package:schema_sdui/schema_sdui.dart';

import 'demo_simple_components.dart';
import 'action_card_component.dart';
import 'loading_button_component.dart';
import 'info_list_component.dart';
import 'stock_status_component.dart';

import 'dynamic_product_card_component.dart';
import 'input_component.dart';
import 'counter_component.dart';
import 'business_column_component.dart';
import 'ecommerce_store_components.dart';

/// Um schema customizado para agrupar estes componentes.
class CustomAppSchema implements Schema {
  @override
  void components(SchemaManager schemaManager) {
    // Paleta do editor — container, botão, input, tile (sem listas).
    schemaManager.registerComponent(DemoContainerComponent());
    schemaManager.registerComponent(DemoButtonComponent());
    schemaManager.registerComponent(DemoInputComponent());
    schemaManager.registerComponent(DemoTileComponent());
    schemaManager.registerComponent(DemoColumnComponent());
    schemaManager.registerComponent(DemoRowComponent());

    schemaManager.registerComponent(ActionCardComponent());
    schemaManager.registerComponent(LoadingButtonComponent());
    schemaManager.registerComponent(InfoListComponent());
    schemaManager.registerComponent(StockStatusComponent());
    schemaManager.registerComponent(DynamicProductCardComponent());
    schemaManager.registerComponent(InputComponent());
    schemaManager.registerComponent(CounterComponent());
    schemaManager.registerComponent(BusinessColumnComponent());

    // Loja de demonstração da tela de Eventos.
    schemaManager.registerComponent(StoreHeroComponent());
    schemaManager.registerComponent(SectionTitleComponent());
    schemaManager.registerComponent(ProductCardComponent());
    schemaManager.registerComponent(CartSummaryComponent());
  }
}
