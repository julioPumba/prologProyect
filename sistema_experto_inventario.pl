% ============================================================
%  SISTEMA EXPERTO - CONTROL DE INVENTARIO QA
%  Crack Restaurant | Programacion Logica en Prolog
%  Integrantes: _______________, _______________, _______________
%
%  IDEA DEL SISTEMA:
%  Imaginense que tienen una caja registradora inteligente.
%  Antes de aceptar cualquier compra, esa caja le pregunta
%  a un "experto" si la compra es valida o no.
%  Ese experto somos nosotros — programado en Prolog.
%  El experto conoce tres cosas de cada plato:
%    1. Cuantas unidades hay en cocina (UnidadesDisp)
%    2. Cuanto puede pedir maximo un solo cliente (MaxPorUsuario)
%    3. El precio de cada articulo
%  Con eso, toma decisiones logicas sin que nadie le diga como.
% ============================================================


% ------------------------------------------------------------
% SECCION 1 — BASE DE HECHOS
%
%  Formato: inventario(NombreArticulo, UnidadesDisp, MaxPorUsuario).
%  Esto es como una tabla pero declarada directamente en Prolog.
%  No hay ciclos, no hay if/else. Solo decimos: "esto es verdad".
% ------------------------------------------------------------

inventario(hamburguesa_clasica,  15, 5).
inventario(hamburguesa_doble,    10, 3).
inventario(hot_dog,              20, 6).
inventario(pizza_personal,       12, 4).
inventario(alitas_bbq,            8, 3).
inventario(papas_fritas,         25, 8).
inventario(nuggets_pollo,        18, 6).
inventario(refresco_grande,      30, 5).
inventario(malteada,             14, 4).
inventario(combo_familiar,        6, 2).


% ------------------------------------------------------------
% SECCION 2 — CATEGORIAS (modelo OAV: Objeto - Atributo - Valor)
%
%  "El OBJETO hamburguesa_clasica tiene el ATRIBUTO categoria
%   con VALOR comida_principal"
% ------------------------------------------------------------

categoria(hamburguesa_clasica, categoria, comida_principal).
categoria(hamburguesa_doble,   categoria, comida_principal).
categoria(hot_dog,             categoria, comida_principal).
categoria(pizza_personal,      categoria, comida_principal).
categoria(alitas_bbq,          categoria, comida_principal).
categoria(papas_fritas,        categoria, acompanamiento).
categoria(nuggets_pollo,       categoria, acompanamiento).
categoria(refresco_grande,     categoria, bebida).
categoria(malteada,            categoria, bebida).
categoria(combo_familiar,      categoria, combo).


% ------------------------------------------------------------
% SECCION 3 — PRECIOS (en dolares)
% ------------------------------------------------------------

precio(hamburguesa_clasica, 10).
precio(hamburguesa_doble,   20).
precio(hot_dog,             12).
precio(pizza_personal,      25).
precio(alitas_bbq,          15).
precio(papas_fritas,        13).
precio(nuggets_pollo,       16).
precio(refresco_grande,      8).
precio(malteada,            11).
precio(combo_familiar,      30).


% ------------------------------------------------------------
% SECCION 4 — REGLAS DE INFERENCIA
%
%  :- significa "ES VERDAD SI..."
%  La coma (,) entre condiciones significa AND.
%  Todas deben cumplirse para que la regla sea verdadera.
%
%  LECCION APRENDIDA durante el desarrollo:
%  Al principio usamos = para calcular sumas y fallaba.
%  La razon: = en Prolog solo unifica simbolos, no calcula.
%  Para aritmetica se usa "is".
%  MAL:  Total = CarritoActual + PedidoNuevo
%  BIEN: Total is CarritoActual + PedidoNuevo
% ------------------------------------------------------------


% REGLA 1 — El articulo existe en nuestra carta
articulo_en_carta(Articulo) :-
    inventario(Articulo, _, _).


% REGLA 2 — Quedan unidades disponibles en cocina
% UnidadesDisp > 0  usa el operador relacional "mayor que"
hay_unidades(Articulo) :-
    inventario(Articulo, UnidadesDisp, _),
    UnidadesDisp > 0.


