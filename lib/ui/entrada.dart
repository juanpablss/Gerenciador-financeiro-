import 'dart:io';

import '../utils/validacao_exception.dart';

/// lê uma linha do teclado; texto vazio no fim da entrada
String lerLinha(String rotulo) {
  stdout.write(rotulo);
  return stdin.readLineSync() ?? '';
}

/// Lê um texto obrigatorio (descrição, categoria...)
String lerTextoObrigatorio(String rotulo, {required String campo}) {
  final texto = lerLinha(rotulo).trim();
  if (texto.isEmpty) {
    throw ValidacaoException('$campo não pode ficar vazio.');
  }
  return texto;
}

/// lê um valor positivo, aceitando vírgula ou ponto como decimal.
double lerValor(String rotulo) {
  final texto = lerLinha(rotulo).trim().replaceAll(',', '.');
  if (texto.isEmpty) {
    throw ValidacaoException('Informe um valor.');
  }

  final valor = double.tryParse(texto);
  if (valor == null) {
    throw ValidacaoException('"$texto" não é um número. Exemplo: 149.90');
  }
  if (valor.isNaN || !valor.isFinite) {
    throw ValidacaoException('O valor não é finito.');
  }
  if (valor <= 0) {
    throw ValidacaoException('O valor deve ser maior que zero.');
  }

  return valor;
}

/// Pausa a execução até o usuário apertar Enter
void aguardarEnter() {
  stdout.write('\nPressione Enter para voltar ao menu... ');
  stdin.readLineSync();
}
