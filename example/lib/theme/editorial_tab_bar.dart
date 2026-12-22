import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import 'editorial_papel_theme.dart';

/// TabBar alinhado ao tema Editorial Papel (indicador magenta, seleção amarela).
abstract final class EditorialTabBar {
  static TabBar build({
    required TrTheme ds,
    TabController? controller,
    required List<Widget> tabs,
  }) {
    return TabBar(
      controller: controller,
      tabs: tabs,
      indicatorColor: EditorialPapelTheme.magentaAcessivel,
      indicatorWeight: 3,
      labelColor: ds.colors.onSurface,
      unselectedLabelColor: ds.colors.onSurfaceVariant,
      labelStyle: ds.typography.labelLarge,
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return ds.colors.primaryContainer.withValues(alpha: 0.35);
        }
        return null;
      }),
    );
  }
}
