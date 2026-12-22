import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

/// Breakpoints do app, alinhados ao Design System (`trama_ui`).
///
/// Fonte única: nenhum widget deve declarar um breakpoint próprio.
abstract final class AppBreakpoints {
  /// Mobile: < 600.
  static const double mobile = TrBreakpoints.mobile;

  /// Tablet: 600–899.
  static const double tablet = TrBreakpoints.tablet;

  /// Desktop: >= 900.
  static const double desktop = TrBreakpoints.desktop;

  static bool isMobile(double width) => width < mobile;

  static bool isTablet(double width) => width >= mobile && width < desktop;

  static bool isDesktop(double width) => width >= desktop;
}

/// Durações de animação (tokens de motion).
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration feedback = Duration(milliseconds: 400);

  /// Respeita a preferência de movimento reduzido do sistema.
  static Duration of(BuildContext context, Duration fallback) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : fallback;
}

/// Tamanhos e medidas compartilhadas.
abstract final class AppSizes {
  /// Área mínima de toque recomendada (WCAG/Material).
  static const double touchTarget = 44;

  /// Área de toque de ícones em barras densas.
  static const double iconButton = 44;

  /// Largura máxima de painéis de texto (catálogo, log, inspector).
  static const double maxPanelWidth = 420;

  /// Largura mínima legível de um painel.
  static const double panelMinWidth = 220;

  /// Largura/altura de um smartphone moderno.
  static const double phoneAspectRatio = 0.48;
}
