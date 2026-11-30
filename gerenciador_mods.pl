:- encoding(utf8).
/* ==========================================================================
   GERENCIADOR DE DEPENDÊNCIAS DE MODS DE MINECRAFT
   --------------------------------------------------------------------------
   Disciplina : Lógica para Ciência da Computação - UNIVASF
   Autor      : Thiago Barbosa Oliveira
   Linguagem  : Prolog (SWI-Prolog)

   Situação-problema:
   Quem monta um modpack precisa saber, para cada mod, quais bibliotecas
   baixar junto, se ele roda no loader/versão escolhidos e se ele entra em
   conflito com outro mod. Fazer isso na mão é cansativo e gera crash.
   Este sistema representa os mods e suas relações como FATOS e usa REGRAS
   lógicas (inclusive recursivas) para responder essas perguntas.

   Como usar:
       $ swipl gerenciador_mods.pl
       ?- ajuda.
   ========================================================================== */


/* ==========================================================================
   1. CONFIGURAÇÃO DO MODPACK
   pack_alvo(Loader, VersaoDoJogo): loader e versão do pack que está
   sendo montado. Todos os testes de compatibilidade usam este fato.
   ========================================================================== */
pack_alvo(neoforge, '1.21.1').


/* ==========================================================================
   2. BASE DE CONHECIMENTO: MODS
   mod(Id, NomeExibido, Loader, VersaoDoJogo, Categoria)
   Categorias: tecnologia, magia, armazenamento, utilidade, exploracao,
               decoracao, comida, performance, criaturas, biblioteca
   (biblioteca = mod que não adiciona conteúdo; só serve de base p/ outros)
   ========================================================================== */

% --- Tecnologia ---
mod(create,              'Create',                      neoforge, '1.21.1', tecnologia).
mod(create_additions,    'Create Crafts & Additions',   neoforge, '1.21.1', tecnologia).
mod(mekanism,            'Mekanism',                    neoforge, '1.21.1', tecnologia).
mod(mekanism_generators, 'Mekanism Generators',         neoforge, '1.21.1', tecnologia).
mod(mekanism_tools,      'Mekanism Tools',              neoforge, '1.21.1', tecnologia).
mod(ae2,                 'Applied Energistics 2',       neoforge, '1.21.1', tecnologia).
mod(merequester,         'ME Requester',                neoforge, '1.21.1', tecnologia).
mod(applied_mekanistics, 'Applied Mekanistics',         neoforge, '1.21.1', tecnologia).

% --- Magia ---
mod(irons_spellbooks,    'Iron''s Spells ''n Spellbooks', neoforge, '1.21.1', magia).
mod(gtbcs_spellbooks,    'GTBC''s Spellbooks',          neoforge, '1.21.1', magia).

% --- Armazenamento ---
mod(sophisticated_backpacks, 'Sophisticated Backpacks', neoforge, '1.21.1', armazenamento).
mod(sophisticated_storage,   'Sophisticated Storage',   neoforge, '1.21.1', armazenamento).

% --- Utilidade / exploração / decoração / comida ---
mod(jei,                 'Just Enough Items (JEI)',     neoforge, '1.21.1', utilidade).
mod(jade,                'Jade',                        neoforge, '1.21.1', utilidade).
mod(waystones,           'Waystones',                   neoforge, '1.21.1', exploracao).
mod(supplementaries,     'Supplementaries',             neoforge, '1.21.1', decoracao).
mod(amendments,          'Amendments',                  neoforge, '1.21.1', decoracao).
mod(farmers_delight,     'Farmer''s Delight',           neoforge, '1.21.1', comida).

% --- Performance / gráficos ---
mod(sodium,              'Sodium',                      neoforge, '1.21.1', performance).
mod(sodium_extra,        'Sodium Extra',                neoforge, '1.21.1', performance).
mod(iris,                'Iris Shaders',                neoforge, '1.21.1', performance).
mod(embeddium,           'Embeddium',                   neoforge, '1.21.1', performance).

