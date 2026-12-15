import 'tipo_movimentacao.dart';

/// Uma receita ou despesa registrada no gerenciador
class Movimentacao {
  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? data,
  }) : data = data ?? DateTime.now();

  final String id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;
  final DateTime data;

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() =>
      '$id | ${tipo.rotulo} | $descricao | $categoria | ${valor.toStringAsFixed(2)}';
}
