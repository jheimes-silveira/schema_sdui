import 'dart:async';

import 'package:flutter/material.dart';

import '../models/widget_node.dart';
import 'component_definition.dart';
import 'schema_engine_config.dart';
import 'schema_events.dart';

/// Categoria de um evento observável do motor SDUI.
enum SchemaEventCategory { update, push, action, actionResponse, observation }

/// Registro público de um evento do motor SDUI.
@immutable
class SchemaEventRecord {
  SchemaEventRecord({
    required this.category,
    this.targetId,
    this.targetType,
    this.action,
    this.data,
    this.error,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final SchemaEventCategory category;
  final String? targetId;
  final String? targetType;
  final String? action;
  final Object? data;
  final Object? error;
  final DateTime timestamp;

  @override
  String toString() =>
      'SchemaEventRecord($category, id: $targetId, type: $targetType, '
      'action: $action, data: $data, error: $error)';
}

class SchemaComponentController extends StatefulWidget {
  const SchemaComponentController({
    super.key,
    required this.node,
    required this.definition,
    required this.builder,
    this.dataOverrides,
  });

  final WidgetNode node;
  final ComponentDefinition definition;
  final Map<String, dynamic>? dataOverrides;
  final Widget Function(BuildContext context, Object? effectiveData) builder;

  static final _eventsController =
      StreamController<SchemaEventRecord>.broadcast();

  static Stream<SchemaEventRecord> get events => _eventsController.stream;

  static void _emit(
    SchemaEventCategory category, {
    String? targetId,
    String? targetType,
    String? action,
    Object? data,
    Object? error,
  }) {
    if (!SchemaEngineConfig.emitPublicEvents) return;
    _eventsController.add(
      SchemaEventRecord(
        category: category,
        targetId: targetId,
        targetType: targetType,
        action: action,
        data: data,
        error: error,
      ),
    );
  }

  static final Map<String, Object?> _stateCache = {};
  static int _requestCounter = 0;

  static void dispatchUpdate(SchemaUpdateEvent event) {
    _SchemaEngineRouter.dispatchUpdate(event);
    _emit(
      SchemaEventCategory.update,
      targetId: event.targetId,
      targetType: event.targetComponentType,
      data: event.type.name,
    );
  }

  static void dispatchDataById(String id, Object? data) {
    _stateCache[id] = data;
    _emit(SchemaEventCategory.push, targetId: id, data: data);
    _SchemaEngineRouter.dispatchPushById(id, data);
  }

  static void clearStateCacheFor(Iterable<String> ids) {
    for (final id in ids) {
      _stateCache.remove(id);
    }
  }

  static void dispatchDataByType(String type, Object? data) {
    _emit(SchemaEventCategory.push, targetType: type, data: data);
    _SchemaEngineRouter.dispatchPushByType(type, data);
  }

  static void updateExternalState(String id, String type, Object? data) {
    _emit(
      SchemaEventCategory.observation,
      targetId: id,
      targetType: type,
      data: data,
    );
    _SchemaEngineRouter.notifyObservers(id: id, type: type, data: data);
  }

  static StreamSubscription<Object?> onObserveDataById(
    String id,
    Function(Object?) onDataReturned,
  ) {
    return _SchemaEngineRouter.observeById(id, onDataReturned);
  }

  static StreamSubscription<Object?> onObserveDataByType(
    String type,
    Function(Object?) onDataReturned,
  ) {
    return _SchemaEngineRouter.observeByType(type, onDataReturned);
  }

  static Future<T?> dispatchAction<T>(
    String targetId,
    String action, {
    Object? data,
    String? targetComponentType,
  }) async {
    final requestId =
        'req_${_requestCounter++}_${DateTime.now().microsecondsSinceEpoch}_$targetId';
    final completer = Completer<T?>();
    _SchemaEngineRouter.registerPendingAction(requestId, completer);

    final event = SchemaActionEvent(
      requestId: requestId,
      action: action,
      targetId: targetId,
      targetComponentType: targetComponentType,
      data: data,
    );

    _SchemaEngineRouter.dispatchAction(event);
    _emit(
      SchemaEventCategory.action,
      targetId: targetId,
      targetType: targetComponentType,
      action: action,
      data: data,
    );

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        _SchemaEngineRouter.removePendingAction(requestId);
        debugPrint(
          'SchemaComponentController: Timeout na ação "$action" para "$targetId"',
        );
        return null;
      },
    );
  }

