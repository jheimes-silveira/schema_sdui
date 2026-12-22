import 'package:material_ui/material_ui.dart';

/// Diálogo de ajuda da paleta (Menu 1).
Future<void> showPaletteHelpDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.touch_app_outlined, color: Color(0xFF1565C0)),
            SizedBox(width: 8),
            Text('Montar a tela'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Os componentes só entram no device por arrastar e soltar.\n\n'
            '1. Pressione e segure (mobile) ou clique e arraste (mouse) um item da paleta.\n'
            '2. Leve até o preview do celular — as faixas azuis mostram onde soltar.\n'
            '3. Solte na faixa desejada para inserir o bloco.\n\n'
            'Toque simples na paleta não adiciona componente.\n\n'
            'Use Coluna ou Linha para agrupar blocos: arraste o agrupador para o device e '
            'depois solte outros componentes nas faixas azuis dentro dele.\n\n'
            'Para remover: toque um bloco no device para selecioná-lo. '
            'O botão vermelho de lixeira surge na parte inferior — toque nele para excluir.',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      );
    },
  );
}
