% Exercice 4 - Prolog - Boubetra Nihad - Groupe 6 - Groupe TP2
% diabolique.pl — Carrés "diaboliques" (pandiagonaux) avec CLP(FD)
:- use_module(library(clpfd)).

% ---------- Helpers matrice ----------
matrix_vars(N, M) :-
    length(M, N),
    maplist(same_length_(N), M).
same_length_(N, L) :- length(L, N).
flatten_matrix(M, Vars) :- append(M, Vars).

% Accès 0-based
nth00(Matrix, I, J, X) :- nth0(I, Matrix, Row), nth0(J, Row, X).

% Enroulement toroïdal (arithmétique évaluée)
wrap(I, N, W) :- W is ((I mod N) + N) mod N.

% between 0..N-1 (borne évaluée)
upto0(N, I) :- N1 is N - 1, between(0, N1, I).

% Diagonale "toroïdale" décalée k : Dk = [M[i,(i+k) mod N]]
diag_wrap(M, N, K, L) :-
    findall(X,
      (upto0(N, I), J0 is I+K, wrap(J0, N, J), nth00(M, I, J, X)),
      L).

% Co-diagonale "toroïdale" décalée k : Ak = [M[i,(k-i) mod N]]
codiag_wrap(M, N, K, L) :-
    findall(X,
      (upto0(N, I), J0 is K-I, wrap(J0, N, J), nth00(M, I, J, X)),
      L).

row(M, I, R) :- nth0(I, M, R).
col(M, N, J, C) :- findall(X,(upto0(N, I), nth00(M, I, J, X)), C).

sum_list_eq(S, L) :- sum(L, #=, S).

% ---------- Contraintes "diaboliques" ----------
constrain_pandiagonal(N, S, M) :-
    % Lignes / colonnes
    findall(R, (upto0(N, I), row(M, I, R)), Rows),
    findall(C, (upto0(N, J), col(M, N, J, C)), Cols),
    maplist(sum_list_eq(S), Rows),
    maplist(sum_list_eq(S), Cols),
    % Diagonales classiques
    diag_wrap(M, N, 0, D0),   sum(D0, #=, S),
    codiag_wrap(M, N, 0, A0), sum(A0, #=, S),
    % Toutes les diagonales toriques décalées
    forall(upto0(N, K),
      ( diag_wrap(M, N, K, Dk),   sum(Dk, #=, S),
        codiag_wrap(M, N, K, Ak), sum(Ak, #=, S) )).

% Petite casse de symétrie (accélère un peu)
break_symmetry(M) :-
    nth00(M, 0, 0, T00),
    nth00(M, 0, 1, T01),
    T00 #< T01.

% ---------- Modèles ----------
% 1) Valeurs 1..N^2, S par défaut
diabolique(N, S, M) :-
    matrix_vars(N, M),
    flatten_matrix(M, Vars),
    Max is N*N,
    Vars ins 1..Max,
    all_different(Vars),
    S #= N*((N*N)+1)//2,
    constrain_pandiagonal(N, S, M),
    break_symmetry(M),
    labeling([ffc, bisect], Vars).

% 2) Somme imposée
diabolique_somme(N, S, M) :-
    matrix_vars(N, M),
    flatten_matrix(M, Vars),
    Max is N*N, Vars ins 1..Max, all_different(Vars),
    constrain_pandiagonal(N, S, M),
    break_symmetry(M),
    labeling([ffc, bisect], Vars).

% 3) Valeurs fournies (toutes différentes)
vars_in_values(Vars, Values) :-
    list_to_fdset(Values, Set),
    maplist({Set}/[X]>>(X in_set Set), Vars).

diabolique_valeurs(N, S, Values, M) :-
    matrix_vars(N, M),
    flatten_matrix(M, Vars),
    vars_in_values(Vars, Values),
    all_different(Vars),
    S #= N*((N*N)+1)//2,
    constrain_pandiagonal(N, S, M),
    break_symmetry(M),
    labeling([ffc, bisect], Vars).

% ---------- Impression ----------
print_square(M) :- maplist(print_row, M), nl.
print_row(Row)  :- maplist(pad3, Row), nl.
pad3(X) :- format("~` t~d~3+ ", [X]).

% ---------- Raccourcis ----------
go      :- goN(4).
goN(N)  :- diabolique(N, S, M), format("S=~d~n", [S]), print_square(M).
goNS(N,S) :- diabolique_somme(N, S, M), print_square(M).
goVals(N, Values) :- diabolique_valeurs(N, S, Values, M),
                     format("S=~d~n", [S]), print_square(M).