% --- Bibliotecas ---
mod(guideme,             'GuideME',                     neoforge, '1.21.1', biblioteca).
mod(curios,              'Curios API',                  neoforge, '1.21.1', biblioteca).
mod(geckolib,            'GeckoLib',                    neoforge, '1.21.1', biblioteca).
mod(player_animator,     'playerAnimator',              neoforge, '1.21.1', biblioteca).
mod(gtbcs_spell_lib,     'GTBC''s SpellLib',            neoforge, '1.21.1', biblioteca).
mod(balm,                'Balm',                        neoforge, '1.21.1', biblioteca).
mod(sophisticated_core,  'Sophisticated Core',          neoforge, '1.21.1', biblioteca).
mod(moonlight,           'Moonlight Lib',               neoforge, '1.21.1', biblioteca).

% --- Mods de OUTRO loader/versão (servem para testar incompatibilidade) ---
mod(alexs_mobs,          'Alex''s Mobs',                forge,    '1.20.1', criaturas).
mod(citadel,             'Citadel',                     forge,    '1.20.1', biblioteca).
mod(mod_menu,            'Mod Menu',                    fabric,   '1.21.1', utilidade).
mod(fabric_api,          'Fabric API',                  fabric,   '1.21.1', biblioteca).


/* ==========================================================================
   3. BASE DE CONHECIMENTO: DEPENDÊNCIAS DIRETAS
   requer(Mod, Dependencia): Mod não funciona sem Dependencia instalada.
   (Dados conferidos nas páginas dos mods no Modrinth/CurseForge, 1.21.1)
   ========================================================================== */
requer(create_additions,        create).
requer(mekanism_generators,     mekanism).
requer(mekanism_tools,          mekanism).
requer(ae2,                     guideme).
requer(merequester,             ae2).
requer(applied_mekanistics,     ae2).
requer(applied_mekanistics,     mekanism).
requer(irons_spellbooks,        curios).
requer(irons_spellbooks,        geckolib).
requer(irons_spellbooks,        player_animator).
requer(gtbcs_spellbooks,        irons_spellbooks).
requer(gtbcs_spellbooks,        gtbcs_spell_lib).
requer(sophisticated_backpacks, sophisticated_core).
requer(sophisticated_storage,   sophisticated_core).
requer(waystones,               balm).
requer(supplementaries,         moonlight).
requer(amendments,              moonlight).
requer(sodium_extra,            sodium).
requer(iris,                    sodium).
requer(alexs_mobs,              citadel).
requer(mod_menu,                fabric_api).


/* ==========================================================================
   4. BASE DE CONHECIMENTO: CONFLITOS
   conflita(A, B): A e B não podem estar no mesmo pack.
   Sodium e Embeddium substituem o mesmo motor de renderização.
   ========================================================================== */
conflita(sodium, embeddium).


/* ==========================================================================
   5. REGRAS LÓGICAS
   ========================================================================== */

% --------------------------------------------------------------------------
% REGRA 1 - depende(Mod, Dep)   [RECURSIVA]
% Dep é dependência DIRETA ou INDIRETA de Mod.
% É o fecho transitivo da relação requer/2 (como "ancestral" na árvore
% genealógica): se A requer B e B requer C, então A depende de C.
% --------------------------------------------------------------------------
depende(Mod, Dep) :-                 % caso base: dependência direta
    requer(Mod, Dep).
depende(Mod, Dep) :-                 % passo recursivo: dependência de uma dependência
    requer(Mod, Intermediario),
    depende(Intermediario, Dep).

% --------------------------------------------------------------------------
% REGRA 2 - dependencias(Mod, Lista)
% Lista ordenada e sem repetição de TODAS as dependências de Mod.
% findall junta todas as respostas de depende/2; sort remove duplicatas.
% --------------------------------------------------------------------------
dependencias(Mod, Lista) :-
    mod(Mod, _, _, _, _),
    findall(D, depende(Mod, D), Ds),
    sort(Ds, Lista).

% --------------------------------------------------------------------------
% REGRA 3 - lista_instalacao(Mod, Lista)
% Tudo que precisa ser baixado: o próprio mod + suas dependências.
% --------------------------------------------------------------------------
lista_instalacao(Mod, [Mod | Deps]) :-
    dependencias(Mod, Deps).

