# Meu Gerenciador Financeiro

Aplicação de linha de comando (CLI) desenvolvida em Dart para registrar receitas e despesas, consultar movimentações, aplicar filtros, remover registros por ID e visualizar o resumo financeiro com gastos por categoria.

## Integrante e Trilha
- **Integrante:** Amanda Araújo Almeida (participação individual)
- **Trilha:** Desenvolvimento Mobile — Trilhas Inova 3

## Funcionalidades
- Cadastro de receitas e despesas com validação de descrição, categoria e valor positivo finito.
- Listagem de todas as movimentações com identificador único.
- Filtro por tipo (`receita` ou `despesa`) ou por categoria.
- Remoção de movimentação por ID com atualização imediata dos cálculos.
- Resumo financeiro assíncrono (`Future`, `async`, `await` e `Future.delayed`) exibindo total de receitas, total de despesas, saldo (podendo ficar negativo) e despesas agrupadas por categoria em reais (`R$`).
- Site do gerenciador financeiro https://amandaitz89-dev.github.io/Demonstrador-Financeiro/
- Link video no youtube https://youtu.be/ZHE0RDBa8PQ?feature=shared

## Como Executar
Dentro da pasta do projeto, execute no terminal:

```bash
dart run
