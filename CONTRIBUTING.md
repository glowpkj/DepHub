# Contribuindo com o DepHub

Leia as [convenções do projeto](DEPHUB-CONVENCOES.txt) antes de editar. A seção 9 reúne as verificações exigidas para mudanças de código.

## Onde mexer

| Caminho | Conteúdo |
| --- | --- |
| `loader.lua` e `DepHub.lua` | Pontos de entrada. Os nomes fazem parte das URLs públicas. |
| `src/core/` | Código compartilhado de interface, configuração e runtime. |
| `src/games/` | Módulos por jogo, recursos e histórico de versões. |
| `tests/` | Validação estrutural e testes de regressão. |
| `diagnostics/` e `examples/` | Diagnósticos e exemplos. |
| `tools/` | Ferramentas de desenvolvimento. |
| `dist/DepHub.lua` | Artefato de release gerado. Edite a fonte em `src/` ou no ponto de entrada correspondente. |

## Primeira mudança

1. Abra a fonte do módulo relacionado e o teste mais próximo. Use os módulos vizinhos como referência para nomes e tratamento de erros.
2. Mantenha o diff no comportamento em questão e siga a seção 9 das convenções para validar a mudança.
3. Na revisão, indique o comportamento que mudou e quais verificações foram executadas.

A versão de Node.js e a versão da CLI Luau usadas pelo CI estão no [workflow de regressão](.github/workflows/regression.yml).
