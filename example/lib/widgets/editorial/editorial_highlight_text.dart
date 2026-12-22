import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

/// Trecho de título com faixa de marca-texto atrás, com suporte a quebra de linha.
class EditorialHighlightText extends StatelessWidget {
  const EditorialHighlightText({
    super.key,
    required this.before,
    required this.highlight,
    required this.after,
    this.italicHighlight = false,
    this.style,
    this.maxWidth = 360,
  });

  final String before;
  final String highlight;
  final String after;
  final bool italicHighlight;
  final TextStyle? style;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final base = style ?? ds.typography.titleLarge;
    final highlightStyle = base.copyWith(
      fontStyle: italicHighlight ? FontStyle.italic : FontStyle.normal,
      backgroundColor: ds.colors.primaryContainer,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: before, style: base),
            TextSpan(text: highlight, style: highlightStyle),
            TextSpan(text: after, style: base),
          ],
        ),
      ),
    );
  }
}
