Decisiones de diseño

1. Evitar ternas repetidas y respetar copias

El problema era que terna/3 podía generar la misma jugada varias veces porque hay cartas con varias copias en el mazo. Probé varias cosas: primero pensé en llevar una lista de ternas ya vistas, pero era un lío andar pasando esa lista por todos lados. También pensé en confiar en que el backtracking de Prolog no generaría duplicados, pero eso era falso: si hay tres copias de una carta, la misma terna puede salir varias veces.

Al final usé findall para juntar todas las ternas y luego sort/2 para ordenarlas y quitar los repetidos. Es lo más simple y además me da el orden que pide el enunciado. El costo es pequeño porque las ternas no son muchas. Lo malo es que si no usara el sort, la salida tendría duplicados y no pasaría las pruebas.

2. Reunir los errores en errores_mazo/1

Para juntar todos los errores usé findall y luego sort/2. Probé con setof, pero setof falla si no hay errores (devuelve false en vez de []), y eso no me servía porque mazo_valido/0 necesita que errores_mazo/1 devuelva [] cuando todo está bien. También pensé en usar assert/retract para ir acumulando errores, pero era más complicado y ensuciaba la base de conocimiento.

La negación (\+) la usé en desconocida(N) para verificar que una carta no está en el catálogo. Es segura porque N ya está instanciado (viene de en_mazo(N, _) o en_mano(N)). Si N estuviera libre, la negación sería insegura porque preguntaría "¿no existe ninguna carta en el catálogo?" en vez de "¿esta carta específica no está en el catálogo?". Por eso me aseguré de que N siempre venga ligada antes de la negación.

3. Precedencia en la DCG de consultas

Para que la DCG respetara la precedencia (no liga más fuerte que y, y y más que o) usé una DCG con niveles: cond_o llama a cond_y, que llama a cond_no, que llama a cond_simple. Cada nivel maneja un operador y llama al siguiente nivel de mayor precedencia.

La DCG es recursiva por la derecha (cond_o(C1 o C2) --> cond_y(C1), [o], cond_o(C2)), lo cual está bien porque consume al menos un token antes de la llamada recursiva. Si fuera recursiva por la izquierda, se colgaría. Los paréntesis no son necesarios porque la precedencia está codificada en la estructura de la DCG.

Un detalle que me costó fue convertir los valores numéricos a números en la DCG. Al principio los dejaba como átomos y la comparación con == fallaba porque '1' no es igual a 1. Lo arreglé con atom_number en la cláusula valor//1.

