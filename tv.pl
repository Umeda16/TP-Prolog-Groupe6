% Exercice 2 - Prolog - Boubetra Nihad - Groupe 6 - Groupe TP2

% ---------- Utilitaires ----------
all_different([]).
all_different([H|T]) :- maplist(dif(H), T), all_different(T).

% Compter le nombre d'égalités vraies dans une liste de tests
% ex: count_matches([J==jeudi, H==h19, C==france4], N).
count_matches([], 0).
count_matches([Cond|T], N) :-
    (   Cond -> B = 1 ; B = 0 ),
    count_matches(T, N0),
    N is B + N0.

% ---------- Modèle ----------
solve(S) :-
    Jours     = [lundi, mardi, mercredi, jeudi],
    Heures    = [h19, h20, h21, h22],
    Chaines   = [madagascar4, senegal6, quebec3, france4],

    % Une ligne par émission : p(Em, Jour, Heure, Chaine)
    S = [ p(soireefoot, JSF, HSF, CSF),
          p(gmymac,     JGM, HGM, CGM),
          p(vmv,        JVM, HVM, CVM),
          p(bobobo,     JBO, HBO, CBO)
        ],

    % Domaines
    member(JSF, Jours), member(JGM, Jours), member(JVM, Jours), member(JBO, Jours),
    member(HSF, Heures), member(HGM, Heures), member(HVM, Heures), member(HBO, Heures),
    member(CSF, Chaines), member(CGM, Chaines), member(CVM, Chaines), member(CBO, Chaines),

    % Colonnes toutes distinctes
    all_different([JSF,JGM,JVM,JBO]),
    all_different([HSF,HGM,HVM,HBO]),
    all_different([CSF,CGM,CVM,CBO]),

    % ---------- Contraintes du sujet ----------
    % (1) Alizée dit : SoiréeFoot est le jeudi à 19h sur France4.
    % On sait que dans les 4 premières propositions, AU MOINS 1 info est fausse
    %  => "pas 3 sur 3 correctes"
    count_matches([JSF==jeudi, HSF==h19, CSF==france4], N1),
    N1 =\= 3,

    % (2) Xorg dit : GMYM'Ac est le mardi à 19h sur Madagascar4. (au moins 1 faux)
    count_matches([JGM==mardi, HGM==h19, CGM==madagascar4], N2),
    N2 =\= 3,

    % (3) Pamela dit : VMV est le lundi à 20h sur France4. (au moins 1 faux)
    count_matches([JVM==lundi, HVM==h20, CVM==france4], N3),
    N3 =\= 3,

    % (4) Wolverine dit : BOBOBO est le mardi à 22h sur Senegal6. (au moins 1 faux)
    count_matches([JBO==mardi, HBO==h22, CBO==senegal6], N4),
    N4 =\= 3,

    % (5) Mystique se trompe de jour, d'heure et de chaîne pour SoiréeFoot :
    %      elle dit "jeudi, 21h, Madagascar4" => 0 correct
    count_matches([JSF==jeudi, HSF==h21, CSF==madagascar4], 0),

    % (6) LilleKim se trompe de jour, d'heure et de chaîne pour GMYM'Ac :
    %      elle dit "mercredi, 19h, France4" => 0 correct
    count_matches([JGM==mercredi, HGM==h19, CGM==france4], 0).

% ---------- Affichage ----------
% ----- Mise en forme -----

% Libellés d'heures
hour_label(h19, "19 h").
hour_label(h20, "20 h").
hour_label(h21, "21 h").
hour_label(h22, "22 h").

print_header :-
    format("~`=t~60|~n", []),
    format("~w~t~16|~w~t~28|~w~t~38|~w~t~0|~n",
           ["Titre","Jour","Heure","Chaine"]),
    format("~`=t~60|~n", []).

print_row(p(E,J,H,C)) :-
    hour_label(H, HL),
    format("~w~t~16|~w~t~28|~w~t~38|~w~t~0|~n", [E,J,HL,C]).

afficher(S) :-
    print_header,
    maplist(print_row, S),
    format("~`=t~60|~n", []).

go :- solve(S), nl, afficher(S), nl.
