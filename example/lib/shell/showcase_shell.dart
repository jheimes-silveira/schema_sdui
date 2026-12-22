import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../app_strings.dart';
import '../screens/events/events_page.dart';
import '../screens/preview/preview_page.dart';
import '../state/locale_controller.dart';
import '../state/shell_navigation.dart';
import '../theme/app_tokens.dart';
import '../widgets/migration_banner.dart';
import 'editor_tab.dart';
import 'shell_destination.dart';

/// Shell da vitrine com 3 abas (Editor · Eventos · Preview) e [IndexedStack]
/// (estado preservado).
///
/// Sem AppBar: cada tela cuida do próprio conteúdo e a navegação fica na
/// barra inferior. A identidade do Design System vive nos menus laterais.
class ShowcaseShell extends ConsumerStatefulWidget {
  const ShowcaseShell({super.key});

  @override
  ConsumerState<ShowcaseShell> createState() => _ShowcaseShellState();
}

class _ShowcaseShellState extends ConsumerState<ShowcaseShell> {
  static const _destinationWidgets = <Widget>[
    EditorTab(),
    EventsPage(),
    PreviewPage(),
  ];

  final Set<int> _mountedTabs = {0};
  bool _showMigrationBanner = true;

  @override
  Widget build(BuildContext context) {
    final destination = ref.watch(shellDestinationProvider);
    final locale = ref.watch(localeControllerProvider);
    final compactNav = MediaQuery.sizeOf(context).width < AppBreakpoints.mobile;
    // No editor em desktop/tablet removemos o banner para o canvas ocupar
    // toda a área vertical disponível.
    final hideShellChrome =
        destination == ShellDestination.editor && !compactNav;
    _mountedTabs.add(destination.tabIndex);

    final stackChildren = List<Widget>.generate(_destinationWidgets.length, (
      index,
    ) {
      if (!_mountedTabs.contains(index)) {
        return SizedBox.shrink(key: ValueKey('tab-placeholder-$index'));
      }
      return KeyedSubtree(
        key: ValueKey('tab-$index'),
        child: _destinationWidgets[index],
      );
    });

    final ds = TrTheme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final navStyle = TrBottomNavigationBarStyle.inherit(ds).copyWith(
      selectedIconColor: ds.colors.onPrimaryContainer,
      unselectedIconColor: ds.colors.onSurfaceVariant,
      selectedIndicatorColor: ds.colors.primaryContainer,
      selectedLabelStyle: ds.typography.labelSmall.copyWith(
        color: ds.colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
      minHeight: (56 * textScale).clamp(56, 96),
    );

    return TrScaffold(
      header: hideShellChrome || !_showMigrationBanner
          ? null
          : MigrationBanner(
              onDismiss: () => setState(() => _showMigrationBanner = false),
            ),
      body: IndexedStack(index: destination.tabIndex, children: stackChildren),
      bottomNavigationBar: TrBottomNavigationBar(
        style: navStyle,
        index: destination.tabIndex,
        onChange: (index) {
          ref
              .read(shellDestinationProvider.notifier)
              .select(ShellDestination.fromIndex(index));
        },
        children: [
          TrBottomNavigationBarItem(
            icon: TrIcons.pencil,
            activeIcon: TrIcons.pencil,
            label: AppStrings.t(locale, 'demo.editor'),
          ),
          TrBottomNavigationBarItem(
            icon: TrIcons.lightning,
            activeIcon: TrIcons.lightning,
            label: AppStrings.t(locale, 'shell.events'),
          ),
          TrBottomNavigationBarItem(
            icon: TrIcons.visibility,
            activeIcon: TrIcons.visibility,
            label: AppStrings.t(locale, 'demo.preview'),
          ),
        ],
      ),
    );
  }
}
