/// formata um valor em reais: R$ 1.234,56
String formatarMoeda(double valor) {
  final negativo = valor < 0;
  final texto = valor.abs().toStringAsFixed(2);
  final partes = texto.split('.');
  final sinal = negativo ? '-' : '';
  final inteiro = _comSeparadorDeMilhar(partes[0]);
  final centavos = partes[1];
  return '${sinal}R\$ $inteiro,$centavos';
}

String _comSeparadorDeMilhar(String inteiro) {
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(inteiro[i]);
  }
  return buffer.toString();
}

/// Formata a data no padrão dd/MM/aaaa
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}

/// recorta um texto longo para caber nas colunas da tabela.
String limitar(String texto, int largura) {
  if (texto.length <= largura) return texto.padRight(largura);
  return '${texto.substring(0, largura - 1)}…';
}
