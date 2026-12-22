import 'dart:io';

/// Limites configuráveis para gates de desempenho nos testes (CI/local).
int perfLimitMs(String envKey, int defaultMs) {
  final raw = Platform.environment[envKey];
  if (raw == null || raw.isEmpty) return defaultMs;
  return int.tryParse(raw) ?? defaultMs;
}
