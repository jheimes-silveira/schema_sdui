import 'dart:io';

/// Caminhos do monorepo ao rodar testes a partir de `schema_sdui/example/`.
Directory get exampleRoot => Directory.current;

Directory get schemaSduiRoot => exampleRoot.parent;

Directory get workspaceRoot => schemaSduiRoot.parent;

/// Pacote legado (descontinuação); hygiene CT-037.
Directory get schemaBuildRoot =>
    Directory('${workspaceRoot.path}/schema_build');
