% =====================================================================
%  CI-3661 — Proyecto 2 — Septiembre–Diciembre 2026
%  Nombre: Mauricio Teixeira
%  Carnet: 2010072
% =====================================================================
:- encoding(utf8).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

compatibles(A, B) :-
    mostro(A, N1, At1, P1),
    mostro(B, N2, At2, P2),
    A \== B,
    ( (N1 =:= N2, At1 \== At2, P1 =\= P2)
    ; (N1 =\= N2, At1 == At2, P1 =\= P2)
    ; (N1 =\= N2, At1 \== At2, P1 =:= P2)
    ).

terna(M, P, B) :-
    en_mano(M),
    mostro(M, _, _, _),
    en_mazo(P, _),
    mostro(P, _, _, _),
    compatibles(M, P),
    en_mazo(B, _),
    mostro(B, _, _, _),
    compatibles(P, B).

mundo_chiquito :-
    findall(M-P-B, terna(M, P, B), Ternas),
    sort(Ternas, TernasOrd),
    forall(member(M-P-B, TernasOrd),
           format("~w ~w ~w~n", [M, P, B])).

puentes(M, B, Ps) :-
    findall(P, terna(M, P, B), Ps0),
    sort(Ps0, Ps).

cadena_minima(X, X, [X]) :- !.
cadena_minima(X, Y, Cadena) :-
    bfs_cadena([[X]], Y, CadenaInv),
    reverse(CadenaInv, Cadena).

bfs_cadena([[Y | Resto] | _], Y, [Y | Resto]) :- !.
bfs_cadena([[Actual | Resto] | Cola], Y, Cadena) :-
    findall([Sig, Actual | Resto],
            (compatibles(Actual, Sig), \+ member(Sig, [Actual | Resto])),
            Nuevos),
    append(Cola, Nuevos, Cola2),
    bfs_cadena(Cola2, Y, Cadena).
