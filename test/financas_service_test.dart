import 'package:money_tree/models/tipo_movimentacao.dart';
import 'package:money_tree/services/financas_service.dart';
import 'package:money_tree/utils/formatador.dart';
import 'package:money_tree/utils/validacao_exception.dart';
import 'package:test/test.dart';

void main() {
  late FinancasService service;

  setUp(() => service = FinancasService());

  test('calcula receitas, despesas e saldo', () {
    service.cadastrar(
      descricao: 'Salário',
      valor: 2000,
      tipo: TipoMovimentacao.receita,
      categoria: 'Salário',
    );
    service.cadastrar(
      descricao: 'Mercado',
      valor: 500.50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Alimentação',
    );

    expect(service.totalReceitas, 2000);
    expect(service.totalDespesas, 500.50);
    expect(service.saldo, 1499.50);
  });

  test('agrupa as despesas por categoria', () {
    service.cadastrar(
      descricao: 'Feira',
      valor: 120,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Alimentação',
    );
    service.cadastrar(
      descricao: 'Lanche',
      valor: 30,
      tipo: TipoMovimentacao.despesa,
      categoria: 'alimentação',
    );
    service.cadastrar(
      descricao: 'Ônibus',
      valor: 50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Transporte',
    );

    final gastos = service.gastosPorCategoria();
    expect(gastos['Alimentação'], 150);
    expect(gastos['Transporte'], 50);
    expect(gastos.keys.first, 'Alimentação');
  });

  test('recusa valores e textos inválidos', () {
    expect(
      () => service.cadastrar(
        descricao: '  ',
        valor: 10,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      ),
      throwsA(isA<ValidacaoException>()),
    );
    expect(
      () => service.cadastrar(
        descricao: 'Teste',
        valor: -5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      ),
      throwsA(isA<ValidacaoException>()),
    );
    expect(
      () => service.cadastrar(
        descricao: 'Teste',
        valor: double.infinity,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      ),
      throwsA(isA<ValidacaoException>()),
    );
  });

  test('remove pelo id e atualiza os totais', () {
    final receita = service.cadastrar(
      descricao: 'Freela',
      valor: 800,
      tipo: TipoMovimentacao.receita,
      categoria: 'Freelance',
    );
    service.cadastrar(
      descricao: 'Aluguel',
      valor: 300,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Moradia',
    );

    service.remover(receita.id);

    expect(service.quantidade, 1);
    expect(service.totalReceitas, 0);
    expect(service.saldo, -300);
    expect(() => service.remover('MOV-999'), throwsA(isA<ValidacaoException>()));
  });

  test('filtra por tipo e por categoria', () {
    service.carregarDadosDeExemplo();

    expect(service.filtrarPorTipo(TipoMovimentacao.receita).length, 2);
    expect(service.filtrarPorTipo(TipoMovimentacao.despesa).length, 4);
    expect(service.filtrarPorCategoria('moradia').length, 1);
    expect(service.filtrarPorCategoria('Viagem'), isEmpty);
  });

  test('o resumo assíncrono devolve os mesmos totais', () async {
    service.carregarDadosDeExemplo();

    final resumo = await service.carregarResumo(
      atraso: const Duration(milliseconds: 10),
    );

    expect(resumo.totalReceitas, closeTo(3950.50, 0.001));
    expect(resumo.totalDespesas, closeTo(2042.90, 0.001));
    expect(resumo.saldo, closeTo(1907.60, 0.001));
    expect(resumo.gastosPorCategoria.keys.first, 'Moradia');
  });

  test('formata valores em reais', () {
    expect(formatarMoeda(1234.5), r'R$ 1.234,50');
    expect(formatarMoeda(-80), r'-R$ 80,00');
    expect(formatarMoeda(0), r'R$ 0,00');
  });
}
