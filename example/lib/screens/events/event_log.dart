import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Categoria de uma entrada do log de eventos da tela de Eventos.
enum EventLogCategory {
  override('Override'),
  trigger('Trigger'),
  push('Push'),
  action('Ação'),
  response('Resposta'),
  observation('Observação'),
  error('Erro'),
  system('Sistema');

  const EventLogCategory(this.label);

  final String label;
}

/// Uma entrada do log de eventos.
@immutable
class EventLogEntry {
  EventLogEntry({
    required this.category,
    required this.title,
    this.detail,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final DateTime timestamp;
  final EventLogCategory category;
  final String title;
  final String? detail;

  /// Hora no formato `HH:mm:ss.SSS` (ordenável e legível).
  String get formattedTime {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(timestamp.hour)}:${two(timestamp.minute)}:'
        '${two(timestamp.second)}.${timestamp.millisecond.toString().padLeft(3, '0')}';
  }
}

/// Log ao vivo (mais recente primeiro) com filtro por categoria e capacidade
/// limitada para não crescer indefinidamente.
///
/// Notificações são **coalescidas em microtask**: uma rajada de eventos do
/// motor (ex.: `Global Refresh` ou o `onInit` de vários cards) gera um único
/// rebuild do painel em vez de N.
class EventLogController extends ChangeNotifier {
  EventLogController({this.capacity = 500});

  final int capacity;
  final List<EventLogEntry> _entries = [];
  final Set<EventLogCategory> _hidden = {};

  bool _notifyScheduled = false;
  bool _disposed = false;

  List<EventLogEntry>? _visibleCache;
  Set<EventLogCategory>? _presentCache;

  /// Entradas mais recentes primeiro (visão imutável, sem cópia).
  List<EventLogEntry> get entries => UnmodifiableListView(_entries);

  /// Entradas visíveis respeitando os filtros.
  List<EventLogEntry> get visibleEntries => _visibleCache ??= _entries
      .where((e) => !_hidden.contains(e.category))
      .toList(growable: false);

  int get totalCount => _entries.length;

  bool isVisible(EventLogCategory category) => !_hidden.contains(category);

  /// Categorias presentes no log atual (para montar os filtros).
  Set<EventLogCategory> get presentCategories =>
      _presentCache ??= _entries.map((e) => e.category).toSet();

  void _invalidate() {
    _visibleCache = null;
    _presentCache = null;
  }

  void _scheduleNotify() {
    if (_notifyScheduled || _disposed) return;
    _notifyScheduled = true;
    scheduleMicrotask(() {
      _notifyScheduled = false;
      if (!_disposed) notifyListeners();
    });
  }

  void add(EventLogEntry entry) {
    _entries.insert(0, entry);
    if (_entries.length > capacity) {
      _entries.removeLast();
    }
    _invalidate();
    _scheduleNotify();
  }

  void log(EventLogCategory category, String title, {String? detail}) {
    add(EventLogEntry(category: category, title: title, detail: detail));
  }

  void toggleCategory(EventLogCategory category) {
    if (!_hidden.remove(category)) {
      _hidden.add(category);
    }
    _invalidate();
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    _invalidate();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
