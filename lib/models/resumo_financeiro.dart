/// totais do gerenciador em um dado momento.
class ResumoFinanceiro {
  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  });

  final double totalReceitas;
  final double totalDespesas;

  /// Despesas por categoria, da maior para a menor
  final Map<String, double> gastosPorCategoria;

  final int quantidadeMovimentacoes;

  double get saldo => totalReceitas - totalDespesas;

  bool get estaVazio => quantidadeMovimentacoes == 0;
}
