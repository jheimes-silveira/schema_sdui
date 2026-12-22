import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../theme/editorial_papel_theme.dart';
import 'editorial_highlight_text.dart';

/// Cabeçalho editorial de seção: eyebrow, título, subtítulo e sublinhado magenta.
class EditorialSectionHeader extends StatelessWidget {
  const EditorialSectionHeader({
    super.key,
    this.eyebrow,
    required this.titleBefore,
    this.titleHighlight,
    this.titleAfter = '',
    this.italicHighlight = false,
    this.subtitle,
    this.trailing,
    this.showMagentaRule = true,
  });

  final String? eyebrow;
  final String titleBefore;
  final String? titleHighlight;
  final String titleAfter;
  final bool italicHighlight;
  final String? subtitle;
  final Widget? trailing;
  final bool showMagentaRule;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final spacing = ds.spacing;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.sm,
        spacing.sm,
        spacing.xs,
        spacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow!,
                    style: ds.typography.labelSmall.copyWith(
                      color: ds.colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: spacing.xxs),
                ],
                if (titleHighlight != null)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return EditorialHighlightText(
                        before: titleBefore,
                        highlight: titleHighlight!,
                        after: titleAfter,
                        italicHighlight: italicHighlight,
                        maxWidth: constraints.maxWidth.isFinite
                            ? constraints.maxWidth
                            : 360,
                      );
                    },
                  )
                else
                  Text(
                    '$titleBefore$titleAfter',
                    style: ds.typography.titleLarge,
                  ),
                if (subtitle != null) ...[
                  SizedBox(height: spacing.xxs),
                  Text(
                    subtitle!,
                    style: ds.typography.bodySmall.copyWith(
                      color: ds.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (showMagentaRule) ...[
                  SizedBox(height: spacing.xs),
                  Container(
                    width: 48,
                    height: 3,
                    color: EditorialPapelTheme.magentaAcessivel,
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
