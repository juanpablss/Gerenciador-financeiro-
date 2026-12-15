import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import '../models/tipo_movimentacao.dart';
import '../services/financas_service.dart';
import '../utils/formatador.dart';
import '../utils/validacao_exception.dart';
import 'entrada.dart';

const String nomeDoApp = 'MoneyTree';
const String _traco = '----------------------------------------';

/// categorias sugeridas no cadastro
const List<String> categoriasSugeridas = <String>[
  'Alimentação',
  'Moradia',
  'Transporte',
  'Lazer',
  'Salário',
];

/// Camada de apresentação: menu, leitura de opções e chamadas ao serviço
class App {
  App(this._service);

  final FinancasService _service;

  /// mantém o menu em execução até o usuário sair.
  Future<void> executar() async {
    _boasVindas();

    var executando = true;
    while (executando) {
      _mostrarMenu();
      final opcao = lerLinha('Escolha uma opção: ').trim();

      try {
        switch (opcao) {
          case '1':
            _cadastrar();
            break;
          case '2':
            _listar(_service.movimentacoes, titulo: 'Todas as movimentações');
            break;
          case '3':
            _filtrar();
            break;
          case '4':
            _remover();
            break;
          case '5':
            await _mostrarResumo();
            break;
          case '6':
            _carregarExemplos();
            break;
          case '0':
            executando = false;
            _despedida();
            break;
          case '':
            print('\n! Digite um número do menu.');
            break;
          default:
            print('\n! Opção "$opcao" não existe. Use de 0 a 6.');
        }
      } on ValidacaoException catch (e) {
        print('\n! ${e.mensagem}');
      } catch (e) {
        print('\n! Erro inesperado: $e');
      }

      if (executando) aguardarEnter();
    }
  }

  void _boasVindas() {
    print('\n$nomeDoApp - gerenciador financeiro');
    print('Registre o que entra e o que sai.');
    print('Dica: a opção 6 carrega dados de exemplo.');
  }

  void _mostrarMenu() {
    print('\n$_traco');
    print('MENU - saldo: ${formatarMoeda(_service.saldo)}');
    print(_traco);
    print('1 - Cadastrar movimentação');
    print('2 - Listar movimentações');
    print('3 - Filtrar por tipo ou categoria');
    print('4 - Remover movimentação');
    print('5 - Resumo financeiro');
    print('6 - Carregar dados de exemplo');
    print('0 - Sair');
  }

  void _despedida() {
    print('\nAté a próxima! ${_service.quantidade} movimentação(ões) '
        'registrada(s).');
  }

  void _cadastrar() {
    print('\nCADASTRAR MOVIMENTAÇÃO');
    print('1 - Ganhos   2 - Despesa');

    final tipo = TipoMovimentacao.aPartirDeTexto(lerLinha('Tipo: '));
    if (tipo == null) {
      throw ValidacaoException(
        'Tipo inválido. Digite 1 para ganhos ou 2 para despesa.',
      );
    }

    final descricao = lerTextoObrigatorio('Descrição: ', campo: 'A descrição');
    final valor = lerValor('Valor (R\$): ');
    final categoria = _lerCategoria();

    final movimentacao = _service.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('\n${movimentacao.id} registrada em ${movimentacao.tipo.rotulo}: '
        '${movimentacao.descricao} - ${formatarMoeda(movimentacao.valor)} '
        '(${movimentacao.categoria})');
    print('Saldo: ${formatarMoeda(_service.saldo)}');
  }

  String _lerCategoria() {
    print('\nCategorias sugeridas:');
    for (var i = 0; i < categoriasSugeridas.length; i++) {
      print('${i + 1} - ${categoriasSugeridas[i]}');
    }

    final resposta = lerTextoObrigatorio(
      'Categoria (número ou nome): ',
      campo: 'A categoria',
    );

    final numero = int.tryParse(resposta);
    if (numero != null) {
      if (numero < 1 || numero > categoriasSugeridas.length) {
        throw ValidacaoException(
          'Categoria $numero não existe. '
          'Use de 1 a ${categoriasSugeridas.length} ou digite um nome.',
        );
      }
      return categoriasSugeridas[numero - 1];
    }

    return resposta;
  }

  void _carregarExemplos() {
    final criadas = _service.carregarDadosDeExemplo();
    print('\n${criadas.length} movimentações de exemplo cadastradas.');
    _listar(criadas, titulo: 'Dados de exemplo');
  }

