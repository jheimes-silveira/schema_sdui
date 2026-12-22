import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell/shell_destination.dart';

/// Aba ativa do shell (sem [Navigator.push]).
final shellDestinationProvider =
    NotifierProvider<ShellNavigationController, ShellDestination>(
      ShellNavigationController.new,
    );

class ShellNavigationController extends Notifier<ShellDestination> {
  @override
  ShellDestination build() => ShellDestination.editor;

  void select(ShellDestination destination) {
    state = destination;
  }

  void selectByDemoRoute(String route) {
    state = ShellDestination.fromDemoRoute(route) ?? ShellDestination.editor;
  }
}

/// JSON inicial opcional ao abrir o editor (ex.: CTA da mini-demo).
final editorBootstrapJsonProvider =
    NotifierProvider<EditorBootstrapController, Map<String, dynamic>?>(
      EditorBootstrapController.new,
    );

class EditorBootstrapController extends Notifier<Map<String, dynamic>?> {
  @override
  Map<String, dynamic>? build() => null;

  void setBootstrap(Map<String, dynamic> json) {
    state = Map<String, dynamic>.from(json);
  }

  void clear() {
    state = null;
  }
}

/// Incrementado para forçar recriação do [SchemaEditor] após bootstrap.
final editorSessionEpochProvider = NotifierProvider<EditorSessionEpoch, int>(
  EditorSessionEpoch.new,
);

class EditorSessionEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}
