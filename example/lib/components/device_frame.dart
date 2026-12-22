import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/app_tokens.dart';

/// Frame de dispositivo (telefone) reutilizável para envolver previews.
///
/// É o único frame do app: o editor, a tela de Eventos e o Preview usam esta
/// mesma implementação (status bar inclusive), variando apenas proporção e
/// espessura da borda.
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({
    super.key,
    required this.child,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.fillWidth = false,
    this.aspectRatio = AppSizes.phoneAspectRatio,
    this.borderWidth = 8,
    this.outerRadius = 36,
    this.innerRadius = 28,
    this.showHomeIndicator = true,
    this.decorateShell,
  });

  final Widget child;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  /// Quando `true`, o frame ocupa a largura disponível (em vez de manter a
  /// proporção de smartphone a partir da altura). Útil em layouts compactos.
  final bool fillWidth;

  /// Proporção largura/altura do aparelho simulado.
  final double aspectRatio;

  final double borderWidth;
  final double outerRadius;
  final double innerRadius;
  final bool showHomeIndicator;

  /// Envolve apenas a moldura do aparelho (não o [Center] que ocupa o canvas).
  ///
  /// Útil no editor para limitar zonas de drop ao tamanho real do device.
  final Widget Function(Widget shell)? decorateShell;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        double phoneWidth;
        double phoneHeight;
        if (fillWidth) {
          phoneWidth = maxWidth * 0.96;
          phoneHeight = maxHeight * 0.98;
        } else {
          phoneHeight = maxHeight * 0.95;
          phoneWidth = phoneHeight * aspectRatio;
          // Nunca estoura a largura disponível (pane estreito e baixo).
          if (phoneWidth > maxWidth * 0.96) {
            phoneWidth = maxWidth * 0.96;
            phoneHeight = phoneWidth / aspectRatio;
          }
        }

        final shell = SizedBox(
          width: phoneWidth,
          height: phoneHeight,
          child: Container(
            decoration: BoxDecoration(
              color: ds.colors.surface,
              borderRadius: BorderRadius.circular(outerRadius),
              border: Border.all(
                color: ds.colors.onSurface,
                width: borderWidth,
              ),
              boxShadow: [ds.shadows.md, ds.shadows.sm],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(innerRadius),
              child: Column(
                children: [
                  const _StatusBar(),
                  Expanded(
                    child: Container(
                      color: backgroundColor ?? ds.colors.surface,
                      child: child,
                    ),
                  ),
                  ?bottomNavigationBar,
                  if (showHomeIndicator)
                    ExcludeSemantics(
                      child: Container(
                        height: 12,
                        width: double.infinity,
                        color: backgroundColor ?? ds.colors.surface,
                        alignment: Alignment.center,
                        child: Container(
                          width: 100,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ds.colors.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        return Center(
          child: decorateShell == null ? shell : decorateShell!(shell),
        );
      },
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final foreground = ds.colors.onSurfaceVariant;
    // Decorativa: não deve entrar na árvore de acessibilidade.
    return ExcludeSemantics(
      child: Container(
        height: 36,
        color: ds.colors.surfaceContainerHighest,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Text(
              '9:41',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
            const Spacer(),
            Icon(Icons.signal_cellular_4_bar, size: 14, color: foreground),
            const SizedBox(width: 4),
            Icon(Icons.wifi, size: 14, color: foreground),
            const SizedBox(width: 4),
            Icon(Icons.battery_full, size: 14, color: foreground),
          ],
        ),
      ),
    );
  }
}
