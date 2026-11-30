# Gerenciador de Dependências de Mods de Minecraft (Prolog)

Projeto avaliativo da disciplina **Lógica para Ciência da Computação** (UNIVASF).
Autor: **Thiago Barbosa Oliveira**

## Descrição

Quem monta um modpack de Minecraft precisa saber, para cada mod, quais bibliotecas baixar junto, se ele roda no loader e na versão escolhidos e se conflita com outro mod. Errar qualquer uma dessas coisas faz o jogo fechar na inicialização.

Este sistema em Prolog representa mods **reais** do Minecraft **1.21.1 com NeoForge** como uma base de conhecimento. Com regras lógicas, ele responde:

- O que preciso baixar para instalar um mod? (dependências diretas e indiretas)
- Esse mod funciona no meu pack? Se não, por quê?
- Dois mods podem ficar juntos ou geram conflito (mesmo que indireto)?
- O que para de funcionar se eu remover um mod?
- Qual é a biblioteca mais crítica do pack?
- Quais mods de uma categoria posso usar?
- Uma lista de mods forma um pack válido?

As dependências formam um **grafo dirigido**, e a regra principal (`depende/2`) calcula o **fecho transitivo** desse grafo de forma recursiva.

## Como executar

Requisito: [SWI-Prolog](https://www.swi-prolog.org/Download.html).

1. Abra um terminal (no Windows, PowerShell ou Prompt de Comando) na pasta do projeto.
2. Carregue o arquivo:
   ```bash
   swipl gerenciador_mods.pl
   ```
   No Windows, também dá para abrir o arquivo com duplo clique, se o `.pl` estiver associado ao SWI-Prolog.
3. No prompt `?-`, digite `ajuda.` para ver a lista de consultas.

Dicas de uso:
- Toda consulta termina com **ponto final**.
- Quando há várias respostas, aperte **`;`** para ver a próxima ou **Enter** para parar.
- `halt.` sai do Prolog e `make.` recarrega o arquivo depois de uma edição.

## Base de conhecimento

| Fato | Significado | Quantidade |
|---|---|---|
| `pack_alvo(Loader, Versao)` | loader e versão do pack sendo montado | 1 |
| `mod(Id, Nome, Loader, Versao, Categoria)` | mods cadastrados | 34 |
| `requer(Mod, Dep)` | dependência direta | 21 |
| `conflita(A, B)` | mods que não podem ficar juntos | 1 |

Categorias: tecnologia, magia, armazenamento, utilidade, exploração, decoração, comida, performance, criaturas e biblioteca. Quatro mods de propósito são de outro loader ou versão (Alex's Mobs, Citadel, Mod Menu e Fabric API), para testar as regras de incompatibilidade.

## Regras

| # | Regra | O que faz |
|---|---|---|
| 1 | `depende/2` | dependência direta ou indireta (**recursiva**) |
| 2 | `dependencias/2` | lista ordenada, sem repetição, de todas as dependências |
| 3 | `lista_instalacao/2` | o mod + tudo que ele precisa |
| 4 | `compativel_direto/1` | loader e versão iguais aos do pack |
| 5 | `compativel/1` | o mod e **todas** as dependências são compatíveis (`forall`) |
| 6 | `motivo_incompatibilidade/2` | explica por que não serve (loader, versão ou dependência) |
| 7 | `conflito/2` | torna o conflito simétrico |
| 8 | `usa/2`, `geram_conflito/2` | conflito direto **ou indireto** (via dependências) |
| 9 | `quebra_se_remover/2`, `afetados_por_remocao/2` | dependência reversa |
| 10 | `num_dependentes/2`, `biblioteca_mais_usada/2` | conta dependentes e acha a biblioteca mais crítica |
| 11 | `sugerir/2` | recomenda mods compatíveis por categoria |
| 12 | `faltando/2`, `conflito_no_pack/3`, `incompativel_no_pack/2`, `pack_valido/1` | valida um pack inteiro (usa negação por falha `\+`) |

Predicados de saída formatada para a demonstração: `instalar/1`, `verificar_pack/1` e `ajuda/0`.

### A regra recursiva

```prolog
depende(Mod, Dep) :- requer(Mod, Dep).                    % caso base
depende(Mod, Dep) :- requer(Mod, X), depende(X, Dep).     % passo recursivo
```

É a mesma ideia da regra `ancestral` em árvores genealógicas. O GTBC's Spellbooks requer o Iron's Spells, que requer o GeckoLib. Logo, o GTBC's Spellbooks depende do GeckoLib.

## Exemplos de consultas

**1. Dependências diretas e indiretas (recursão)**
```prolog
?- depende(gtbcs_spellbooks, D).
D = irons_spellbooks ;
D = gtbcs_spell_lib ;
D = curios ;
D = geckolib ;
D = player_animator ;
false.
```

**2. Lista do que baixar**
```prolog
?- lista_instalacao(merequester, L).
L = [merequester, ae2, guideme].
```

**3. Relatório de instalação**
```prolog
?- instalar(applied_mekanistics).
Para instalar Applied Mekanistics você precisa de 4 arquivo(s):
  - Applied Mekanistics (neoforge 1.21.1)
  - Applied Energistics 2 (neoforge 1.21.1)
  - GuideME (neoforge 1.21.1)
  - Mekanism (neoforge 1.21.1)
Status: compatível com o pack.
true.
```

**4. Compatibilidade e motivo**
```prolog
?- compativel(alexs_mobs).
false.

?- motivo_incompatibilidade(alexs_mobs, M).
M = loader_errado(forge) ;
M = versao_errada('1.20.1') ;
M = dependencia_incompativel(citadel) ;
false.
```

**5. Conflito indireto**
```prolog
?- geram_conflito(iris, embeddium).
true .
```
O Iris não conflita diretamente com o Embeddium, mas ele requer o Sodium, e o Sodium conflita com o Embeddium.

**6. O que quebra se eu remover**
```prolog
?- afetados_por_remocao(guideme, L).
L = [ae2, applied_mekanistics, merequester].
```

**7. Biblioteca mais crítica**
```prolog
?- biblioteca_mais_usada(M, N).
M = guideme,
N = 3.
```

**8. Sugestões por categoria**
```prolog
?- sugerir(magia, M).
M = irons_spellbooks ;
M = gtbcs_spellbooks ;
false.

?- sugerir(utilidade, M).
M = jei ;
M = jade ;
false.
```
(O Mod Menu é de utilidade, mas não aparece porque é do Fabric.)

**9. Validação de um pack**
```prolog
?- verificar_pack([create, iris, embeddium, waystones]).
Verificando pack com 4 mod(s)...
  Dependências faltando: [balm,sodium]
  Conflito: embeddium x iris
Resultado: pack INVÁLIDO.
true.

?- verificar_pack([create, create_additions, jei, waystones, balm]).
Verificando pack com 5 mod(s)...
Resultado: pack VÁLIDO.
true.
```

## Conceitos de lógica usados

- **Fatos e regras** (cláusulas de Horn)
- **Recursão** e fecho transitivo de uma relação (`depende/2`)
- **Conjunção** no corpo das regras e **disjunção** com várias cláusulas (`motivo_incompatibilidade/2`, `conflito/2`)
- **Quantificador universal** com `forall/2` (`compativel/1`)
- **Negação por falha** com `\+` (`pack_valido/1`, `faltando/2`)
- **Relações simétrica e reflexiva** (`conflito/2`, `usa/2`)
- Agregação com `findall/3`, `setof/3` e `aggregate_all/3`

## Arquivos

- `gerenciador_mods.pl`: código-fonte comentado
- `apresentacao.pdf`: slides da apresentação
- `README.md`: este arquivo

> As dependências foram conferidas nas páginas dos mods no Modrinth e no CurseForge para a versão 1.21.1 (NeoForge). Elas podem mudar em versões futuras dos mods.
