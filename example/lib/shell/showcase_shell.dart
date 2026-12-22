import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../app_strings.dart';
import '../screens/events/events_page.dart';
import '../screens/preview/preview_page.dart';
import '../state/locale_controller.dart';
import '../state/shell_navigation.dart';
import 'editor_tab.dart';
import 'shell_destination.dart';

/// Shell da vitrine com 3 abas (Editor · Eventos · Preview) e [IndexedStack].
///
/// O **Editor** permanece montado; Eventos e Preview montam só enquanto ativos
/// (menos CPU/memória ao alternar abas — PERF shell).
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

  /// Mantém no máximo **Editor + aba ativa** (não três superfícies pesadas).
  bool _shouldMountTab(int index, int activeIndex) {
    if (index == ShellDestination.editor.tabIndex) return true;
    return index == activeIndex;
  }

  @override
  Widget build(BuildContext context) {
    final destination = ref.watch(shellDestinationProvider);
    final locale = ref.watch(localeControllerProvider);
    final activeIndex = destination.tabIndex;

    final stackChildren = List<Widget>.generate(_destinationWidgets.length, (
      index,
    ) {
      if (!_shouldMountTab(index, activeIndex)) {
        return SizedBox.shrink(key: ValueKey('tab-placeholder-$index'));
      }
      return KeyedSubtree(
        key: ValueKey('tab-$index'),
        child: _destinationWidgets[index],
      );
    });

    final ds = TrTheme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final largeText = textScale >= 1.75;
    final navStyle = TrBottomNavigationBarStyle.inherit(ds).copyWith(
      selectedIconColor: ds.colors.onPrimaryContainer,
      unselectedIconColor: ds.colors.onSurfaceVariant,
      selectedIndicatorColor: ds.colors.primaryContainer,
      selectedLabelStyle: ds.typography.labelSmall.copyWith(
        color: ds.colors.onSurface,
        fontWeight: FontWeight.w700,
        height: 1.05,
      ),
      unselectedLabelStyle: ds.typography.labelSmall.copyWith(height: 1.05),
      minHeight: largeText ? 88 : (56 * textScale).clamp(64, 80),
    );

    final bottomNav = TrBottomNavigationBar(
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
    );

  final navBar = largeText
        ? MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: bottomNav,
          )
        : bottomNav;

    return TrScaffold(
      body: IndexedStack(index: destination.tabIndex, children: stackChildren),
      bottomNavigationBar: navBar,
    );
  }
}