% REGLA 3 — La cantidad pedida no supera el stock fisico
% Usamos > y =< (operadores relacionales)
cantidad_en_rango(Articulo, PedidoNuevo) :-
    inventario(Articulo, UnidadesDisp, _),
    PedidoNuevo > 0,
    PedidoNuevo =< UnidadesDisp.


% REGLA 4 — El pedido no supera el maximo permitido por cliente
respeta_limite_cliente(Articulo, PedidoNuevo) :-
    inventario(Articulo, _, MaxPorUsuario),
    PedidoNuevo =< MaxPorUsuario.


% REGLA 5 — Carrito actual + pedido nuevo no supera el maximo
% "is" evalua la suma, luego =< la compara contra el limite
no_supera_limite_carrito(Articulo, CarritoActual, PedidoNuevo) :-
    inventario(Articulo, _, MaxPorUsuario),
    TotalSiAgrega is CarritoActual + PedidoNuevo,
    TotalSiAgrega =< MaxPorUsuario.


% REGLA 6 — El total acumulado no supera el stock fisico
stock_alcanza(Articulo, CarritoActual, PedidoNuevo) :-
    inventario(Articulo, UnidadesDisp, _),
    TotalPedido is CarritoActual + PedidoNuevo,
    TotalPedido =< UnidadesDisp.


% ============================================================
% REGLA CENTRAL — validar_pedido/5
%
%  Argumentos:
%    Articulo      = que plato quiere pedir
%    CarritoActual = cuanto ya tiene en carrito
%    PedidoNuevo   = cuanto quiere agregar ahora
%    Resultado     = aprobado o rechazado (lo calcula Prolog)
%    Motivo        = la razon (lo calcula Prolog)
%
%  Prolog prueba primero el caso aprobado.
%  Si TODAS las condiciones con (,) se cumplen -> aprobado.
%  Si alguna falla, busca la siguiente regla que encaje.
% ============================================================

% APROBADO — todas las condiciones deben cumplirse (AND con ,)
validar_pedido(Articulo, CarritoActual, PedidoNuevo, aprobado, Motivo) :-
    articulo_en_carta(Articulo),
    hay_unidades(Articulo),
    cantidad_en_rango(Articulo, PedidoNuevo),
    no_supera_limite_carrito(Articulo, CarritoActual, PedidoNuevo),
    stock_alcanza(Articulo, CarritoActual, PedidoNuevo),
    Motivo = 'OK: pedido valido, dentro del limite y con stock disponible'.

% RECHAZADO 1 — articulo no existe en la carta
% \+ significa NOT: "es verdad que NO esta en carta"
validar_pedido(Articulo, _, _, rechazado, Motivo) :-
    \+ articulo_en_carta(Articulo),
    Motivo = 'Error: ese articulo no existe en nuestra carta'.

% RECHAZADO 2 — existe pero esta agotado
validar_pedido(Articulo, _, _, rechazado, Motivo) :-
    articulo_en_carta(Articulo),
    \+ hay_unidades(Articulo),
    Motivo = 'Error: articulo agotado, no quedan unidades en cocina'.

% RECHAZADO 3 — pide mas de lo que hay fisicamente
validar_pedido(Articulo, _, PedidoNuevo, rechazado, Motivo) :-
    articulo_en_carta(Articulo),
    hay_unidades(Articulo),
    \+ cantidad_en_rango(Articulo, PedidoNuevo),
    Motivo = 'Error: la cantidad pedida supera el stock fisico actual'.

% RECHAZADO 4 — supera el maximo por cliente
validar_pedido(Articulo, 0, PedidoNuevo, rechazado, Motivo) :-
    articulo_en_carta(Articulo),
    hay_unidades(Articulo),
    cantidad_en_rango(Articulo, PedidoNuevo),
    \+ respeta_limite_cliente(Articulo, PedidoNuevo),
    Motivo = 'Error: supera el maximo permitido por cliente'.

% RECHAZADO 5 — carrito acumulado supera el maximo
validar_pedido(Articulo, CarritoActual, PedidoNuevo, rechazado, Motivo) :-
    articulo_en_carta(Articulo),
    hay_unidades(Articulo),
    CarritoActual > 0,
    \+ no_supera_limite_carrito(Articulo, CarritoActual, PedidoNuevo),
    Motivo = 'Error: ya tienes ese articulo y la suma supera el limite'.


