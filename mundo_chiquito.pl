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

errores_mazo(Es) :-
    findall(E, error_mazo(E), Es0),
    sort(Es0, Es).

mazo_valido :- errores_mazo([]).

error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    (K < 1 ; K > 3).

error_mazo(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    findall(K, en_mazo(N, K), Ks),
    length(Ks, L),
    L >= 2.

error_mazo(desconocida(N)) :-
    en_mazo(N, _),
    \+ carta_del_catalogo(N).

error_mazo(desconocida(N)) :-
    en_mano(N),
    \+ carta_del_catalogo(N).

error_mazo(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

error_mazo(duplicada(N)) :-
    mostro(N, _, _, _),
    findall(_, mostro(N, _, _, _), Ms),
    length(Ms, L),
    L >= 2.

error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    (V < 1 ; V > 12).

error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    (V < 0 ; V mod 50 =\= 0).

error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ member(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

carta_del_catalogo(N) :- mostro(N, _, _, _).
carta_del_catalogo(N) :- conjuro(N).

cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    open(Archivo, read, Stream),
    leer_hechos(Stream),
    close(Stream).

leer_hechos(Stream) :-
    read(Stream, Term),
    ( Term == end_of_file
    ; assertz(Term),
      leer_hechos(Stream)
    ).

guardar_mazo(Archivo) :-
    open(Archivo, write, Stream),
    forall(mostro(N, V, A, P), format(Stream, "mostro(~w, ~w, ~w, ~w).~n", [N, V, A, P])),
    forall(conjuro(N), format(Stream, "conjuro(~w).~n", [N])),
    forall(en_mazo(N, K), format(Stream, "en_mazo(~w, ~w).~n", [N, K])),
    forall(en_mano(N), format(Stream, "en_mano(~w).~n", [N])),
    close(Stream).