% --------------------------------------------------------------------------
% REGRA 4 - compativel_direto(Mod)
% O próprio mod usa o mesmo loader E a mesma versão do pack (conjunção).
% --------------------------------------------------------------------------
compativel_direto(Mod) :-
    pack_alvo(Loader, Versao),
    mod(Mod, _, Loader, Versao, _).

% --------------------------------------------------------------------------
% REGRA 5 - compativel(Mod)
% Mod é compatível se ele E TODAS as suas dependências são compatíveis.
% forall(C, A) equivale a "para todo X, se C(X) então A(X)" (quantificador
% universal), ou seja: não existe dependência incompatível.
% --------------------------------------------------------------------------
compativel(Mod) :-
    compativel_direto(Mod),
    forall(depende(Mod, D), compativel_direto(D)).

% --------------------------------------------------------------------------
% REGRA 6 - motivo_incompatibilidade(Mod, Motivo)
% Explica POR QUE um mod não serve no pack. Três casos possíveis.
% --------------------------------------------------------------------------
motivo_incompatibilidade(Mod, loader_errado(L)) :-
    pack_alvo(LoaderPack, _),
    mod(Mod, _, L, _, _),
    L \= LoaderPack.
motivo_incompatibilidade(Mod, versao_errada(V)) :-
    pack_alvo(_, VersaoPack),
    mod(Mod, _, _, V, _),
    V \= VersaoPack.
motivo_incompatibilidade(Mod, dependencia_incompativel(D)) :-
    depende(Mod, D),
    \+ compativel_direto(D).          % \+ = negação por falha ("não é provável que")

% --------------------------------------------------------------------------
% REGRA 7 - conflito(A, B)
% Torna a relação conflita/2 SIMÉTRICA: se A conflita com B, B conflita com A.
% --------------------------------------------------------------------------
conflito(A, B) :- conflita(A, B).
conflito(A, B) :- conflita(B, A).

% --------------------------------------------------------------------------
% REGRA 8 - usa(Mod, X) e geram_conflito(A, B)
% usa/2: X é o próprio Mod ou uma dependência dele (relação reflexiva).
% geram_conflito/2: A e B não podem ficar juntos se algo que A usa conflita
% com algo que B usa. Ex.: Iris usa Sodium, e Sodium conflita com Embeddium,
% então Iris e Embeddium geram conflito (conflito INDIRETO).
% --------------------------------------------------------------------------
usa(Mod, Mod) :- mod(Mod, _, _, _, _).
usa(Mod, X)   :- depende(Mod, X).

geram_conflito(A, B) :-
    usa(A, X),
    usa(B, Y),
    conflito(X, Y).

% --------------------------------------------------------------------------
% REGRA 9 - quebra_se_remover(Mod, Afetado) e afetados_por_remocao(Mod, L)
% Dependência REVERSA: quem deixa de funcionar se Mod for removido.
% Reaproveita a regra recursiva com os argumentos invertidos.
% --------------------------------------------------------------------------
quebra_se_remover(Mod, Afetado) :-
    depende(Afetado, Mod).

afetados_por_remocao(Mod, Lista) :-
    mod(Mod, _, _, _, _),
    findall(A, quebra_se_remover(Mod, A), As),
    sort(As, Lista).

% --------------------------------------------------------------------------
% REGRA 10 - num_dependentes(Mod, N) e biblioteca_mais_usada(Mod, N)
% Conta quantos mods dependem (direta ou indiretamente) de Mod e descobre
% qual biblioteca é a mais "crítica" do pack.
% --------------------------------------------------------------------------
num_dependentes(Mod, N) :-
    afetados_por_remocao(Mod, Lista),
    length(Lista, N).

biblioteca(Mod) :- mod(Mod, _, _, _, biblioteca).

biblioteca_mais_usada(Mod, N) :-
    aggregate_all(max(N1, M1),
                  (biblioteca(M1), num_dependentes(M1, N1)),
                  max(N, Mod)).

% --------------------------------------------------------------------------
% REGRA 11 - sugerir(Categoria, Mod)
% Recomenda mods de uma categoria que funcionam no pack (biblioteca não
% é sugerida, porque sozinha não adiciona nada ao jogo).
% --------------------------------------------------------------------------
sugerir(Categoria, Mod) :-
    mod(Mod, _, _, _, Categoria),
    Categoria \= biblioteca,
    compativel(Mod).

