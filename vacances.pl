% Exercice 1 - Prolog - Boubetra Nihad - Groupe 6 - Groupe TP2

% --- UTF-8 pour l'I/O (évite les caractères bizarres) --- 
:- encoding(utf8).
setup_utf8 :-
    set_prolog_flag(encoding, utf8),
    catch(set_stream(user_output, encoding(utf8)), _, true),
    catch(set_stream(user_error,  encoding(utf8)), _, true).


% --- Utilitaires ---
all_different([]).
all_different([H|T]) :- maplist(dif(H), T), all_different(T).

% --- Modèle ---
% Solution = [c(Couple, Destination, Duree, Budget)]
solve(Solution) :-
    Destinations = [espagne, australie, bali, autre_dest],
    Durees       = [deux_semaines, un_mois, deux_mois, autre_duree],
    Budgets      = [petit, confortable, large, moyen],

    Solution = [
      c(actifs,    DestA, DureeA, BudgetA),
      c(lyceens,   DestL, DureeL, BudgetL),
      c(retraites, DestR, DureeR, BudgetR),
      c(etudiants, DestE, DureeE, BudgetE)
    ],

    % domaines
    member(DestA, Destinations), member(DestL, Destinations),
    member(DestR, Destinations), member(DestE, Destinations),

    member(DureeA, Durees), member(DureeL, Durees),
    member(DureeR, Durees), member(DureeE, Durees),

    member(BudgetA, Budgets), member(BudgetL, Budgets),
    member(BudgetR, Budgets), member(BudgetE, Budgets),

    % tous différents par colonne
    all_different([DestA, DestL, DestR, DestE]),
    all_different([DureeA, DureeL, DureeR, DureeE]),
    all_different([BudgetA, BudgetL, BudgetR, BudgetE]),

    % Contraintes de l’énoncé
    DestL  = espagne,  DureeL = deux_semaines, BudgetL = petit,
    DureeE = un_mois,  BudgetE \= large, BudgetE \= confortable,
    DestR  = australie, DureeR = deux_mois,
    DestA  = bali,      BudgetA = confortable.

% --- Libellés pour un bel affichage ---
label_couple(actifs,    "Actifs").
label_couple(lyceens,   "Lycéens").
label_couple(retraites, "Retraités").
label_couple(etudiants, "Étudiants").

label_dest(espagne,     "Espagne").
label_dest(australie,   "Australie").
label_dest(bali,        "Bali").
label_dest(autre_dest,  "Autre destination").

label_duree(deux_semaines, "2 semaines").
label_duree(un_mois,       "1 mois").
label_duree(deux_mois,     "2 mois").
label_duree(autre_duree,   "Autre durée").

label_budget(petit,       "Petit").
label_budget(confortable, "Confortable").
label_budget(large,       "Large").
label_budget(moyen,       "Moyen").

% --- Affichage aligné en tableau ---
print_header :-
    format("~`=t~64|~n", []),
    format("~w~t~18|~w~t~40|~w~t~56|~w~t~0|~n",
           ["Couples","Destinations","Durées","Budgets"]),
    format("~`=t~64|~n", []).

print_row(c(Cpl,Dest,Dur,Bud)) :-
    label_couple(Cpl, C),
    label_dest(Dest, Dst),
    label_duree(Dur, Dr),
    label_budget(Bud, B),
    format("~w~t~18|~w~t~40|~w~t~56|~w~t~0|~n", [C, Dst, Dr, B]).

afficher_table(S) :-
    print_header,
    maplist(print_row, S),
    format("~`=t~64|~n", []).

% Raccourci
go :-
    setup_utf8,
    solve(S),
    nl, afficher_table(S), nl.