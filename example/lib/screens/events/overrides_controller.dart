import 'package:flutter/foundation.dart';

/// Controla os overrides de dados aplicados ao device da tela de Eventos.
///
/// Cada override é mesclado ao nó alvo por id, simulando uma atualização de
/// estado global do app (ex.: dado vindo de um repositório ou de um controller
/// de negócio).
class SchemaDataController extends ChangeNotifier {
  Map<String, dynamic> _dataOverrides = {};

  /// Retorna o mapa atual de overrides.
  Map<String, dynamic> get dataOverrides => _dataOverrides;

  /// Atualiza os dados de um nó específico.
  void updateNodeData(String nodeId, Map<String, dynamic> newData) {
    updateNodes({nodeId: newData});
  }

  /// Atualiza vários nós em um único `notifyListeners`.
  ///
  /// Evita rebuilds redundantes do device quando um mesmo fato de negócio
  /// (ex.: mudança no carrinho) afeta mais de um nó (herói + resumo).
  void updateNodes(Map<String, Map<String, dynamic>> updates) {
    if (updates.isEmpty) return;
    final next = Map<String, dynamic>.from(_dataOverrides);
    updates.forEach((nodeId, newData) {
      final existing = next[nodeId] as Map<String, dynamic>? ?? const {};
      next[nodeId] = {...existing, ...newData};
    });
    _dataOverrides = next;
    notifyListeners();
  }

  /// Limpa todas as customizações.
  void reset() {
    _dataOverrides = {};
    notifyListeners();
  }
}
