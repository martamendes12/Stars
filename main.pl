:- use_module(library(clpfd)). % para poder usar transpose/2
:- set_prolog_flag(answer_write_options,[max_depth(0)]). % ver listas completas
:- [puzzles]. % Ficheiro dado. A avaliação terá mais puzzles.
:- [codigoAuxiliar]. % Ficheiro dado. Não alterar.
% Atenção: nao deves copiar nunca os puzzles para o teu ficheiro de código
% Nao remover nem modificar as linhas anteriores. Obrigado.
% Segue-se o código
%%%%%%%%%%%%

/*
recebe uma lista e escreve por linha cada elemento desta lista.
*/
visualiza([]) :- !. % caso base
visualiza([H|T]) :-
    writeln(H), % escreve o primeiro elemento
    visualiza(T). %chamada recursiva

/*
recebe uma lista e escreve, por linha, cada elemento da lista, aparecendo 
antes o número da linha em causa, um “:” e um espaço.
*/
visualizaLinha(Lista) :-
    visualizaLinha(Lista, 1). % definir o primeiro numero
visualizaLinha([], _) :- !. % caso base
visualizaLinha([H|T], N) :- 
    write(N), write(': '), writeln(H), % escrita
    N1 is N + 1, % incremento
    visualizaLinha(T, N1). % chamada recursiva

%Inserir objetos
/*
recebe um tabuleiro que após a aplicação deste predicado passa a ter o objecto Obj nas 
coordenadas (L,C), caso nestas se encontre uma variável. Não faz nada se as coordenadas não 
fizerem parte do tabuleiro ou se já existir um objecto, ponto(p) ou estrela(e), nessas coordenadas.
*/
insereObjecto((L, C), Tab, Obj) :-
    (   L > 0, C > 0, %validar
        length(Tab, Lent),
        L =< Lent,
        nth1(L, Tab, Linha), % obter linha
        length(Linha, Lenl),
        C =< Lenl
    ->  nth1(C, Linha, Elem), % obter elemento
        (   var(Elem) % ver se o elemento e variavel
        ->  Elem = Obj %inserir Obj no elemento se for variavel
        ;   true
        )
    ;   true %se não forem válidos tab fica igual
    ).

/*
Tab um tabuleiro que passa a ter nas coordenadas de ListaCoords os objectos de ListaObjs. 
Estas duas listas têm o mesmo tamanho e são percorridas ao mesmo tempo.
Avança para a proxima coordenada se alguma coordenada não fizer parte da matriz
ou se já existir um objecto nessa coordenada.
Falha se as listas ListaCoords e ListaObjs tiverem dimensões diferentes.
*/
insereVariosObjectos([], _, []) :- !.%caso base
insereVariosObjectos([(L, C)|Coords], Tab, [Obj|Objs]) :-
    insereObjecto((L, C), Tab, Obj), % inserir o primeiro objeto na primeira coordenada
    insereVariosObjectos(Coords, Tab, Objs). %recursão para o resto

/*
Tab é um tabuleiro que passa a ter pontos (p) à volta das coordenadas (L, C) (cima, baixo,
esquerda, direita e diagonais).
*/
inserePontosVolta(Tabuleiro, (L, C)) :-
    findall((X, Y), %encontrar todas as coordenadas
        (   between(-1, 1, DX),
            between(-1, 1, DY),
            X is L + DX, Y is C + DY, %para todos os lados
            \+ (DX == 0 , DY == 0) %excepto o proprio elemento (L,C)
        ),Pontos),
    inserePontos(Tabuleiro, Pontos). %inserir cada individualmente

/*
insere pontos p, nas coordenadas dadas numa lista, se lá estiver uma variavel.
*/
inserePontos(_, []) :- !.%caso base
inserePontos(Tabuleiro, [(L, C)|Resto]) :-
    insereObjecto((L, C), Tabuleiro, p), %inserir o primeiro p na primeira coordenada
    inserePontos(Tabuleiro, Resto).%recursão para o resto da lista


% Consultas ao tabuleiro
/*
Devolve uma lista de objectos (pontos, estrelas ou variáveis) de um tabuleiro numa lista de 
coordenadas, apresentados na mesma ordem das coordenadas.
*/
objectosEmCoordenadas([], _, []) :- !. % caso base
objectosEmCoordenadas([(L, C)|Coords], Tabuleiro, [Obj|Objs]) :-
    length(Tabuleiro, NumLinhas), % validar
    L > 0, L =< NumLinhas,
    nth1(L, Tabuleiro, Linha), % obter linha
    length(Linha, NumColunas),
    C > 0, C =< NumColunas,
    nth1(C, Linha, Obj), % obter elemento
    objectosEmCoordenadas(Coords, Tabuleiro, Objs). % chamada recursiva

