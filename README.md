# COMPREDE

Rotina AutoLISP para AutoCAD e Civil 3D que calcula automaticamente a extensão total de vias contidas dentro de cada bacia e insere o resultado diretamente no desenho.

## Visão Geral

O comando `COMPREDE` foi desenvolvido para auxiliar estudos hidrológicos, drenagem urbana e planejamento de infraestrutura, calculando o comprimento de vias localizado dentro de áreas delimitadas por polilinhas.

A rotina percorre todas as bacias presentes na layer `Divisão-bacia`, analisa todas as entidades do tipo `LINE` do desenho e determina quais trechos pertencem a cada bacia.

Ao final do processamento, o valor total da extensão viária é inserido no centro de cada bacia e também exibido na linha de comando.

## Funcionalidades

- Calcula a extensão total de vias dentro de cada bacia.
- Considera linhas totalmente ou parcialmente contidas na bacia.
- Detecta interseções entre vias e limites da bacia.
- Soma apenas os trechos efetivamente internos.
- Insere o resultado automaticamente no desenho.
- Processa todas as bacias em uma única execução.
- Exibe os resultados na linha de comando do AutoCAD.

## Requisitos

### Bacias

As bacias devem estar na layer:

```text
Divisão-bacia
```

As geometrias devem ser polilinhas fechadas.

### Vias

As vias devem estar desenhadas como entidades do tipo:

```text
LINE
```

## Instalação

### Método 1 - APPLOAD

1. Baixe o arquivo `COMPREDE.lsp`.
2. Execute:

```text
APPLOAD
```

3. Carregue o arquivo.
4. Execute o comando `COMPREDE`.

### Método 2 - Startup Suite

Para carregamento automático:

1. Execute:

```text
APPLOAD
```

2. Clique em **Contents...**
3. Adicione o arquivo `COMPREDE.lsp`.

## Utilização

Execute:

```text
COMPREDE
```

A rotina irá:

1. Localizar todas as bacias na layer `Divisão-bacia`.
2. Localizar todas as linhas do desenho.
3. Verificar quais trechos de vias estão dentro de cada bacia.
4. Somar os comprimentos internos.
5. Inserir um texto no centro da bacia.

## Exemplo

### Entrada

```text
Divisão-bacia
├── Bacia 01
├── Bacia 02

Ruas
├── Rua A
├── Rua B
├── Rua C
```

### Saída

```text
Bacia 01
Extensão: 1245.30

Bacia 02
Extensão: 876.42
```

## Aplicações

- Estudos hidrológicos.
- Drenagem urbana.
- Planejamento viário.
- Bacias de contribuição.
- Relatórios de infraestrutura.
- Quantificação de rede viária.
- Estudos de urbanização.

## Metodologia

A rotina utiliza o algoritmo de interseção entre linhas e polígonos para determinar exatamente quais segmentos das vias pertencem a cada bacia.

Quando uma rua atravessa o limite de uma bacia, apenas o trecho interno é contabilizado.

## Observações

O resultado é exibido em unidades do próprio desenho.

Certifique-se de que o sistema de unidades do projeto esteja corretamente configurado antes da execução.

## Limitações

- As bacias devem ser polígonos fechados.
- Somente entidades do tipo `LINE` são consideradas.
- Polylines, Splines e Arcs não são analisados como vias.
- Geometrias inconsistentes podem produzir resultados imprecisos.

## Licença

Este projeto está licenciado sob a licença MIT.

Consulte o arquivo `LICENSE` para mais informações.
