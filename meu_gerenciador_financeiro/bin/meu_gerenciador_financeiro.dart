import 'dart:io';
import 'package:meu_gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:meu_gerenciador_financeiro/movimentacao.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro(nomeSistema: 'Meu Gerenciador Financeiro');

  print('================================================');
  print('  ${gerenciador.nomeSistema}');
  print('  Bem-vinda! Organize receitas, despesas e saldo.');
  print('================================================');

  var executando = true;

  while (executando) {
    _exibirMenu();
    stdout.write('Escolha uma opção: ');
    final entrada = stdin.readLineSync()?.trim();

    if (entrada == null || entrada.isEmpty) {
      print('Opção inválida. Digite um número do menu.\n');
      continue;
    }

    switch (entrada) {
      case '1':
        _fluxoCadastro(gerenciador, TipoMovimentacao.receita);
        break;
      case '2':
        _fluxoCadastro(gerenciador, TipoMovimentacao.despesa);
        break;
      case '3':
        _fluxoListarTodas(gerenciador);
        break;
      case '4':
        _fluxoFiltrar(gerenciador);
        break;
      case '5':
        _fluxoRemover(gerenciador);
        break;
      case '6':
        await _fluxoResumoAssincrono(gerenciador);
        break;
      case '0':
        executando = false;
        print('\nEncerrando o gerenciador financeiro. Até logo!');
        break;
      default:
        print('Opção inválida ("$entrada"). Tente novamente.\n');
    }
  }
}

void _exibirMenu() {
  print('\n--- MENU PRINCIPAL ---');
  print('1 - Cadastrar receita');
  print('2 - Cadastrar despesa');
  print('3 - Consultar todas as movimentações');
  print('4 - Filtrar movimentações (tipo ou categoria)');
  print('5 - Remover movimentação por ID');
  print('6 - Consultar resumo financeiro');
  print('0 - Sair');
}

void _fluxoCadastro(
  GerenciadorFinanceiro gerenciador,
  TipoMovimentacao tipo,
) {
  print('\n--- Cadastro de ${tipo.rotulo} ---');

  stdout.write('Descrição: ');
  final descricao = stdin.readLineSync() ?? '';

  stdout.write('Valor em R\$ (ex: 150.00 ou 150,00): ');
  final valorTexto = (stdin.readLineSync() ?? '').trim().replaceAll(',', '.');

  stdout.write('Categoria: ');
  final categoria = stdin.readLineSync() ?? '';

  try {
    final valor = double.tryParse(valorTexto);
    if (valor == null) {
      throw const FormatException('Digite um número válido para o valor.');
    }

    gerenciador.cadastrarMovimentacao(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('${tipo.rotulo} cadastrada com sucesso!');
  } catch (e) {
    print('Erro ao cadastrar: ${_limparMensagemErro(e)}');
  }
}

void _fluxoListarTodas(GerenciadorFinanceiro gerenciador) {
  print('\n--- Movimentações Registradas ---');
  final lista = gerenciador.movimentacoes;

  if (lista.isEmpty) {
    print('Nenhuma movimentação cadastrada até o momento.');
    return;
  }

  for (final mov in lista) {
    print(mov.toString());
  }
}

void _fluxoFiltrar(GerenciadorFinanceiro gerenciador) {
  print('\n--- Filtrar Movimentações ---');
  print('1 - Filtrar por tipo (Receita ou Despesa)');
  print('2 - Filtrar por categoria');
  stdout.write('Escolha o tipo de filtro: ');
  final opcao = stdin.readLineSync()?.trim();

  if (opcao == '1') {
    print('1 - Receita | 2 - Despesa');
    stdout.write('Qual tipo deseja consultar? ');
    final tipoOpcao = stdin.readLineSync()?.trim();

    if (tipoOpcao == '1') {
      _imprimirListaFiltrada(
        gerenciador.filtrarPorTipo(TipoMovimentacao.receita),
        'receita',
      );
    } else if (tipoOpcao == '2') {
      _imprimirListaFiltrada(
        gerenciador.filtrarPorTipo(TipoMovimentacao.despesa),
        'despesa',
      );
    } else {
      print('Tipo inválido.');
    }
  } else if (opcao == '2') {
    stdout.write('Digite a categoria: ');
    final categoria = stdin.readLineSync() ?? '';
    try {
      final filtradas = gerenciador.filtrarPorCategoria(categoria);
      _imprimirListaFiltrada(filtradas, 'categoria "$categoria"');
    } catch (e) {
      print('Erro ao filtrar: ${_limparMensagemErro(e)}');
    }
  } else {
    print('Opção de filtro inválida.');
  }
}

void _imprimirListaFiltrada(List<Movimentacao> lista, String criterio) {
  if (lista.isEmpty) {
    print('Nenhuma movimentação encontrada para $criterio.');
    return;
  }
  for (final mov in lista) {
    print(mov.toString());
  }
}

void _fluxoRemover(GerenciadorFinanceiro gerenciador) {
  print('\n--- Remover Movimentação ---');
  if (gerenciador.movimentacoes.isEmpty) {
    print('Não há movimentações para remover.');
    return;
  }

  _fluxoListarTodas(gerenciador);
  stdout.write('Informe o ID da movimentação que deseja remover: ');
  final entradaId = stdin.readLineSync()?.trim();

  try {
    final id = int.tryParse(entradaId ?? '');
    if (id == null) {
      throw const FormatException('O ID deve ser um número inteiro.');
    }

    final removida = gerenciador.removerPorId(id);
    if (removida) {
      print('Movimentação de ID $id removida. Totais atualizados.');
    } else {
      print('Nenhuma movimentação encontrada com o ID $id.');
    }
  } catch (e) {
    print('Erro na remoção: ${_limparMensagemErro(e)}');
  }
}

Future<void> _fluxoResumoAssincrono(GerenciadorFinanceiro gerenciador) async {
  print('\nCarregando resumo financeiro, aguarde...');
  try {
    final resumo = await gerenciador.gerarResumoAssincrono();

    print('\n================ RESUMO FINANCEIRO ================');
    print('Total de receitas : ${Movimentacao.formatarReais(resumo.totalReceitas)}');
    print('Total de despesas : ${Movimentacao.formatarReais(resumo.totalDespesas)}');
    print('Saldo atual       : ${Movimentacao.formatarReais(resumo.saldo)}');
    print('---------------------------------------------------');
    print('Gastos por categoria:');

    if (resumo.gastosPorCategoria.isEmpty) {
      print('  Nenhuma despesa registrada.');
    } else {
      resumo.gastosPorCategoria.forEach((categoria, total) {
        print('  - $categoria: ${Movimentacao.formatarReais(total)}');
      });
    }
    print('===================================================');
  } catch (e) {
    print('Erro ao gerar o resumo: ${_limparMensagemErro(e)}');
  }
}

String _limparMensagemErro(Object erro) {
  final texto = erro.toString();
  if (texto.startsWith('Invalid argument (Not a null-terminated string):')) {
    return texto;
  }
  return texto.replaceFirst('Invalid argument(s): ', '').replaceFirst('FormatException: ', '');
}