  @override
  State<SchemaComponentController> createState() =>
      _SchemaComponentControllerState();
}

class _SchemaEngineRouter {
  const _SchemaEngineRouter._();

  static final Map<String, _SchemaComponentControllerState> _activeById = {};
  static final Map<String, Set<_SchemaComponentControllerState>> _activeByType =
      {};
  static final Map<String, List<void Function(Object?)>> _observersById = {};
  static final Map<String, List<void Function(Object?)>> _observersByType = {};
  static final Map<String, Completer<dynamic>> _pendingActions = {};

  static void register(_SchemaComponentControllerState state) {
    final id = state.widget.node.id;
    final type = state.widget.node.type;
    _activeById[id] = state;
    (_activeByType[type] ??= {}).add(state);
  }

  static void unregister(_SchemaComponentControllerState state) {
    final id = state.widget.node.id;
    final type = state.widget.node.type;
    if (identical(_activeById[id], state)) {
      _activeById.remove(id);
    }
    _activeByType[type]?.remove(state);
  }

  static void dispatchUpdate(SchemaUpdateEvent event) {
    switch (event.type) {
      case SchemaUpdateType.all:
        for (final state in _activeById.values.toList(growable: false)) {
          state._handleUpdateRefresh();
        }
      case SchemaUpdateType.byId:
        _activeById[event.targetId]?._handleUpdateRefresh();
      case SchemaUpdateType.byType:
        final type = event.targetComponentType;
        if (type == null) break;
        final targets = _activeByType[type];
        if (targets == null) break;
        for (final state in targets.toList(growable: false)) {
          state._handleUpdateRefresh();
        }
    }
  }

  static void dispatchPushById(String id, Object? data) {
    final target = _activeById[id];
    if (target != null) {
      scheduleMicrotask(() => target._applyPushedData(data, cacheById: true));
    }
  }

  static void dispatchPushByType(String type, Object? data) {
    final targets = _activeByType[type];
    if (targets == null) return;
    for (final state in targets.toList(growable: false)) {
      scheduleMicrotask(() => state._applyPushedData(data));
    }
  }

  static void dispatchAction(SchemaActionEvent event) {
    for (final state in _targetsForAction(event)) {
      scheduleMicrotask(() => state._processAction(event));
    }
  }

  static Iterable<_SchemaComponentControllerState> _targetsForAction(
    SchemaActionEvent event,
  ) {
    if (event.targetId != null && event.targetId!.isNotEmpty) {
      final target = _activeById[event.targetId];
      return target != null ? [target] : const [];
    }
    if (event.targetComponentType != null &&
        event.targetComponentType!.isNotEmpty) {
      return _activeByType[event.targetComponentType] ?? const [];
    }
    return _activeById.values;
  }

  static void registerPendingAction(String requestId, Completer<dynamic> c) {
    _pendingActions[requestId] = c;
  }

  static void removePendingAction(String requestId) {
    _pendingActions.remove(requestId);
  }

  static void completeAction(
    String requestId, {
    Object? result,
    Object? error,
  }) {
    final completer = _pendingActions.remove(requestId);
    if (completer == null || completer.isCompleted) return;
    if (error != null) {
      completer.completeError(error);
    } else {
      completer.complete(result);
    }
  }

  static void notifyObservers({
    required String id,
    required String type,
    required Object? data,
  }) {
    for (final cb in _observersById[id] ?? const []) {
      cb(data);
    }
    for (final cb in _observersByType[type] ?? const []) {
      cb(data);
    }
  }

  static StreamSubscription<Object?> observeById(
    String id,
    void Function(Object?) onData,
  ) {
    final list = _observersById.putIfAbsent(id, () => []);
    list.add(onData);
    return _RouterSubscription(() => list.remove(onData));
  }

  static StreamSubscription<Object?> observeByType(
    String type,
    void Function(Object?) onData,
  ) {
    final list = _observersByType.putIfAbsent(type, () => []);
    list.add(onData);
    return _RouterSubscription(() => list.remove(onData));
  }
}

class _RouterSubscription implements StreamSubscription<Object?> {
  _RouterSubscription(this._onCancel);

  final void Function() _onCancel;
  var _canceled = false;

  @override
  Future<void> cancel() async {
    if (_canceled) return;
    _canceled = true;
    _onCancel();
  }

  @override
  void onData(void Function(Object? data)? handleData) {}

  @override
  void onError(Function? handleError) {}

  @override
  void onDone(void Function()? handleDone) {}