%funcao auxiliar para ver se a coordenada é igual ao Obj
coordcomObjecto(Obj, Tab , (L,C)):-
    nth1(L,Tab,Linha),
    nth1(C,Linha,Ele),
    (Ele==Obj;(var(Ele),var(Obj))),!. % ver tambem para o caso que sao os dois variaveis

/* 
ListaCoordObjs é a sublista de ListaCoord que contém as coordenadas dos objectos do tipo
Obj. Num é o número de objectos Objecto encontrados.
*/
coordObjectos(_, _, [], [], 0):- !. % caso base
coordObjectos(Obj, Tab, ListaCoord, ListaCoordObjs, Num) :-
    include(coordcomObjecto(Obj,Tab),ListaCoord, ListaCoordObjs), % ter da lista todos os que são iguais
    sort(ListaCoordObjs,ListaCoordObjs), % ordenar
    length(ListaCoordObjs,Num),!. % obter o comprimento da lista para saber quantos elementos são

/*
devolve uma lista ordenada com as coordenadas onde estao variaveis no tabuleiro Tab.
*/
coordenadasVars(Tab, ListaVars) :-
    findall((L,C),
        varNoTabuleiro(Tab,(L,C)),ListaVars), % criar uma lista com todos os que são variaveis
    sort(ListaVars,ListaVars). % ordenar a lista
coordenadasVars([],[]):-!. % caso base

% Estratégias
%função auxiliar para ver se uma coordenada é variavel
varNoTabuleiro(Tabuleiro, (L, C)) :-
    nth1(L, Tabuleiro, Linha),
    nth1(C, Linha, Elem),
    var(Elem). % obtem o elemento e ve se é variavel

/*
As coordenadas de ListaCoord do Tabuleiro ficam estrelas e pontos, considerando tres hipóteses. 
*/
fechaListaCoordenadas(Tabuleiro, ListaCoord) :-
    %encontrar quantas estrelas ha
    coordObjectos(e, Tabuleiro, ListaCoord, _  , NumEstrelas),
    %encontrar quantas variaveis ha
    findall(Pos, (member(Pos, ListaCoord), varNoTabuleiro(Tabuleiro, Pos)), Vars),
    length(Vars, NumVars),
    (   
        % Hipótese h1: 2 estrelas. Preencher o resto com pontos
        NumEstrelas == 2 ->
        inserePontos(Tabuleiro, Vars) % inserir pontos em todos
        
        % Hipótese h2: 1 estrela e 1 posição livre
    ;   NumEstrelas == 1, NumVars == 1 ->
        Vars = [Pos], % definir a posição livre
        insereObjecto(Pos, Tabuleiro, e), % inserir estrela na posição livre
        inserePontosVolta(Tabuleiro, Pos) % inserir pontos em toda a volta da estrela
        
        % Hipótese h3: 0 estrelas e 2 posições livres
    ;   NumEstrelas == 0, NumVars == 2 ->
        Vars = [Pos1, Pos2], % definir as duas posições livres
        insereObjecto(Pos1, Tabuleiro, e), % inserir uma estrela numa posição
        inserePontosVolta(Tabuleiro, Pos1), % inserir os pontos a sua volta
        insereObjecto(Pos2, Tabuleiro, e), % fazer igual para a outra estrela
        inserePontosVolta(Tabuleiro, Pos2)
    ;   
        % nenhum dos casos se aplica
        true
    ).

/*
Tabuleiro é resultado de aplicar o predicado anterior a varias lista de coordenadas.
*/
fecha(_, []) :- !. % caso base
fecha(Tab, [ListaCoord|Resto]) :-
    fechaListaCoordenadas(Tab, ListaCoord), % Fecha cada lista de coordenadas.
    fecha(Tab, Resto). % chamada recursiva

%função auxiliar para encontrar as variaveis numa lista
encontraVariaveis(_,[]):-!. % caso base
encontraVariaveis(Tab,[(L,C)|T]):-
    varNoTabuleiro(Tab,(L,C)),!, % ver se cada coordenada é uma variavel
    encontraVariaveis(Tab,T). % chamada recursiva

%função auxiliar para encontrar pontos numa lista
encontraPontos(_,[]):-!. % caso base
encontraPontos(Tab,[(L,C)|T]):-
    nth1(L,Tab,Linha),
    nth1(C,Linha,Ele),
    Ele == p, !, % ver se cada coordenada é um ponto sem choice points abertos
    encontraPontos(Tab,T). % chamada recursiva

/*
Seq, que é uma sublista, de tamanho N em Tab, de ListaCoords (com as coordenadas na mesma ordem) 
que são variaveis e seguidas (numa linha, coluna ou região)
• Seq pode ser concatenada com duas listas, uma antes e uma depois, eventualmente
vazias ou com pontos nas coordenadas respectivas, permitindo obter ListaCoords.
*/