  void _listar(List<Movimentacao> movimentacoes, {required String titulo}) {
    print('\n$titulo (${movimentacoes.length} registro(s))');

    if (movimentacoes.isEmpty) {
      print('Nada para mostrar.');
      return;
    }

    print(_traco);
    print('${'ID'.padRight(9)}${'TIPO'.padRight(5)}${'DESCRIÇÃO'.padRight(21)}'
        '${'CATEGORIA'.padRight(14)}${'VALOR'.padLeft(13)}');
    print(_traco);

    for (final m in movimentacoes) {
      final valor =
          m.ehReceita ? formatarMoeda(m.valor) : '-${formatarMoeda(m.valor)}';
      print(
          '${m.id.padRight(9)}${m.tipo.sinal.padRight(5)}${limitar(m.descricao, 21)} '
          '${limitar(m.categoria, 13)} ${valor.padLeft(13)}');
    }
  }

  void _filtrar() {
    print('\nFILTRAR MOVIMENTAÇÕES');

    if (_service.vazio) {
      print('Nada cadastrado para filtrar.');
      return;
    }

    print('1 - Por tipo');
    print('2 - Por categoria');
    final escolha = lerLinha('Filtrar por: ').trim();

    switch (escolha) {
      case '1':
        print('\n1 - Ganhos   2 - Despesas');
        final tipo = TipoMovimentacao.aPartirDeTexto(lerLinha('Tipo: '));
        if (tipo == null) {
          throw ValidacaoException(
            'Tipo inválido. Digite 1 para ganhos ou 2 para despesa.',
          );
        }
        _listar(_service.filtrarPorTipo(tipo), titulo: tipo.rotulo);
        break;
      case '2':
        final categorias = _service.categoriasCadastradas().join(', ');
        print('\nCategorias em uso: $categorias');
        final categoria = lerTextoObrigatorio(
          'Categoria: ',
          campo: 'A categoria',
        );
        final encontradas = _service.filtrarPorCategoria(categoria);
        if (encontradas.isEmpty) {
          print('\n! Nada na categoria "$categoria".');
          return;
        }
        _listar(encontradas, titulo: 'Categoria $categoria');
        break;
      default:
        throw ValidacaoException(
          'Filtro inválido. Digite 1 (tipo) ou 2 (categoria).',
        );
    }
  }

  void _remover() {
    print('\nREMOVER MOVIMENTAÇÃO');

    if (_service.vazio) {
      print('A lista está vazia.');
      return;
    }

    _listar(_service.movimentacoes, titulo: 'Movimentações atuais');
    final id = lerTextoObrigatorio(
      'Id da movimentação (ex.: MOV-001): ',
      campo: 'O identificador',
    );

    final removida = _service.remover(id);
    print('\n${removida.id} removida: ${removida.descricao} '
        '(${formatarMoeda(removida.valor)})');
    print('Saldo: ${formatarMoeda(_service.saldo)}');
  }

  Future<void> _mostrarResumo() async {
    print('\nRESUMO FINANCEIRO');
    print('Somando...');
    final resumo = await _service.carregarResumo();

    if (resumo.estaVazio) {
      print('Nada cadastrado ainda. Use a opção 1 ou a 6.');
      return;
    }

    print(_traco);
    print('Movimentações: ${resumo.quantidadeMovimentacoes}');
    print('Ganhos:   ${formatarMoeda(resumo.totalReceitas)}');
    print('Despesas: ${formatarMoeda(resumo.totalDespesas)}');
    print('Saldo:    ${formatarMoeda(resumo.saldo)}');
    print(_traco);

    _mostrarGastosPorCategoria(resumo);
  }

  void _mostrarGastosPorCategoria(ResumoFinanceiro resumo) {
    print('\nGASTOS POR CATEGORIA');

    if (resumo.gastosPorCategoria.isEmpty) {
      print('Nenhuma despesa cadastrada.');
      return;
    }

    resumo.gastosPorCategoria.forEach((categoria, total) {
      final percentual = (total / resumo.totalDespesas) * 100;
      print('${limitar(categoria, 14)} ${formatarMoeda(total).padLeft(13)} '
          '${percentual.toStringAsFixed(1).padLeft(5)}%');
    });
  }
}
