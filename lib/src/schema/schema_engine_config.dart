/// Configuração global do motor SDUI (telemetria, diagnóstico).
class SchemaEngineConfig {
  SchemaEngineConfig._();

  /// Quando `false`, [SchemaComponentController.events] deixa de receber
  /// registros (menos alocação em apps de produção).
  static bool emitPublicEvents = true;
}