encontraSequencia(Tab, N, ListaCoord, Seq) :-
    length(Seq, N), % definir o comprimento da sequencia
    append(Eleantes, Resto, ListaCoord), % dividir a lista
    append(Seq, Eledepois, Resto), 
    encontraVariaveis(Tab, Seq), % verificar que a sequecia so tem variaveis
    encontraPontos(Tab, Eleantes), % ver se sao pontos na primeira parte da lista
    encontraPontos(Tab,Eledepois), % ver se sao pontos na segunda parte da lista
    !. % evitar deixar choice points abertos

/*
Tab é o resultado de colocar uma estrela (e) em (L1, C1) e (L3, C3) e os
obrigatórios pontos (p) à volta de cada estrela.
*/
aplicaPadraoI(Tabuleiro, [(L1, C1), _ , (L3, C3)]) :-
    varNoTabuleiro(Tabuleiro, (L1, C1)), % ver se sao os dois variaveis
    varNoTabuleiro(Tabuleiro, (L3, C3)),
    insereObjecto((L1, C1), Tabuleiro, e), % inserir as estrelas
    insereObjecto((L3, C3), Tabuleiro, e),
    inserePontosVolta(Tabuleiro, (L1, C1)), % inserir pontos a volta das estrelas
    inserePontosVolta(Tabuleiro, (L3, C3)).

/*
Aplica padrões no Tabuleiro com base nas listas de coordenadas fornecidas.
Usa as funcoes de aplicar padrao.
*/
aplicaPadroes(_, []) :- !. % Caso base: nenhuma lista para processar
aplicaPadroes(Tabuleiro, [ListaCoord|Resto]) :-
    % Procura e aplica o padrão I
    (   encontraSequencia(Tabuleiro, 3, ListaCoord, SeqI),
        aplicaPadraoI(Tabuleiro, SeqI)
    ->  true
    ;   true % Caso contrário, prossegue
    ),
    % Procura e aplica o padrão T
    (   encontraSequencia(Tabuleiro, 4, ListaCoord, SeqT),
        aplicaPadraoT(Tabuleiro, SeqT)
    ->  true
    ;   true % Caso contrário, prossegue
    ),
    % Processa o restante das listas
    aplicaPadroes(Tabuleiro, Resto).


/*  
aplica os predicados aplicaPadroes/2 e fecha/2 até já não
haver mais alterações nas variáveis do tabuleiro.
*/
resolve(Estruturas, Tabuleiro) :-
coordTodas(Estruturas, ListaListasCoord), % Obtém todas as listas de coordenadas (linhas, colunas, regiões)
fecha(Tabuleiro, ListaListasCoord),
resolveIterativo(Tabuleiro, ListaListasCoord).

%funcao auxiliar que resolve ate ja nao haver mais alteracoes possiveis 
resolveIterativo(Tabuleiro, ListaListasCoord) :-
    aplica_e_fecha( Tabuleiro, ListaListasCoord),
    coordenadasVars(Tabuleiro, Vars),
    (   Vars == [] % Verifica se não há mais variáveis no tabuleiro
    ->  true % Tabuleiro resolvido
    ;   copiaTabuleiro(Tabuleiro, Copia), % Fazer uma copia do tabuleiro atual
        aplica_e_fecha(Tabuleiro,ListaListasCoord),
        (   tabuleiroIgual(Tabuleiro, Copia) % Verifica se o tabuleiro mudou
        ->  true % Não houve alterações, parar para evitar loop infinito
        ;   resolveIterativo(Tabuleiro, ListaListasCoord) % Continua se houver alterações
        )
    ).

%aplica e fecha
aplica_e_fecha(Tabuleiro,[]):-!. % caso base
aplica_e_fecha(Tabuleiro, [Lista|Resto]):-
    aplicaPadroes(Tabuleiro, [Lista]), % Aplica padrões
    fecha(Tabuleiro, Resto), % Fecha coordenadas
    aplica_e_fecha(Tabuleiro,Resto). 

% Função auxiliar para fazer uma cópia do tabuleiro
copiaTabuleiro(Tabuleiro, Snapshot) :-
    maplist(copy_term, Tabuleiro, Snapshot).

% Função auxiliar para verificar se o tabuleiro está igual, sem considerar variáveis não instanciadas
tabuleiroIgual(Tab1, Tab2) :-
    maplist(igual_semvars, Tab1, Tab2).

% Verifica se dois elementos são iguais, mas ignora variáveis não instanciadas
igual_semvars(Elem1, Elem2) :-
    (   var(Elem1) -> Elem1 = Elem2 ; Elem1 = Elem2 ).
