import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../state/theme_controller.dart';
import '../theme/app_tokens.dart';
import 'design_system_link.dart';

/// Cabeçalho canônico do "menu lateral 1" (identidade do DS + contexto).
///
/// A alternância de tema fica em [MenuLateralOneFooter], no fim do painel.
class MenuLateralOneHeader extends StatelessWidget {
  const MenuLateralOneHeader({
    super.key,
    this.subtitle,
    this.onInfo,
    this.trailing,
    this.compact = false,
    this.minimal = false,
  });

  final String? subtitle;
  final VoidCallback? onInfo;
  final Widget? trailing;
  final bool compact;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final info = onInfo;
    final extra = trailing;

    if (minimal) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: ds.spacing.xs),
        decoration: BoxDecoration(
          color: ds.colors.surface,
          border: Border(bottom: BorderSide(color: ds.colors.outlineVariant)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: 'trama_ui · Biblioteca de Design System',
              child: const _DesignSystemLogo(size: 28),
            ),
            ?extra,
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.25;
        final stacked = compact ||
            largeText ||
            !constraints.hasBoundedWidth ||
            constraints.maxWidth < AppBreakpoints.mobile;

        return Container(
          padding: EdgeInsets.fromLTRB(
            ds.spacing.sm,
            ds.spacing.sm,
            ds.spacing.xs,
            ds.spacing.sm,
          ),
          decoration: BoxDecoration(
            color: ds.colors.surface,
            border: Border(bottom: BorderSide(color: ds.colors.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              DesignSystemPromoCard(dense: stacked),
              if (subtitle != null) ...[
                SizedBox(height: ds.spacing.xs),
                Text(
                  subtitle!,
                  style: ds.typography.labelSmall.copyWith(
                    color: ds.colors.onSurfaceVariant,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (info != null || extra != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (info != null)
                        _HeaderIconButton(
                          tooltip: 'Como montar a tela',
                          icon: Icons.info_outline,
                          onPressed: info,
                        ),
                      ?extra,
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Rodapé do menu lateral 1 — tema claro/escuro no final do painel.
class MenuLateralOneFooter extends ConsumerWidget {
  const MenuLateralOneFooter({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ds = TrTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = isDark ? 'Tema escuro' : 'Tema claro';
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.25;

    void toggle() => ref.read(themeControllerProvider.notifier).toggleTheme();

    final border = Border(top: BorderSide(color: ds.colors.outlineVariant));

    if (compact || largeText) {
      return Container(
        decoration: BoxDecoration(
          color: ds.colors.surfaceContainerHighest,
          border: border,
        ),
        padding: EdgeInsets.symmetric(vertical: ds.spacing.xs),
        child: Center(
          child: ThemeModeButton(onPressed: toggle),
        ),
      );
    }

    return Material(
      color: ds.colors.surfaceContainerHighest,
      child: InkWell(
        onTap: toggle,
        child: Container(
          decoration: BoxDecoration(border: border),
          padding: EdgeInsets.symmetric(
            horizontal: ds.spacing.sm,
            vertical: ds.spacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                size: 22,
                color: ds.colors.primary,
              ),
              SizedBox(width: ds.spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aparência',
                      style: ds.typography.labelSmall.copyWith(
                        color: ds.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      label,
                      style: ds.typography.titleSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              ThemeModeButton(onPressed: toggle),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesignSystemLogo extends StatelessWidget {
  const _DesignSystemLogo({this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ds.colors.primaryContainer,
        borderRadius: ds.borderRadius.sm,
        border: Border.all(color: ds.colors.onSurface, width: ds.borderWidth),
        boxShadow: [ds.shadows.sm],
      ),
      child: Icon(
        Icons.auto_awesome_mosaic,
        size: size * 0.58,
        color: ds.colors.onPrimaryContainer,
      ),
    );
  }
}

class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _HeaderIconButton(
      tooltip: 'Alternar tema claro/escuro',
      icon: Icons.brightness_6,
      onPressed: onPressed,
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      color: TrTheme.of(context).colors.onSurfaceVariant,
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}