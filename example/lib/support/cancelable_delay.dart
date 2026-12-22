import 'dart:async';

class _PendingDelay {
  _PendingDelay(this.timer, this.cancel);
  final Timer timer;
  final void Function() cancel;
}

final Map<String, _PendingDelay> _pending = {};

/// Executa [compute] após [duration], de forma cancelável por nó.
///
/// Retorna `null` quando o delay é cancelado (componente desmontado), para que
/// o `onInit` abandone cedo sem timers pendentes.
Future<T?> delayForNode<T>(
  String nodeId,
  Duration duration,
  T Function() compute,
) {
  cancelDelayForNode(nodeId);
  final completer = Completer<T?>();
  final timer = Timer(duration, () {
    _pending.remove(nodeId);
    if (!completer.isCompleted) completer.complete(compute());
  });
  _pending[nodeId] = _PendingDelay(timer, () {
    if (!completer.isCompleted) completer.complete(null);
  });
  return completer.future;
}

/// Cancela o delay pendente de [nodeId] (chamar no `onDispose`).
void cancelDelayForNode(String nodeId) {
  final pending = _pending.remove(nodeId);
  if (pending == null) return;
  pending.timer.cancel();
  pending.cancel();
}
