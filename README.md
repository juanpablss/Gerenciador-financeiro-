# MoneyTree 🌳 — Gerenciador Financeiro Pessoal

- **Projeto:** MoneyTree - gerenciador financeiro
- **Aluno(a):** Jonas Davi Nogueira Sena e Juan Pablo de Sousa Silva
- **Trilha:** Desenvolvimento com Dart

Aplicação de terminal escrita em Dart puro para registrar ganhos e despesas,
filtrar movimentações e acompanhar, por categoria, para onde o dinheiro está
indo. Todos os dados ficam em memória durante a execução.

## Funcionalidades

| Opção | O que faz |
|-------|-----------|
| 1 | Cadastra uma movimentação (tipo, descrição, valor e categoria) |
| 2 | Lista as movimentações com id, tipo ([+]/[-]), descrição, categoria e valor |
| 3 | Filtra por tipo (ganhos/despesa) ou por categoria |
| 4 | Remove uma movimentação pelo id e atualiza os totais |
| 5 | Mostra o resumo financeiro (consulta assíncrona) |
| 6 | Carrega dados de exemplo para teste |
| 0 | Encerra o programa |

Cada movimentação guarda **id único** (`MOV-001`, `MOV-002`, ...), descrição,
valor, tipo e categoria. Categorias sugeridas: Alimentação, Moradia,
Transporte, Lazer e Salário — o usuário também pode digitar a sua própria.

## Tecnologias

- Dart SDK 3.5 ou superior (nenhuma dependência externa em tempo de execução)
- `package:test` apenas para os testes automatizados

## Como executar

```bash
dart pub get
dart run
```

Para rodar os testes automatizados:

```bash
dart test
```

## Estrutura

```
money_tree/
├── bin/
│   └── money_tree.dart               # ponto de entrada (main)
├── lib/
│   ├── models/
│   │   ├── movimentacao.dart         # classe Movimentacao
│   │   ├── resumo_financeiro.dart    # totais e saldo
│   │   └── tipo_movimentacao.dart    # enum ganhos/despesa
│   ├── services/
│   │   └── financas_service.dart     # regras financeiras (List + Map)
│   ├── ui/
│   │   ├── app.dart                  # menu e apresentação no terminal
│   │   └── entrada.dart              # leitura com stdin.readLineSync()
│   └── utils/
│       ├── formatador.dart           # R$ 1.234,56 e datas
│       └── validacao_exception.dart  # erros de validação
└── test/
    └── financas_service_test.dart    # totais, filtros, validações e resumo
```

## Conceitos de Dart aplicados

- **Orientação a objetos:** `Movimentacao`, `ResumoFinanceiro`, `FinancasService`
  e `App`, com construtores nomeados e `enum` com campos (`TipoMovimentacao`).
- **Coleções:** uma `List<Movimentacao>` guarda os registros e um
  `Map<String, double>` agrupa as despesas por categoria, ordenadas da maior
  para a menor.
- **Controle de fluxo:** `while` mantém o menu ativo, `switch` trata as opções
  e `where`/`fold` calculam os totais.
- **Assincronismo:** `carregarResumo()` é um `Future` com `Future.delayed`,
  consumido com `async`/`await`, exibindo "Somando..." antes do resultado.
- **Tratamento de erros:** validações lançam `ValidacaoException`, capturada
  com `try/catch` dentro do laço do menu — entrada inválida nunca derruba o
  programa.

## Testes realizados

| Cenário | Resultado esperado |
|---------|--------------------|
| Cadastro de ganho e despesa | Registros aparecem na listagem com id sequencial |
| Filtro por tipo | Mostra apenas ganhos (2) ou apenas despesas (4) |
| Filtro por categoria inexistente | Mensagem "Nada na categoria ..." |
| Remoção de `MOV-004` (Aluguel) | Despesas caem para R$ 892,90 e o saldo sobe para R$ 3.057,60 |
| Remoção de id inexistente | Mensagem de erro sem encerrar o programa |
| Valor `abc`, `0` ou `-50` | Mensagem de validação e retorno ao menu |
| Descrição ou categoria vazias | Cadastro recusado com aviso |
| Opção de menu `9` ou vazia | Aviso de opção inválida e menu continua |
| Resumo financeiro | Mensagem de carregamento antes dos totais |
| Saldo negativo (só despesas) | Saldo exibido com sinal negativo |

Os cálculos também são verificados automaticamente em
`test/financas_service_test.dart` (`dart test`), incluindo totais, agrupamento
por categoria, validações e o resumo assíncrono.

## Dificuldade encontrada e aprendizado

A parte mais trabalhosa foi o agrupamento das despesas por categoria: digitar
"mercado" e "Mercado" criava dois grupos diferentes no `Map` e o resumo ficava
errado. Resolvi padronizando a categoria no momento do cadastro, reaproveitando
o nome já existente quando a comparação em minúsculas coincide. Com isso aprendi
na prática como um `Map` usa a igualdade da chave e por que vale normalizar os
dados na entrada, antes de armazená-los. Também entendi melhor o papel de
`async`/`await`: o `Future.delayed` do resumo mostrou que o programa continua
respondendo enquanto espera, e que o `await` só segura o ponto exato do código
que depende do resultado.
