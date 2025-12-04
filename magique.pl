% Exercice 3 - Prolog - Boubetra Nihad - Groupe 6 - Groupe TP2

%===================== 1) creer_magique(N, L) =====================
% creer_magique(+N, -L)
% L est une matrice N×N initialisée à 0.
creer_magique(N, L) :-
    length(Row, N), maplist(=(0), Row),
    length(L, N),  maplist(=(Row), L).

%===================== 2) ecrire(L) ===============================
% ecrire(+L) : affiche L sous forme matricielle (du haut vers le bas)
ecrire(L) :-
    reverse(L, TopDown), % car (1,1) est en bas-gauche
    forall(member(Row, TopDown), (
        print_row(Row), nl
    )).

print_row([]).
print_row([X|Xs]) :- write(X), (Xs==[] -> true ; write(' ')), print_row(Xs).

%===================== 3) placer(X, R, L, LR) =====================
% placer(+X, +R, +L, -LR) : remplace l’élément au rang R (1..|L|)
% dans la liste L par X -> renvoie LR.
placer(_, _, [], _) :- fail.
placer(X, 1, [_|T], [X|T]).
placer(X, R, [H|T], [H|T2]) :-
    R > 1, R1 is R-1,
    placer(X, R1, T, T2).

%===================== 4) substituer(PL, X, Y, L, LR) =============
% substituer(+PL, +X, +Y, +L, -LR) : met PL à la position (X,Y) dans L,
% avec (1,1) en bas-gauche.
substituer(PL, X, Y, L, LR) :-
    length(L, N),
    RowIndex is N - Y + 1, % rang dans la liste (haut->bas)
    nth1(RowIndex, L, Row),
    placer(PL, X, Row, Row2),
    placer(Row2, RowIndex, L, LR).

%===================== 5) rg(X, R, L) =============================
% rg(?X, ?R, +L) : X est l’élément au rang R de L.
rg(X, R, L) :-
    integer(R), R >= 1, length(L, Len), R =< Len,
    nth1(R, L, X).

%===================== 6) get_coord / get_element =================
% get_element(+L, ?E, +X, +Y) : E est l’élément à (X,Y).
get_element(L, E, X, Y) :-
    length(L, N),
    RowIndex is N - Y + 1,
    nth1(RowIndex, L, Row),
    nth1(X, Row, E).

% get_coord(+L, +E, -X, -Y) : (X,Y) est la position de E.
get_coord(L, E, X, Y) :-
    length(L, N),
    nth1(RowIndex, L, Row),
    nth1(X, Row, E),
    Y is N - RowIndex + 1.

%===================== 7) succ / position =========================
% Méthode “Siamese” (équivalente à la description). On place 1 au
% milieu de la première ligne (du haut), c-à-d aux coordonnées (Ce, N).
% Mouvement normal : “haut-droite” (x+1, y+1). Toroïdal.
% Si la case cible est occupée (>0), on descend d’UNE ligne
% (x inchangé, y-1) à partir de la position courante.

% torus(+N, +X0, +Y0, -X, -Y) : applique l’enroulement toroïdal
torus(N, X0, Y0, X, Y) :-
    X is ((X0 - 1) mod N) + 1,
    Y is ((Y0 - 1) mod N) + 1.

% succ(+N, +X, +Y, +L, -XN, -YN) :
% depuis (X,Y), calcule la position suivante selon la règle ci-dessus.
succ(N, X, Y, L, XN, YN) :-
    X1 is X + 1,  Y1 is Y + 1,
    torus(N, X1, Y1, XT, YT),
    (   get_element(L, E, XT, YT), E =:= 0
    ->  XN = XT, YN = YT % case libre -> diagonale
    ;   % occupée -> descendre d'une ligne à partir de (X,Y)
        Y2 is Y - 1, torus(N, X, Y2, XN, YN)
    ).

% position(+K, +N, +L, +X, +Y, -L2) :
% place K à (X,Y) dans L -> renvoie L2.
position(K, _N, L, X, Y, L2) :-
    substituer(K, X, Y, L, L2).

%===================== 8) magik(P) ================================
% magik(+P) : construit et affiche le carré magique d’ordre N=2P+1.
magik(P) :-
    N is 2*P + 1,
    creer_magique(N, L0),
    Ce is (N+1)//2, % colonne du centre
    X0 = Ce, Y0 = N, % 1 au milieu de la première ligne (haut)
    fill(1, N, L0, X0, Y0, L),
    ecrire(L).

% fill(+K, +N, +L, +X, +Y, -LR) : place K..N^2.
fill(K, N, L, X, Y, LR) :-
    M is N*N,
    (   K > M ->
        LR = L
    ;   position(K, N, L, X, Y, L1),
        succ(N, X, Y, L1, XN, YN),
        K1 is K + 1,
        fill(K1, N, L1, XN, YN, LR)
    ).

%===================== 9) Mesure & helpers ========================
% magik_time(+P) : exécute magik(P) avec mesure CPU/inférences
magik_time(P) :- time(magik(P)).
sum_list(L, S) :- foldl(plus, L, 0, S).
plus(X, A, S)  :- S is A + X.

