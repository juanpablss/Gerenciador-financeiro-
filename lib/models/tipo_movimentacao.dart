/// Tipos possiveis de movimentação financeira
enum TipoMovimentacao {
  receita('Ganhos', '[+]'),
  despesa('Despesa', '[-]');

  const TipoMovimentacao(this.rotulo, this.sinal);

  final String rotulo;
  final String sinal;

  /// converte o texto digitado em um tipo, ou `null` se não corresponder.
  static TipoMovimentacao? aPartirDeTexto(String texto) {
    switch (texto.trim().toLowerCase()) {
      case '1':
      case 'r':
      case 'g':
      case 'ganho':
      case 'ganhos':
      case 'receita':
      case 'receitas':
        return TipoMovimentacao.receita;
      case '2':
      case 'd':
      case 'despesa':
      case 'despesas':
        return TipoMovimentacao.despesa;
      default:
        return null;
    }
  }
}
