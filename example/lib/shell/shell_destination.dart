/// Destinos do [ShowcaseShell] (abas com [IndexedStack]).
///
/// A vitrine expõe exatamente 3 telas: Editor, Eventos e Preview.
enum ShellDestination {
  editor,
  events,
  preview;

  String get demoRoute => switch (this) {
    ShellDestination.editor => '/editor',
    ShellDestination.events => '/eventos',
    ShellDestination.preview => '/preview',
  };

  int get tabIndex => index;

  static ShellDestination? fromDemoRoute(String route) {
    return switch (route) {
      '/editor' || '/home' => ShellDestination.editor,
      '/eventos' || '/reatividade' => ShellDestination.events,
      '/preview' || '/producao' || '/cenarios' => ShellDestination.preview,
      _ => null,
    };
  }

  static ShellDestination fromIndex(int index) {
    final values = ShellDestination.values;
    if (index < 0 || index >= values.length) {
      return ShellDestination.editor;
    }
    return values[index];
  }
}
