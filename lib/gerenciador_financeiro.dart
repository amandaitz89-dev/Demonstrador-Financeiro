import 'movimentacao.dart';

class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<String, double> gastosPorCategoria;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

class GerenciadorFinanceiro {
  final String nomeSistema;
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  GerenciadorFinanceiro({this.nomeSistema = 'Meu Gerenciador Financeiro'});

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  void cadastrarMovimentacao({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final descricaoLimpa = descricao.trim();
    final categoriaLimpa = categoria.trim();

    if (descricaoLimpa.isEmpty) {
      throw ArgumentError('A descrição não pode ficar vazia.');
    }
    if (categoriaLimpa.isEmpty) {
      throw ArgumentError('A categoria não pode ficar vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser numérico, positivo e finito.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: categoriaLimpa,
    );

    _movimentacoes.add(movimentacao);
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((m) => m.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ArgumentError('Informe uma categoria válida para filtrar.');
    }
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == alvo)
        .toList();
  }

  bool removerPorId(int id) {
    final tamanhoAntes = _movimentacoes.length;
    _movimentacoes.removeWhere((m) => m.id == id);
    return _movimentacoes.length < tamanhoAntes;
  }

  double calcularTotalReceitas() {
    return _movimentacoes
        .where((m) => m.tipo == TipoMovimentacao.receita)
        .fold(0.0, (soma, m) => soma + m.valor);
  }

  double calcularTotalDespesas() {
    return _movimentacoes
        .where((m) => m.tipo == TipoMovimentacao.despesa)
        .fold(0.0, (soma, m) => soma + m.valor);
  }

  double calcularSaldo() {
    return calcularTotalReceitas() - calcularTotalDespesas();
  }

  Map<String, double> agruparDespesasPorCategoria() {
    final Map<String, double> mapaCategorias = {};

    for (final mov in _movimentacoes) {
      if (mov.tipo == TipoMovimentacao.despesa) {
        mapaCategorias[mov.categoria] =
            (mapaCategorias[mov.categoria] ?? 0.0) + mov.valor;
      }
    }

    return mapaCategorias;
  }

  Future<ResumoFinanceiro> gerarResumoAssincrono() async {
    await Future.delayed(const Duration(seconds: 1));

    final receitas = calcularTotalReceitas();
    final despesas = calcularTotalDespesas();
    final saldo = receitas - despesas;
    final porCategoria = agruparDespesasPorCategoria();

    return ResumoFinanceiro(
      totalReceitas: receitas,
      totalDespesas: despesas,
      saldo: saldo,
      gastosPorCategoria: porCategoria,
    );
  }
}