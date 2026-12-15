import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import '../models/tipo_movimentacao.dart';
import '../utils/validacao_exception.dart';

/// Regras financeiras do MoneyTree, com os dados em memória
class FinancasService {
  final List<Movimentacao> _movimentacoes = <Movimentacao>[];
  int _proximoNumero = 1;

  /// movimentações cadastradas, somente leitura
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  int get quantidade => _movimentacoes.length;

  bool get vazio => _movimentacoes.isEmpty;

  /// Cadastra uma receita ou despesa e devolve o registro criado
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final descricaoLimpa = descricao.trim();
    final categoriaLimpa = categoria.trim();

    if (descricaoLimpa.isEmpty) {
      throw ValidacaoException('Descrição vazia.');
    }
    if (categoriaLimpa.isEmpty) {
      throw ValidacaoException('Categoria vazia.');
    }
    if (!valor.isFinite || valor.isNaN) {
      throw ValidacaoException('Valor inválido.');
    }
    if (valor <= 0) {
      throw ValidacaoException('O valor deve ser maior que zero.');
    }

    final movimentacao = Movimentacao(
      id: _gerarId(),
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: _padronizarCategoria(categoriaLimpa),
    );

    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  /// remove a movimentação de [id] e devolve o registro removido.
  Movimentacao remover(String id) {
    final idLimpo = id.trim().toUpperCase();
    if (idLimpo.isEmpty) {
      throw ValidacaoException('Informe o id.');
    }

    final indice = _movimentacoes.indexWhere((m) => m.id == idLimpo);
    if (indice == -1) {
      throw ValidacaoException('Nenhuma movimentação com o id "$idLimpo".');
    }

    return _movimentacoes.removeAt(indice);
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  /// Movimentações de uma categoria, ignorando maiusculas
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ValidacaoException('Informe a categoria.');
    }
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == alvo)
        .toList();
  }

  List<String> categoriasCadastradas() {
    final categorias = _movimentacoes.map((m) => m.categoria).toSet().toList();
    categorias.sort();
    return categorias;
  }

  double get totalReceitas => _somar(TipoMovimentacao.receita);

  double get totalDespesas => _somar(TipoMovimentacao.despesa);

  double get saldo => totalReceitas - totalDespesas;

  /// despesas somadas por categoria, da maior para a menor.
  Map<String, double> gastosPorCategoria() {
    final agrupado = <String, double>{};
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.ehDespesa) {
        agrupado[movimentacao.categoria] =
            (agrupado[movimentacao.categoria] ?? 0) + movimentacao.valor;
      }
    }

    final ordenado = agrupado.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(ordenado);
  }

  /// Monta o resumo financeiro simulando uma consulta demorada
  Future<ResumoFinanceiro> carregarResumo({
    Duration atraso = const Duration(milliseconds: 900),
  }) async {
    await Future.delayed(atraso);

    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: gastosPorCategoria(),
      quantidadeMovimentacoes: _movimentacoes.length,
    );
  }

  /// insere movimentações ficticias para facilitar os testes
  List<Movimentacao> carregarDadosDeExemplo() {
    final exemplos = <Map<String, Object>>[
      {
        'descricao': 'Salário de dezembro',
        'valor': 3200.00,
        'tipo': TipoMovimentacao.receita,
        'categoria': 'Salário',
      },
      {
        'descricao': 'Freelancer de layout',
        'valor': 750.50,
        'tipo': TipoMovimentacao.receita,
        'categoria': 'Salário',
      },
      {
        'descricao': 'Compras do mês',
        'valor': 612.90,
        'tipo': TipoMovimentacao.despesa,
        'categoria': 'Alimentação',
      },
      {
        'descricao': 'Aluguel',
        'valor': 1150.00,
        'tipo': TipoMovimentacao.despesa,
        'categoria': 'Moradia',
      },
      {
        'descricao': 'Passagens de ônibus',
        'valor': 184.00,
        'tipo': TipoMovimentacao.despesa,
        'categoria': 'Transporte',
      },
      {
        'descricao': 'Cinema com a galera',
        'valor': 96.00,
        'tipo': TipoMovimentacao.despesa,
        'categoria': 'Lazer',
      },
    ];

    return exemplos
        .map(
          (dados) => cadastrar(
            descricao: dados['descricao'] as String,
            valor: dados['valor'] as double,
            tipo: dados['tipo'] as TipoMovimentacao,
            categoria: dados['categoria'] as String,
          ),
        )
        .toList();
  }

  double _somar(TipoMovimentacao tipo) => _movimentacoes
      .where((m) => m.tipo == tipo)
      .fold<double>(0, (total, m) => total + m.valor);

  String _gerarId() {
    final numero = _proximoNumero.toString().padLeft(3, '0');
    _proximoNumero++;
    return 'MOV-$numero';
  }

  /// evita que "mercado" e "Mercado" virem grupos diferentes.
  String _padronizarCategoria(String categoria) {
    final existente = _movimentacoes
        .map((m) => m.categoria)
        .where((c) => c.toLowerCase() == categoria.toLowerCase())
        .toList();
    if (existente.isNotEmpty) return existente.first;

    return categoria[0].toUpperCase() + categoria.substring(1);
  }
}
