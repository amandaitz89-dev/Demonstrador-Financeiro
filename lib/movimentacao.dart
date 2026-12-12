enum TipoMovimentacao {
  receita,
  despesa;

  String get rotulo => this == TipoMovimentacao.receita ? 'Receita' : 'Despesa';
}

class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;
  final DateTime dataHora;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? dataHora,
  }) : dataHora = dataHora ?? DateTime.now();

  String get valorFormatado => formatarReais(valor);

  static String formatarReais(double quantia) {
    final negativo = quantia < 0;
    final absoluto = quantia.abs().toStringAsFixed(2);
    final partes = absoluto.split('.');
    final inteiro = partes[0];
    final centavos = partes[1];

    final buffer = StringBuffer();
    for (int i = 0; i < inteiro.length; i++) {
      if (i > 0 && (inteiro.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(inteiro[i]);
    }

    final prefixo = negativo ? '-R\$ ' : 'R\$ ';
    return '$prefixo${buffer.toString()},$centavos';
  }

  @override
  String toString() {
    return '[$id] ${tipo.rotulo.toUpperCase()} | $descricao | $valorFormatado | Categoria: $categoria';
  }
}