% ------------------------------------------------------------
% REGLA EXTRA — es_articulo_premium
%
%  Disenada por el equipo para identificar articulos de alto
%  valor (precio mayor a $20). Util para logica de descuentos
%  o resaltar productos especiales en el portal.
%  Combina: articulo_en_carta (AND ,) con precio > 20.
% ------------------------------------------------------------

es_articulo_premium(Articulo) :-
    articulo_en_carta(Articulo),
    precio(Articulo, PrecioUnitario),
    PrecioUnitario > 20.


% ------------------------------------------------------------
% REGLA — calcular_subtotal
%  "is" evalua la multiplicacion precio x cantidad.
% ------------------------------------------------------------

calcular_subtotal(Articulo, Cantidad, Subtotal) :-
    precio(Articulo, PrecioUnitario),
    Subtotal is PrecioUnitario * Cantidad.


% ------------------------------------------------------------
% REGLA — nivel_alerta_stock
%  Clasifica stock en tres niveles usando > y =< combinados.
%  Esto fue lo que mas tardamos en afinar — el orden de las
%  condiciones importa porque Prolog las evalua de izquierda
%  a derecha y para al primer fallo.
% ------------------------------------------------------------

nivel_alerta_stock(Articulo, critico) :-
    inventario(Articulo, UnidadesDisp, _),
    UnidadesDisp > 0,
    UnidadesDisp =< 3.

nivel_alerta_stock(Articulo, bajo) :-
    inventario(Articulo, UnidadesDisp, _),
    UnidadesDisp > 3,
    UnidadesDisp =< 8.

nivel_alerta_stock(Articulo, normal) :-
    inventario(Articulo, UnidadesDisp, _),
    UnidadesDisp > 8.


% ------------------------------------------------------------
% REGLA — sugerir_alternativa
%  Si un articulo se agota, sugiere otro de la misma categoria.
%  \= asegura que no se sugiera el mismo articulo.
% ------------------------------------------------------------

sugerir_alternativa(Articulo, Sugerencia) :-
    categoria(Articulo, categoria, TipoComida),
    categoria(Sugerencia, categoria, TipoComida),
    Sugerencia \= Articulo,
    hay_unidades(Sugerencia).


% ============================================================
%  GUIA DE CONSULTAS PARA LA DEMOSTRACION
%
%  Paso 1 — Cargar el archivo en SWI-Prolog:
%  ?- consult('sistema_experto_inventario.pl').
%
%  CONSULTAS PREPARADAS:
%
%  A. Pedido valido:
%  ?- validar_pedido(hamburguesa_clasica, 0, 2, Resultado, Motivo).
%
%  B. Rechazado — supera limite (max 3, pide 5):
%  ?- validar_pedido(alitas_bbq, 0, 5, Resultado, Motivo).
%
%  C. Rechazado — carrito acumulado supera limite:
%  ?- validar_pedido(hamburguesa_doble, 2, 2, Resultado, Motivo).
%
%  D. Nivel de alerta de un articulo:
%  ?- nivel_alerta_stock(alitas_bbq, Nivel).
%
%  E. Todos los articulos en estado critico:
%  ?- nivel_alerta_stock(Articulo, critico).
%
%  F. Calcular subtotal:
%  ?- calcular_subtotal(combo_familiar, 2, Subtotal).
%
%  G. Ver articulos premium:
%  ?- es_articulo_premium(Articulo).
%
%  H. Sugerir alternativa:
%  ?- sugerir_alternativa(alitas_bbq, Sugerencia).
%
%  CONSULTA EN VIVO — escribir en la defensa para demostrar
%  que entendemos el sistema:
%
%  "Dame todos los articulos premium que ademas tienen stock"
%  ?- es_articulo_premium(A), hay_unidades(A).
%
%  Esto combina DOS reglas con AND (,) en una sola consulta.
%  Prolog busca todos los articulos que cumplan ambas.
%
%  Otra consulta en vivo que podemos improvisar:
%  "Cuanto pagaria un cliente si pide 3 pizzas personales?"
%  ?- calcular_subtotal(pizza_personal, 3, Total).
% ============================================================