  @override
  void pause([Future<void>? resumeSignal]) {}

  @override
  void resume() {}

  @override
  bool get isPaused => false;

  @override
  Future<E> asFuture<E>([E? futureValue]) => Completer<E>().future;
}

class _SchemaComponentControllerState extends State<SchemaComponentController> {
  Object? _internalData;
  int _lastPushTimestamp = 0;

  Object? _cachedEffectiveData;
  Object? _cacheInternalSnapshot;
  Object? _cacheOverridesSnapshot;

  @override
  void initState() {
    super.initState();
    _SchemaEngineRouter.register(this);
    if (SchemaComponentController._stateCache.containsKey(widget.node.id)) {
      _internalData = SchemaComponentController._stateCache[widget.node.id];
    }
    _initComponent();
  }

  Future<void> _initComponent() async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    await widget.definition.onInit(context, widget.node);
    if (mounted && _lastPushTimestamp < startTime) {
      // onInit publica estado via dispatchDataById quando necessário.
    }
  }

  @override
  void dispose() {
    _SchemaEngineRouter.unregister(this);
    try {
      widget.definition.onDispose(widget.node);
    } catch (error) {
      debugPrint('SchemaComponentController: onDispose falhou: $error');
    }
    super.dispose();
  }

  void _handleUpdateRefresh() {
    if (!mounted) return;
    setState(() {});
  }

  void _applyPushedData(Object? data, {bool cacheById = false}) {
    if (!mounted) return;
    _lastPushTimestamp = DateTime.now().millisecondsSinceEpoch;
    _invalidateEffectiveDataCache();
    setState(() {
      _internalData = data;
    });
    if (cacheById) {
      SchemaComponentController._stateCache[widget.node.id] = data;
    }
  }

  Future<void> _processAction(SchemaActionEvent event) async {
    if (!mounted) return;
    if (!event.matches(widget.node.id, widget.node.type)) return;

    try {
      final result = await widget.definition.onReceiveAction(
        context,
        widget.node,
        event.action,
        event.data,
      );

      _SchemaEngineRouter.completeAction(event.requestId, result: result);
      SchemaComponentController._emit(
        SchemaEventCategory.actionResponse,
        targetId: widget.node.id,
        targetType: widget.node.type,
        action: event.action,
        data: result,
      );
    } catch (e) {
      _SchemaEngineRouter.completeAction(event.requestId, error: e);
      SchemaComponentController._emit(
        SchemaEventCategory.actionResponse,
        targetId: widget.node.id,
        targetType: widget.node.type,
        action: event.action,
        error: e,
      );
    }
  }

  @override
  void didUpdateWidget(covariant SchemaComponentController oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.node.id != oldWidget.node.id) {
      _SchemaEngineRouter.unregister(this);
      _SchemaEngineRouter.register(this);
      if (SchemaComponentController._stateCache.containsKey(widget.node.id)) {
        setState(() {
          _internalData = SchemaComponentController._stateCache[widget.node.id];
        });
      }
    }

    if (!identical(widget.dataOverrides, oldWidget.dataOverrides)) {
      _invalidateEffectiveDataCache();
    }
  }

  void _invalidateEffectiveDataCache() {
    _cachedEffectiveData = null;
    _cacheInternalSnapshot = null;
    _cacheOverridesSnapshot = null;
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _resolveEffectiveData());
  }

  Object? _resolveEffectiveData() {
    final overrides = _getOverridesForNode(widget.node);
    if (overrides == null) return _internalData;

    if (_cachedEffectiveData != null &&
        identical(_cacheInternalSnapshot, _internalData) &&
        identical(_cacheOverridesSnapshot, overrides)) {
      return _cachedEffectiveData;
    }

    final Object? resolved;
    if (_internalData is Map<String, dynamic> &&
        overrides is Map<String, dynamic>) {
      resolved = {...(_internalData as Map<String, dynamic>), ...overrides};
    } else {
      resolved = overrides;
    }

    _cachedEffectiveData = resolved;
    _cacheInternalSnapshot = _internalData;
    _cacheOverridesSnapshot = overrides;
    return resolved;
  }

  dynamic _getOverridesForNode(WidgetNode node) {
    if (widget.dataOverrides == null) return null;
    final dataOverrides = widget.dataOverrides!;
    if (dataOverrides.containsKey(node.id)) {
      return dataOverrides[node.id];
    }
    if (dataOverrides.containsKey(node.type)) {
      return dataOverrides[node.type];
    }
    return null;
  }
}