% --------------------------------------------------------------------------
% REGRA 12 - validação de um pack (lista de mods)
% faltando/2         : dependência exigida que não está na lista
% conflito_no_pack/3 : par de mods da lista que gera conflito
% incompativel_no_pack/2 : mod da lista com loader/versão errados
% pack_valido/1      : nenhum dos três problemas acontece
% --------------------------------------------------------------------------
faltando(Pack, Dep) :-
    member(Mod, Pack),
    depende(Mod, Dep),
    \+ member(Dep, Pack).

conflito_no_pack(Pack, A, B) :-
    member(A, Pack),
    member(B, Pack),
    A @< B,                          % evita repetir o par (A,B) e (B,A)
    geram_conflito(A, B).

incompativel_no_pack(Pack, Mod) :-
    member(Mod, Pack),
    \+ compativel_direto(Mod).

pack_valido(Pack) :-
    \+ faltando(Pack, _),
    \+ conflito_no_pack(Pack, _, _),
    \+ incompativel_no_pack(Pack, _).


/* ==========================================================================
   6. PREDICADOS DE CONSULTA "AMIGÁVEIS" (saída formatada para a demo)
   ========================================================================== */

% instalar(Mod): mostra tudo que precisa baixar e se o mod serve no pack.
instalar(Mod) :-
    mod(Mod, Nome, _, _, _), !,
    lista_instalacao(Mod, Lista),
    length(Lista, N),
    format("Para instalar ~w você precisa de ~d arquivo(s):~n", [Nome, N]),
    forall(member(X, Lista), mostrar_mod(X)),
    (   compativel(Mod)
    ->  format("Status: compatível com o pack.~n")
    ;   format("Status: INCOMPATÍVEL com o pack. Motivos:~n"),
        forall(motivo_incompatibilidade(Mod, M), format("  * ~w~n", [M]))
    ).
instalar(Mod) :-
    format("O mod ~w não está na base de conhecimento.~n", [Mod]).

mostrar_mod(X) :-
    (   mod(X, Nome, Loader, Versao, _)
    ->  format("  - ~w (~w ~w)~n", [Nome, Loader, Versao])
    ;   format("  - ~w (fora da base)~n", [X])
    ).

% verificar_pack(Lista): relatório completo de um pack.
verificar_pack(Pack) :-
    length(Pack, N),
    format("Verificando pack com ~d mod(s)...~n", [N]),
    (   setof(D, faltando(Pack, D), Fs)
    ->  format("  Dependências faltando: ~w~n", [Fs])
    ;   true ),
    (   setof(A-B, conflito_no_pack(Pack, A, B), Cs)
    ->  forall(member(A1-B1, Cs), format("  Conflito: ~w x ~w~n", [A1, B1]))
    ;   true ),
    (   setof(M, incompativel_no_pack(Pack, M), Is)
    ->  format("  Loader/versão errados: ~w~n", [Is])
    ;   true ),
    (   pack_valido(Pack)
    ->  format("Resultado: pack VÁLIDO.~n")
    ;   format("Resultado: pack INVÁLIDO.~n")
    ).

% ajuda: lista as principais consultas.
ajuda :-
    format("~n=== Gerenciador de Mods (Minecraft 1.21.1 / NeoForge) ===~n"),
    format("depende(Mod, Dep).              dependências diretas e indiretas~n"),
    format("lista_instalacao(Mod, Lista).   tudo que precisa baixar~n"),
    format("instalar(Mod).                  relatório de instalação~n"),
    format("compativel(Mod).                serve no pack?~n"),
    format("motivo_incompatibilidade(M, X). por que não serve~n"),
    format("geram_conflito(A, B).           conflito direto ou indireto~n"),
    format("afetados_por_remocao(Mod, L).   o que quebra se remover~n"),
    format("biblioteca_mais_usada(M, N).    biblioteca mais crítica~n"),
    format("sugerir(Categoria, Mod).        recomendações por categoria~n"),
    format("verificar_pack([m1, m2, ...]).  valida um pack inteiro~n~n").

:- initialization(format("Gerenciador de mods carregado. Digite ajuda. para ver as consultas.~n")).
