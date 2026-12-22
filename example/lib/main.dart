import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:schema_sdui/schema_sdui.dart';

import 'app.dart';
import 'components/custom_app_schema.dart';

void main() {
  Schemas.load(CustomAppSchema());
  // Log da vitrine na aba Eventos (produção: `emitPublicEvents = false`).
  SchemaEngineConfig.emitPublicEvents = true;
  runApp(const ProviderScope(child: App()));
}
