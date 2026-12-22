/// Formata valores monetários em pt-BR: `R$ 1.234,56`.
String formatBrl(num value) {
  final parts = value.toStringAsFixed(2).split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'R\$ $buffer,${parts[1]}';
}
