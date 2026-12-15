/// Erro de validação de dados informados pelo usuário
class ValidacaoException implements Exception {
  ValidacaoException(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}
