"""T-112 · Los tres censos de T-98, corridos de nuevo sobre el árbol de hoy.

Los scripts de T-98 (tool/t98c_*) llevan sus decisiones atadas a las líneas de
un árbol que ya no existe. Este script no los cambia: los importa y, antes de
correrlos, rehace sus tablas con anclas por texto (T-152, D8), que no dependen
del número de línea:
- idioma: cada clave por línea de T-98 se lee en la copia de referencia
  (--antes, el lib/ de 5406e20) y se convierte en el texto completo de la
  cadena que quiso decidir; hoy, ese texto decide toda cadena igual en el
  mismo archivo. Las decisiones escritas aquí se anclan al inicio del texto;
- Material 3: cada decisión nombra el control y un fragmento de su línea.
Una ancla que no cae sobre ninguna cadena de hoy es una clave muerta: decides
en silencio lo que dice la regla por omisión, así que el censo se detiene y la
lista. También se detiene si una cadena queda sin decisión, si una visible
queda en inglés o mixta, si un control tiene color fijo o no tiene pantalla, o
si un mensaje no dice su causa y su acción y no está declarado en la tabla
(T-152, 10.195: aviso con la acción en pantalla o aviso de estado sin acción
propia, cada uno con su motivo, como las exclusiones declaradas de Material 3).

El resto es de T-112 y T-114: agrega las decisiones y el vocabulario que
piden las cadenas nuevas (cada una con su motivo), cambia la tabla de mensajes
por tool/t112_mensajes.py y deja los 20 textos de Flutter en su versión en
español (flutter_localizations, material_es.arb del SDK).

Uso (la salida va a TEMP, como en T-98):
    python -I tool/t112_censos.py . %TEMP%\\t152\\censos --antes %TEMP%\\t152\\head
"""
import argparse
import collections
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import t98c_censos as C  # noqa: E402
import t98c_idioma as I  # noqa: E402
import t98c_lexico as L  # noqa: E402
import t98c_material3 as M3  # noqa: E402
import t98c_mensajes as MSG  # noqa: E402
import t112_mensajes as N  # noqa: E402

_P = 'lib/features/vessel/presentation/'
_D = 'lib/features/vessel/domain/'
_DA = 'lib/features/vessel/data/'
_DISENO = 'lib/core/design/'


# ---------------------------------------------------------------------------
# 1. Anclas por texto
# ---------------------------------------------------------------------------
class Exacta(str):
    """Ancla que solo decide la cadena cuyo texto es exactamente este. Se usa
    con los textos cortos («sí», «no»), que como inicio decidirían de más."""


def cadenas_de(raiz, rel):
    """Las cadenas de un archivo, o ninguna si el archivo no está en ese árbol."""
    return L.cadenas_de(raiz, rel)[3] if (raiz / rel).is_file() else []


def con_letras(c):
    return I.LETRA.search(c.estatico) is not None


def anclas_de_t98(antes):
    """Las claves por línea de T-98, leídas en la referencia, como anclas por
    texto completo: ({(archivo, texto): decisión}, {archivo: omisión}). Gana la
    clave más estrecha: (línea, prefijo), línea y por último el rango."""
    anclas, omision, prioridad = {}, {}, {}
    for rel, tabla in I.POR_ARCHIVO.items():
        cadenas = cadenas_de(antes, rel)
        for clave, decision in tabla.items():
            if clave == '*':
                omision[rel] = decision
                continue
            if isinstance(clave, int):
                rango, cubiertas = 2, [c for c in cadenas if c.linea == clave]
            elif isinstance(clave[1], str):
                rango = 3
                cubiertas = [c for c in cadenas
                             if c.linea == clave[0] and c.texto.startswith(clave[1])]
            else:
                rango = 1
                cubiertas = [c for c in cadenas if clave[0] <= c.linea <= clave[1]]
            for c in cubiertas:
                if con_letras(c) and prioridad.get((rel, c.texto), 0) <= rango:
                    anclas[(rel, c.texto)] = decision
                    prioridad[(rel, c.texto)] = rango
    return anclas, omision


def empieza(c, texto):
    return c.texto == texto if isinstance(texto, Exacta) else c.texto.startswith(texto)


def resolver_idioma(root, anclas, omision):
    """Escribe en I.POR_ARCHIVO la tabla de hoy: la omisión de cada archivo y,
    por cada cadena que empieza como un ancla, la clave (línea, texto) con su
    decisión. Devuelve las anclas que cayeron sobre alguna cadena."""
    por_archivo = collections.defaultdict(list)
    for (rel, texto), decision in anclas.items():
        por_archivo[rel].append((texto, decision))
    I.POR_ARCHIVO = {rel: {'*': decision} for rel, decision in omision.items()}
    usadas = set()
    for rel, tabla in por_archivo.items():
        actual = I.POR_ARCHIVO.setdefault(rel, {})
        for c in cadenas_de(root, rel):
            if not con_letras(c):
                continue
            candidatas = [(texto, decision) for texto, decision in tabla if empieza(c, texto)]
            if not candidatas:
                continue
            texto, decision = max(candidatas, key=lambda x: len(x[0]))
            actual[(c.linea, c.texto)] = decision
            usadas.add((rel, texto))
    return usadas


def exigir_vivas(muertas, que):
    if muertas:
        for rel, texto in sorted(muertas):
            print(f'CLAVE MUERTA ({que}) {rel} · {texto[:90]}')
        raise SystemExit(f'{len(muertas)} claves muertas ({que}): ninguna cadena de hoy empieza '
                         'por ese texto. Reancla cada una o retírala con su motivo.')


def _lineas(root, rel):
    return L.leer(root / rel).split('\n') if (root / rel).is_file() else []


def resolver_material3(root):
    """Escribe las tablas de Material 3 con las líneas de hoy. Devuelve las
    anclas que no cayeron sobre ningún control."""
    muertas = []
    lineas, controles = {}, {}

    def _controles(rel):
        if rel not in controles:
            controles[rel] = M3.controles(root, rel) if (root / rel).is_file() else []
        return controles[rel]

    for tabla, destino in ((M3_REJILLA, M3.REJILLA), (M3_NO_INTERACTIVOS, M3.NO_INTERACTIVOS),
                           (M3_OBSERVACIONES, M3.OBSERVACIONES), (M3_RESUELTOS, M3.RESUELTOS)):
        destino.clear()
        for (rel, control, linea_f, tramo_f), valor in tabla.items():
            lineas.setdefault(rel, _lineas(root, rel))
            filas = [f for f in _controles(rel)
                     if f['control'] == control and linea_f in lineas[rel][f['linea'] - 1]
                     and (tramo_f is None or tramo_f in f['tramo'])]
            if not filas:
                muertas.append((rel, f'{control} · {linea_f}'))
                continue
            for f in filas:
                destino[(rel, f['linea'])] = valor

    # Archivo → pantalla por omisión (lo de T-98 y lo de aquí); las excepciones
    # por rango de T-98 se rehacen como la extensión de una declaración.
    M3.PANTALLA_DE = {rel: {'*': tabla['*']} for rel, tabla in M3.PANTALLA_DE.items()}
    for rel, pantalla in PANTALLA_DE.items():
        M3.PANTALLA_DE.setdefault(rel, {})['*'] = pantalla
    for rel, marca, pantalla in PANTALLA_EN:
        lineas.setdefault(rel, _lineas(root, rel))
        empieza_en = next((n for n, linea in enumerate(lineas[rel], 1) if marca in linea), None)
        if empieza_en is None:
            muertas.append((rel, f'pantalla {pantalla} · {marca}'))
            continue
        termina_en = next((n for n in range(empieza_en, len(lineas[rel]))
                           if lineas[rel][n] == '}'), empieza_en)
        M3.PANTALLA_DE.setdefault(rel, {})[(empieza_en, termina_en)] = pantalla

    implicitos = []
    for pantalla, control, rel, fragmento in IMPLICITOS:
        lineas.setdefault(rel, _lineas(root, rel))
        sitios = [n for n, linea in enumerate(lineas[rel], 1) if fragmento in linea]
        if not sitios:
            muertas.append((rel, f'implícito {pantalla} · {fragmento}'))
            continue
        nombre = rel.rsplit('/', 1)[-1]
        lugar = f'{nombre}:{sitios[0]}' + ''.join(f' y :{n}' for n in sitios[1:])
        implicitos.append((pantalla, control, lugar))
    M3.IMPLICITOS = implicitos
    return muertas


# ---------------------------------------------------------------------------
# 2. Lo que T-112 y T-114 agregan a las decisiones de idioma
# ---------------------------------------------------------------------------
V, NV = I.V, I.NV
PANTALLA = I.PANTALLA
MENSAJE = V('pantalla', 'mensaje de error (censo 3), leído en su pantalla')
INALCANZABLE = NV('NV-INALCANZABLE', 'rama que no se ejecuta: el lector etiqueta siempre un segmento '
                  'antes de leer (T-112), así que este genérico no se alcanza')

OPERACION = V('pantalla', 'operación que nombra el mensaje de error (M001, M006, T-112)')
LOCALE = NV('NV-CODIGO', 'código de idioma del locale de la app (T-112)')
FUENTE = V('pantalla', 'nombre de la fuente dentro del mensaje M050 (T-112)')
VALOR_CSV = V('archivo', 'valor del CSV exportado, en español (T-112)')
SEGMENTOS = V('pantalla', 'segmentos que nombra M004 cuando el lector falla en esa fase (T-112)')
EXCEPCION_INTERNA = NV('NV-EXCEPCION-INTERNA', 'ArgumentError o FormatException ante un color o una ruta mal '
                                             'formados: los datos son constantes y la prueba los recorre todos, '
                                             'así que la app no la alcanza (T-114, 10.19)')
# T-152 (D8): lo que decide las cadenas nuevas desde T-114.
CLAVE = NV('NV-CLAVE', 'clave interna que identifica una revisión, un filtro o un campo; no se muestra')
DEPURACION = NV('NV-DEPURACION', 'debugLabel de un FocusNode: solo lo leen las herramientas de depuración')
PUERTO = V('pantalla', 'mensaje de validación del puerto que se asigna a un color (Parámetros, S07), leído en su '
                       'pantalla')
CODIGO_FIRESTORE = NV('NV-CODIGO', 'código de error de Firestore, que la app traduce a un mensaje en español; no '
                                   'se muestra')

# Decisiones por archivo («*»): cada archivo tiene un solo canal, y el idioma lo
# juzga el censo texto por texto.
POR_ARCHIVO = {
    (_DISENO + 'bs_formato.dart'): V(
        'pantalla', 'formatos de número con su unidad («28.7 t», «28 650 kg»), leídos en pantalla (T-114)'),
    (_DISENO + 'bs_tipografia.dart'): NV(
        'NV-CODIGO', 'nombres de familias tipográficas (fontFamily): no se leen (T-114)'),
    (_DISENO + 'componentes/bs_celda.dart'): V(
        'pantalla', 'rótulos de la marca de operación en la celda del plano (T-114, Fase 2)'),
    (_DISENO + 'componentes/bs_tira_de_bahias.dart'): V(
        'accesibilidad', 'etiqueta de accesibilidad de la casilla de bahía (T-114, Fase 2)'),
    (_P + 'providers/voyage_ui_state.dart'): V(
        'pantalla', 'textos del previo: la banda, «sin evaluar», exportar y la operación del error (T-114, Fase 3)'),
    (_P + 'widgets/inicio_view.dart'): V(
        'pantalla', 'textos del inicio: recientes, perfiles, nube y la operación del error (T-114, Fase 3)'),
    # Fase 2 bis y Fase 3, entrega 2 (la dirección C).
    (_DISENO + 'bs_categorico.dart'): NV(
        'NV-CODIGO', 'nombres de los doce tonos de la rueda de «Colorear por» (DESIGN.md 13.4): nombres '
                     'de código y de documentación, no se leen en pantalla (T-114, Fase 2 bis)'),
    (_DISENO + 'componentes/bs_banda_muelle.dart'): V(
        'pantalla', 'los segmentos Descarga / Carga de la banda del muelle (T-114, Fase 2 bis)'),
    (_DISENO + 'componentes/bs_marca.dart'): V(
        'accesibilidad', 'etiqueta accesible de la marca («BayStream», «BayStream, leyendo») (T-114, Fase 2 bis)'),
    (_DISENO + 'componentes/bs_silueta_buque.dart'): V(
        'accesibilidad', 'etiquetas accesibles de la silueta y de cada bahía, y «Proa» / «Popa» (T-114, Fase 2 bis)'),
    (_DISENO + 'componentes/bs_panel_en_vivo.dart'): V(
        'pantalla', 'el panel «En vivo»: título, los roles Muelle / Oficina, en línea / sin conexión y el '
                    'texto sin movimientos (T-114, Fase 2 bis)'),
    (_P + 'providers/plano_providers.dart'): V(
        'pantalla', 'las vistas de «Colorear por» (Estado, Destino, Tipo de vacío) y los eventos de «En vivo» '
                    '(Bajado, Cargado, hace N min…) (T-114, Fase 3, entrega 2)'),
    (_P + 'widgets/cifras_del_viaje.dart'): V(
        'pantalla', 'las tarjetas de cifra del plano: Descarga, Por bajar, Re‑estibas, Carga, Llenos, Vacíos, '
                    'Conflictos, Alertas y sus detalles (T-114, Fase 3, entrega 2)'),
    (_P + 'widgets/detalle_contenedor.dart'): V(
        'pantalla', 'el detalle del contenedor: filas (Celda, Tipo ISO, Estado, VGM, Peso bruto, puertos, '
                    'Naviera), las señales de carga especial y «Sin declarar»; la clave C: no se lee '
                    '(T-114, Fase 3, entrega 2)'),
    (_P + 'widgets/en_vivo_del_viaje.dart'): V(
        'pantalla', 'el resumen de «En vivo» mientras se lee la operación (T-114, Fase 3, entrega 2)'),
    (_P + 'widgets/navegacion_del_viaje.dart'): V(
        'pantalla', 'los destinos de la navegación (Plano, Lista, Avance, Estadísticas / Estad., Más) '
                    '(T-114, Fase 3, entrega 2)'),
    (_P + 'widgets/silueta_del_viaje.dart'): V(
        'accesibilidad', 'el rótulo accesible del avance bajo cada bahía de la silueta (T-114, Fase 3, entrega 2)'),
    # Corrección de la entrega 2 (10.21): el chip del zoom sale de la rejilla.
    (_P + 'widgets/zoom_del_plano.dart'): V(
        'pantalla', 'el chip y el menú del zoom del plano: el porcentaje, «Alejar plano», «Restablecer» y '
                    '«Acercar plano», antes en plan_drag_confirmation.dart (T-114, Fase 3, entrega 2, 10.20)'),
    # El paquete de íconos e ilustraciones (10.19, DESIGN.md 13.11).
    (_DISENO + 'bs_iconos.dart'): NV(
        'NV-CODIGO', 'nombre de la familia tipográfica de los íconos del dominio (fontFamily BayStreamIconos): '
                     'no se lee (T-114, 10.19)'),
    (_DISENO + 'bs_ilustraciones.dart'): NV(
        'NV-CODIGO', 'datos que genera tool/bs_ilustraciones_generar.py desde design/ilustraciones/*.json: el '
                     'nombre del dibujo, el grupo del SVG y los nombres de color de la paleta (13.11); no se '
                     'leen. La descripción de cada dibujo se decide aparte, en preparar() (T-114, 10.19)'),
    (_DISENO + 'componentes/bs_ilustracion.dart'): NV(
        'NV-CODIGO', 'nombres de color de las ilustraciones que BsIlustracion resuelve a tokens del tema, y el '
                     'comando L de la ruta (13.11); no se leen (T-114, 10.19)'),
    # La corrección del paquete (10.23, H1 y O1): el ícono principal del contenedor dice su condición.
    (_P + 'widgets/iconos_del_dominio.dart'): V(
        'pantalla', 'los nombres de la condición del contenedor («Carga peligrosa», «Refrigerado», «Fuera de '
                    'medida», «Vacío», «Tanque», «Plataforma», «Techo abierto», «Contenedor de 20, 40 o 45 '
                    'pies»): la descripción emergente y la etiqueta accesible del ícono principal en la Lista, '
                    'la búsqueda y el detalle (DESIGN.md 13.11, regla 3) (T-114, 10.23)'),
    # La travesía del inicio (10.24, DESIGN.md 13.11, regla 7).
    (_DISENO + 'componentes/bs_travesia.dart'): NV(
        'NV-CODIGO', 'los nombres de grupo de las formas de sin_conexion que la travesía toma del paquete '
                     '(casco_perfil, perfil_0_0 a perfil_0_4, caseta, puente, agua, flotacion); no se leen '
                     '(T-114, 10.24)'),
    # T-152 (D8): los archivos que entraron desde T-114 y quedaron sin decisión.
    (_D + 'services/un_locode.dart'): NV(
        'NV-DATOS', 'código ISO 3166-1 alfa-2 de país: dato de la validación UN/LOCODE (T-144), no se muestra'),
    (_P + 'widgets/resumen_del_modo.dart'): V(
        'pantalla', 'rótulos, cifras y avisos del resumen del plan (T-114), leídos en pantalla'),
    (_P + 'pages/account_admin_page.dart'): V(
        'pantalla', 'textos de la pantalla «Administrar cuentas» (T-149, S20): roles, filtros, avisos, '
                    'confirmaciones y resultados, leídos en pantalla'),
    (_P + 'formatters/consulta_de_busqueda.dart'): NV(
        'NV-DATOS', 'sinónimos y claves internas de la búsqueda (lo que se puede teclear para hallar una carga '
                    'especial): se comparan, no se muestran'),
    (_P + 'widgets/filtros_de_la_lista.dart'): V(
        'pantalla', 'rótulos y cuentas de los filtros de la Lista (S01), leídos en pantalla o en su etiqueta '
                    'accesible'),
    (_P + 'formatters/carga_especial.dart'): V(
        'pantalla', 'rótulos de la carga especial y de sus medidas fuera de galibo (Lista, búsqueda y detalle)'),
    (_D + 'entities/port_color_assignments.dart'): NV(
        'NV-DATOS', 'códigos UN/LOCODE fijos de la paleta, nombres de argumento y mensajes de invariante '
                    '(ArgumentError) de la entidad: la app la construye por fromJson o tryFromJson, que no lanzan'),
    (_DA + 'repositories/firestore_account_admin_repository.dart'): V(
        'pantalla', 'mensajes de la nube y de validación de la lista de cuentas (T-149, S20), leídos en su pantalla'),
    (_DA + 'repositories/firestore_port_colors_repository.dart'): V(
        'pantalla', 'mensajes de la nube y de validación de los colores de puerto (T-115, S07), leídos en su pantalla'),
    (_D + 'services/departure_baplie_review.dart'): NV(
        'NV-CODIGO', 'códigos del BAPLIE de salida (T-132): unidades de temperatura, repertorios UNO y el segmento '
                     'TMP; no se muestran'),
    (_D + 'entities/authorized_account.dart'): V(
        'pantalla', 'avisos de validación del formulario de cuentas (T-149, S20), leídos en su pantalla'),
    (_P + 'widgets/aviso_del_plan.dart'): V(
        'pantalla', 'avisos del plan agregado por la oficina y de la operación sin plan (T-130), con su acción '
                    '«Abrir»; leídos en pantalla'),
    (_P + 'widgets/aviso_del_listado.dart'): V(
        'pantalla', 'aviso del listado actualizado por la oficina (T-127), leído en pantalla'),
    (_P + 'widgets/aviso_del_cierre.dart'): V(
        'pantalla', 'aviso del cierre de la operación por la oficina (T-143), leído en pantalla'),
    (_P + 'widgets/aviso_de_la_desactivacion.dart'): V(
        'pantalla', 'aviso de la cuenta desactivada (T-149), leído en pantalla'),
    (_P + 'widgets/avisos_del_viaje.dart'): V(
        'pantalla', 'textos de los avisos del viaje (T-147): el del perfil vigente y la acción «Ver»'),
    (_P + 'providers/plan_attach_provider.dart'): V(
        'pantalla', 'avisos al agregar un plan que ya está publicado en la nube (T-130), leídos en pantalla'),
    (_P + 'widgets/port_colors_section.dart'): V(
        'pantalla', 'textos de la sección de colores de puerto (T-115, S07), leídos en pantalla'),
    (_P + 'providers/oficina_providers.dart'): NV(
        'NV-PERSISTENCIA', 'valor guardado de la preferencia de la barra de la oficina (T-117); en pantalla se '
                           'dice de otra forma'),
    (_D + 'services/repeated_containers.dart'): V(
        'pantalla', 'textos del rechazo por matrículas repetidas (T-147) y del detalle de la celda'),
    ('lib/core/utils/fecha_corta.dart'): V(
        'pantalla', 'abreviaturas de los meses de las fechas cortas (ene, feb…), leídas en pantalla'),
    (_DISENO + 'componentes/bs_buque_en_corte.dart'): V(
        'accesibilidad', 'etiqueta accesible de cada bahía y descripción de «El buque en corte» (S03)'),
    (_DISENO + 'componentes/bs_selector_de_modo.dart'): V(
        'accesibilidad', 'nombre del selector de modo y el sufijo «elegido» en la etiqueta accesible (S02)'),
    (_DISENO + 'componentes/bs_barra_de_magnitud.dart'): V(
        'accesibilidad', 'sustantivo que concuerda con la cifra en la etiqueta accesible de la barra (S03)'),
    (_DISENO + 'componentes/bs_distintivo_de_rol.dart'): V(
        'accesibilidad', 'pista y etiqueta del distintivo de rol (S01): «Abre Nube y cuenta», «Rol: …»'),
    (_P + 'widgets/franjas_del_plano.dart'): V(
        'pantalla', 'nombre de la bahía en la franja (S02) y el texto de su etiqueta accesible: contenedores, '
                    'reservas y tapas sin declarar'),
    (_P + 'formatters/estadisticas_del_viaje.dart'): V(
        'pantalla', 'rótulos de Estadísticas (S03): sin destino, sin naviera, «Incluye» y los vacíos asignados'),
    (_P + 'widgets/dialogo_agregar_plan.dart'): V(
        'pantalla', 'textos del diálogo para agregar un plan a la operación (T-130): fecha de guardado o de '
                    'publicación, y la acción del rechazo'),
}

# Decisiones por cadena: (archivo, inicio del texto) → decisión. Se escriben
# con el inicio del texto, no con la línea, así que el código puede moverse.
ANCLAS = {
    # T-112, reanclado por texto en T-152 (las 36 claves por línea se habían
    # vencido: 27 no caían sobre ninguna cadena y 1 decidía otra).
    ('lib/core/app.dart', Exacta('es')): LOCALE,
    ('lib/core/errors/exceptions.dart', Exacta('unexpected_segment')): NV(
        'NV-CODIGO', 'código del fallo inesperado del lector (T-112)'),
    (_DA + 'repositories/firebase_session_repository.dart', 'No se pudo iniciar sesión por un error inesperado'): MENSAJE,
    (_DA + 'repositories/firebase_session_repository.dart', 'No se pudo iniciar sesión: el servicio de cuentas'): MENSAJE,
    (_DA + 'repositories/firebase_session_repository.dart', 'No se pudo enviar el correo de recuperación'): MENSAJE,
    (_DA + 'repositories/firebase_session_repository.dart', 'No se pudo cerrar la sesión por un error'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'Publicar y cerrar exige sesión'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'La nube devolvió un error que BayStream no reconoce'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', Exacta('plano de llegada')): FUENTE,
    (_DA + 'repositories/firestore_operation_sync.dart', Exacta('plan de carga')): FUENTE,
    (_DA + 'repositories/firestore_operation_sync.dart', Exacta('listado de la agencia')): FUENTE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'La operación ya no está en la nube'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'Sin respuesta de la nube: unirse requiere red'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'No se encontró la operación para cerrarla'): MENSAJE,
    (_DA + 'repositories/firestore_operation_sync.dart', 'Sin respuesta de la nube: cerrar requiere red'): MENSAJE,
    (_DA + 'services/export_list_parser_service.dart', 'El libro no tiene hojas con datos'): MENSAJE,
    (_DA + 'services/export_service.dart', Exacta('lleno')): VALOR_CSV,
    (_DA + 'services/export_service.dart', Exacta('vacío')): VALOR_CSV,
    (_DA + 'services/export_service.dart', Exacta('desconocido')): VALOR_CSV,
    (_DA + 'services/export_service.dart', Exacta('sí')): VALOR_CSV,
    (_DA + 'services/export_service.dart', Exacta('no')): VALOR_CSV,
    (_DA + 'services/baplie_parser_service.dart', 'Fallo inesperado del lector'): NV(
        'NV-REEMPLAZADO', 'mensaje técnico de la excepción: la pantalla muestra M004 con el segmento y esto va '
                          'al registro'),
    (_DA + 'services/baplie_parser_service.dart', Exacta('UNH y DTM')): SEGMENTOS,
    (_DA + 'services/baplie_parser_service.dart', Exacta('BGM y LOC')): SEGMENTOS,
    (_DA + 'services/baplie_parser_service.dart', 'la cabecera UNH declara'): MENSAJE,
    (_P + 'formatters/vessel_error_message.dart', 'No se pudo interpretar el archivo BAPLIE: el lector falló'): INALCANZABLE,
    ('lib/core/utils/voyage_number.dart', Exacta('UNKNOWN')): NV(
        'NV-PERSISTENCIA', 'valor guardado cuando el TDT no trae número; forma parte de la identidad del viaje '
                           'y no se muestra: en pantalla y en el PDF dice «sin número»'),
    ('lib/core/utils/voyage_number.dart', Exacta('sin número')): V(
        'pantalla', 'número de viaje ausente, en pantalla y en el PDF'),
    (_P + 'pages/parameters_page.dart', 'guardar el tema'): OPERACION,
    (_P + 'pages/vessel_profiles_page.dart', 'leer los perfiles guardados'): OPERACION,
    # T-114 (10.19): los errores de datos de las ilustraciones.
    (_DISENO + 'componentes/bs_ilustracion.dart', Exacta('nombre')): EXCEPCION_INTERNA,
    (_DISENO + 'componentes/bs_ilustracion.dart', 'No es un color de la paleta de las ilustraciones'): EXCEPCION_INTERNA,
    (_DISENO + 'componentes/bs_ilustracion.dart', 'La ruta termina a medias'): EXCEPCION_INTERNA,
    (_DISENO + 'componentes/bs_ilustracion.dart', 'Se esperaba un número y llegó'): EXCEPCION_INTERNA,
    (_DISENO + 'componentes/bs_ilustracion.dart', 'Un número sin comando'): EXCEPCION_INTERNA,
    (_DISENO + 'componentes/bs_ilustracion.dart', 'Comando «'): EXCEPCION_INTERNA,
    # T-152 (D8): lo que en un archivo de un solo canal se sale de la regla.
    (_D + 'services/un_locode.dart', 'no tiene la forma de un UN/LOCODE'): PUERTO,
    (_D + 'services/un_locode.dart', 'el país {pais} no existe'): PUERTO,
    (_D + 'services/un_locode.dart', 'Falta el código del puerto'): PUERTO,
    (_D + 'services/un_locode.dart', '«{valor}» no tiene forma'): PUERTO,
    (_D + 'services/un_locode.dart', '«{valor}» es un código de convenio'): PUERTO,
    (_D + 'services/un_locode.dart', 'El país {pais} no existe'): PUERTO,
    (_P + 'widgets/resumen_del_modo.dart', Exacta('resumen-error')): CLAVE,
    (_P + 'widgets/resumen_del_modo.dart', Exacta('plan-repetido')): CLAVE,
    (_P + 'widgets/resumen_del_modo.dart', Exacta('discharge-sin-operacion')): CLAVE,
    (_P + 'widgets/resumen_del_modo.dart', Exacta('order-sin-listado')): CLAVE,
    (_D + 'services/operation_sources.dart', Exacta('closed_operation')): CLAVE,
    # Valores ocultos de un desplegable y códigos de Firestore que el vocabulario leía como español.
    (_P + 'pages/hatch_covers_page.dart', Exacta('automatic')): NV(
        'NV-CODIGO', 'valor oculto del desplegable del tipo de tapa automática; se lee su Text'),
    (_P + 'pages/hatch_covers_page.dart', Exacta('crane')): NV(
        'NV-CODIGO', 'valor oculto del desplegable del tipo de tapa automática; se lee su Text'),
    (_DA + 'repositories/firestore_operation_sync.dart', Exacta('permission-denied')): CODIGO_FIRESTORE,
    (_P + 'pages/account_admin_page.dart', Exacta('authorize')): NV(
        'NV-CODIGO', 'prefijo de las claves (ValueKey) de los campos del formulario; no se muestra'),
    (_P + 'pages/account_admin_page.dart', Exacta('edit')): NV(
        'NV-CODIGO', 'prefijo de las claves (ValueKey) de los campos del formulario; no se muestra'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'Peligrosa IMDG'): V(
        'pantalla', 'nombre de la carga peligrosa y su descripción (Lista, búsqueda y detalle)'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'Refrigerado'): V(
        'pantalla', 'nombre del contenedor refrigerado y su descripción (Lista, búsqueda y detalle)'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'Fuera de medida'): V(
        'pantalla', 'nombre del contenedor fuera de medida y su descripción (Lista, búsqueda y detalle)'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'de clase '): V(
        'pantalla', 'detalle de la búsqueda: la clase IMDG o el número ONU que se entendieron'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'con UN'): V(
        'pantalla', 'detalle de la búsqueda: la clase IMDG o el número ONU que se entendieron'),
    (_P + 'formatters/consulta_de_busqueda.dart', '{nombres.take('): V(
        'pantalla', 'la línea de la búsqueda que dice qué se entendió («17 peligrosos o refrigerados»)'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'que coincide'): V(
        'pantalla', 'la línea de la búsqueda que dice qué se entendió («… que coinciden con «GTSTC»»)'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'IMO sin clase'): V(
        'pantalla', 'cómo se nombra una carga peligrosa sin clase declarada'),
    (_P + 'formatters/consulta_de_busqueda.dart', 'el archivo no trae temperatura'): V(
        'pantalla', 'lo que dice la descripción de un refrigerado sin temperatura en el archivo'),
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('naviera')): CLAVE,
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('destino')): CLAVE,
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('carga')): CLAVE,
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('todas')): CLAVE,
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('todos')): CLAVE,
    (_P + 'widgets/filtros_de_la_lista.dart', Exacta('sin-destino')): CLAVE,
    (_D + 'entities/port_color_assignments.dart', 'La ranura {slot} no es asignable'): PUERTO,
    (_D + 'entities/port_color_assignments.dart', '«{code}» ya tiene color fijo en la paleta'): PUERTO,
    (_D + 'entities/port_color_assignments.dart', '«{code}» ya está asignado a la ranura'): PUERTO,
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('name')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('role')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('active')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('admin')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('updatedAt')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('updatedBy')): NV(
        'NV-PERSISTENCIA', 'campo del documento authorized/{uid} en Firestore (T-149); no se muestra'),
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('uid')): NV(
        'NV-CODIGO', 'nombre del campo del fallo de validación (T-149); no se muestra'),
    (_DA + 'repositories/firestore_port_colors_repository.dart', Exacta('sin oficina')): NV(
        'NV-INALCANZABLE', 'rama que no se ejecuta: el resultado ya se comprobó con isLeft justo antes'),
    # Los códigos de error de Firestore que cada repositorio traduce a un mensaje en español.
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('permission-denied')): CODIGO_FIRESTORE,
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('unavailable')): CODIGO_FIRESTORE,
    (_DA + 'repositories/firestore_account_admin_repository.dart', Exacta('unknown')): CODIGO_FIRESTORE,
    (_DA + 'repositories/firestore_port_colors_repository.dart', Exacta('permission-denied')): CODIGO_FIRESTORE,
    (_DA + 'repositories/firestore_port_colors_repository.dart', Exacta('unavailable')): CODIGO_FIRESTORE,
    (_DA + 'repositories/firestore_port_colors_repository.dart', Exacta('unknown')): CODIGO_FIRESTORE,
    (_D + 'services/departure_baplie_review.dart', 'La salida contiene caracteres sin codificar'): MENSAJE,
    (_D + 'services/departure_baplie_review.dart', Exacta('°C')): V(
        'pantalla', 'grados con su unidad en la etiqueta de la temperatura, que el escritor intercala en el aviso '
                    'de discrepancia (S13)'),
    (_D + 'services/departure_baplie_review.dart', Exacta('°F')): V(
        'pantalla', 'grados con su unidad en la etiqueta de la temperatura, que el escritor intercala en el aviso '
                    'de discrepancia (S13)'),
    (_D + 'services/departure_baplie_review.dart', Exacta('sin declarar')): V(
        'pantalla', 'cómo nombra el mensaje del escritor un repertorio que el UNB no declara (S13)'),
    (_DA + 'repositories/source_revisions.dart', '{kind.wire}-r'): NV(
        'NV-PERSISTENCIA', 'id del documento de un trozo revisado en la nube; no se muestra'),
    (_P + 'widgets/port_colors_section.dart', Exacta('MXVER')): NV(
        'NV-DATOS', 'código UN/LOCODE de muestra con el que se prevé el color; no se muestra'),
    (_P + 'widgets/puente_del_plano.dart', 'borde-del-puente'): DEPURACION,
    ('lib/features/vessel/di/composicion.dart', Exacta('es-GT')): NV(
        'NV-CODIGO', 'código de idioma que pide el reconocedor de voz en la Web (T-152, RNF-005)'),
    (_DISENO + 'componentes/bs_buque_en_corte.dart', Exacta('Proa')): NV(
        'NV-MEDICION', 'texto que solo se mide (TextPainter) para reservar el ancho del rótulo; el rótulo lo '
                       'escribe otro Text'),
    (_DISENO + 'componentes/bs_buque_en_corte.dart', Exacta('Popa')): NV(
        'NV-MEDICION', 'texto que solo se mide (TextPainter) para reservar el ancho del rótulo; el rótulo lo '
                       'escribe otro Text'),
    (_DISENO + 'componentes/bs_selector_de_modo.dart', Exacta('Entrada elegida')): DEPURACION,
    (_P + 'pages/parameters_page.dart', 'No se guardó'): V(
        'pantalla', 'aviso de que no se guardó el tema o una preferencia (T-112, T-117)'),
    (_P + 'pages/vessel_profiles_page.dart', Exacta('Perfil guardado')): V(
        'pantalla', 'aviso al guardar el perfil (T-112)'),
    (_P + 'pages/vessel_profiles_page.dart', 'No se guardó el perfil'): V(
        'pantalla', 'aviso al guardar el perfil (T-112)'),
    (_P + 'formatters/cuentas_de_los_filtros.dart', 'Sin destino'): V(
        'pantalla', 'rótulo del grupo de contenedores sin destino en la Lista (S01)'),
    (_P + 'providers/sync_providers.dart', 'No se publica'): V(
        'pantalla', 'acción con la que empieza el rechazo por matrículas repetidas (T-147); se lee en el aviso'),
}

# Cadenas de T-98 que desde la referencia cambiaron de texto, de archivo o
# desaparecieron. La clave es el ancla tal como sale de la referencia; el
# valor, (archivo de hoy o None, inicio del texto de hoy o None, motivo). Con
# None la cadena se dio de baja: queda escrita aquí, nunca callada.
REANCLADAS = {
    # T-152 (RNF-005): el formato de exportación pasó de data/ al dominio.
    (_DA + 'services/export_service.dart', 'PDF'): (_D + 'entities/voyage_export_format.dart', 'PDF',
                                                     'el enumerado de formatos vive en el dominio'),
    (_DA + 'services/export_service.dart', 'CSV'): (_D + 'entities/voyage_export_format.dart', 'CSV',
                                                     'el enumerado de formatos vive en el dominio'),
    (_DA + 'services/export_service.dart', 'JSON'): (_D + 'entities/voyage_export_format.dart', 'JSON',
                                                      'el enumerado de formatos vive en el dominio'),
    (_DA + 'services/export_list_parser_service.dart', 'CODIGO'): (None, None,
                                                                   'el lector ya no compara con ese literal: '
                                                                   'busca el inicio del código con _codigoStart'),
}

# Corrección de T-98 que la regla automática clasificó y la lectura corrige.
CORRECCION = ((_P + 'widgets/loading_controls.dart', Exacta('Ág')))

DESCRIPCION_ILUSTRACION = V(
    'accesibilidad', 'la descripción del dibujo: etiqueta accesible por omisión de BsIlustracion (Semantics, '
                     'imagen) (T-114, 10.19)')

# Palabras nuevas sin tilde de las cadenas visibles que no son españolas.
T112_VOCABULARIO = {
    **{w: (I.SIGLA, 'segmento EDIFACT') for w in ('MEA', 'LOC', 'EQD', 'UNA', 'DTM', 'BGM', 'UNT', 'UNZ')},
    'SMDG15': (I.SIGLA, 'identificador de versión del estándar'),
    'cm': (I.FORMATO, 'unidad'),
    'UID': (I.SIGLA, 'identificador de la cuenta en Firebase; lo dice la pantalla «Administrar cuentas» (T-149)'),
    # T-152 (D11): el aviso del buscador sugiere escribir «reefer»; es un
    # término de búsqueda admitido, no un texto sin traducir.
    'reefer': (I.PRESTAMO, 'término de búsqueda admitido: el aviso del buscador sugiere escribirlo'),
}

# Los textos que pone Flutter, con flutter_localizations y locale es: el texto
# es el de material_es.arb (SDK 3.38.9); el resto de cada fila, el de T-98.
ES_FLUTTER = {
    'F01': 'Atrás', 'F02': 'Alerta', 'F03': 'Cerrar', 'F04': 'Sombreado',
    'F05': 'Cerrar Hoja inferior', 'F06': 'Menú emergente', 'F07': 'Eliminar',
    'F08': 'Pestaña 1 de 3', 'F09': 'Quedan N caracteres', 'F10': 'Contraído / Desplegado',
    'F11': 'Desplegar para ver más detalles / Contraer', 'F12': 'Cortar / Copiar / Pegar / Seleccionar todo',
    'F13': 'Buscador visual / Buscar en la Web / Compartir', 'F14': 'Seleccionar fecha', 'F15': 'Cancelar / ACEPTAR',
    'F16': 'Cambiar a cuadro de texto / Cambiar a calendario', 'F17': 'Introduce una fecha / dd/mm/aaaa',
    'F18': 'Formato no válido. / Fuera del periodo válido.',
    'F19': 'Mes anterior / Mes siguiente / Seleccionar año',
    'F20': 'meses y días en español, como «octubre de 2026» (test/t112_localization_test.dart)',
}


# ---------------------------------------------------------------------------
# 3. Material 3
# ---------------------------------------------------------------------------
# Anclas por texto: (archivo, control, fragmento de su línea, fragmento de sus
# argumentos o None). Resuelven a las líneas de hoy en resolver_material3().
M3_REJILLA = {
    (_P + 'widgets/plan_drag_confirmation.dart', 'LongPressDraggable', 'child: LongPressDraggable<_PlanDrag>(', None):
        '_PlanDragSource: origen del arrastre de una celda de la rejilla',
    (_P + 'widgets/plan_drag_confirmation.dart', 'GestureDetector', 'cell = GestureDetector(', None):
        'PlanDragCell: pulsación larga sin sesión sobre una celda de la rejilla',
    (_P + 'widgets/plan_drag_confirmation.dart', 'DragTarget', 'child: DragTarget<_PlanDrag>(', None):
        'PlanDragCell: destino de arrastre de una celda de la rejilla',
}
M3_NO_INTERACTIVOS = {
    (_P + 'pages/voyage_comparison_page.dart', 'ListTile', 'return ListTile(', None):
        'ListTile sin onTap (fila de la lista)',
    # T-152 (D10): los dos bordes para redimensionar no son controles de
    # Material; responden al puntero y se excluyen de la semántica.
    (_P + 'pages/vessel_overview_page.dart', 'GestureDetector', 'child: GestureDetector(', 'excludeFromSemantics: true'):
        'borde para cambiar el alto del panel flotante (T-152, D10): GestureDetector con excludeFromSemantics, '
        'sin componente Material',
    (_P + 'widgets/puente_del_plano.dart', 'GestureDetector', 'child: GestureDetector(', 'excludeFromSemantics: true'):
        'borde para cambiar el alto del panel del buque (T-152, D10): GestureDetector con excludeFromSemantics, '
        'sin componente Material',
}
M3_OBSERVACIONES = {
    (_P + 'widgets/voyage_summary_card.dart', 'InkWell', 'child: InkWell(', None):
        'dentro de Material(color: scheme.errorContainer)',
    (_P + 'pages/stowage_alerts_page.dart', 'InkWell', 'child: InkWell(', None):
        'dentro de Card(color: Color.alphaBlend(colors.primary…, colors.surface)): mezcla de colores del esquema',
}
M3_RESUELTOS = {
    (_P + 'widgets/containers_list_view.dart', 'InkWell', 'child: InkWell(', None): (
        'sí', 'typeColor y statusColor salen de _getTypeColor y _getStatusColor con colorScheme; borde outlineVariant'),
    (_P + 'widgets/container_search_delegate.dart', 'ListTile', 'return ListTile(', None): (
        'sí', 'leading: _buildLeadingIcon usa errorContainer, primaryContainer, secondaryContainer y '
              'surfaceContainerHighest del esquema, con sus colores on*: los mismos de las celdas y la leyenda '
              'del plano (T-112); el resaltado usa tertiaryContainer y onTertiaryContainer'),
}

# Claves por línea de T-98 que ya no tienen control en el árbol. No se pueden
# reanclar porque lo que decidían no existe; quedan escritas para que la baja
# no sea en silencio.
M3_RETIRADAS = (
    ('rejilla', 'bay_plan_view.dart (_ReservedCell, _ContainerCell) y loading_controls.dart (LoadingCell)',
     'las celdas de esas vistas ya no llevan controles de gesto: el rediseño de T-114 las dibuja (BsCelda) y el '
     'arrastre vive en los tres widgets de PlanDragCell'),
    ('no interactivo', 'vessel_overview_page.dart (tres ListTile dentro de PopupMenuItem)',
     'el menú «Más» ya no usa PopupMenuItem: es la hoja _HojaMas, y sus ListTile responden al toque'),
    ('observación', 'plan_drag_confirmation.dart (dentro de Material(color: colorScheme.surfaceContainerLow))',
     'el zoom salió de plan_drag_confirmation.dart (widgets/zoom_del_plano.dart) y ya no hay control dentro de '
     'ese Material'),
    ('resuelto', 'bay_plan_view.dart (color recibido del llamador)',
     'la celda ya no tiene InkWell; sus widgets de gesto son los tres de PlanDragCell, excluidos como rejilla'),
)

M3.PANTALLAS['S20'] = 'Administrar cuentas (AccountAdminPage)'
# T-152 (D9): archivos sin pantalla, asignados según dónde se ven.
PANTALLA_DE = {
    _P + 'pages/account_admin_page.dart': 'S20',
    (_DISENO + 'componentes/bs_selector_de_modo.dart'): 'S02',
    _P + 'widgets/port_colors_section.dart': 'S07',
    _P + 'widgets/franjas_del_plano.dart': 'S02',
    _P + 'widgets/filtros_de_la_lista.dart': 'S01',
    _P + 'widgets/avisos_del_viaje.dart': 'S01+S02',
    _P + 'widgets/dialogo_agregar_plan.dart': 'S01',
    (_DISENO + 'componentes/bs_barra_de_magnitud.dart'): 'S03',
    (_DISENO + 'componentes/bs_buque_en_corte.dart'): 'S03',
    (_DISENO + 'componentes/bs_distintivo_de_rol.dart'): 'S01',
    _P + 'widgets/puente_del_plano.dart': 'S02',
}
# Lo que un archivo muestra en otra pantalla: la extensión de una declaración
# (desde la línea de la marca hasta la llave que cierra en la primera columna).
PANTALLA_EN = [
    (_P + 'pages/departure_baplie_page.dart', 'class DepartureBaplieButton', 'S01'),
    (_P + 'widgets/hatch_operation_controls.dart', 'Future<bool?> confirmClosedHatch(', 'S02'),
    (_P + 'widgets/sync_status_chip.dart', 'class SyncAppBarButton', 'S01'),
    (_P + 'pages/change_requests_page.dart', 'class ChangeRequestsButton', 'S02'),
]
# Controles que el framework construye sin un constructor propio en lib/:
# (pantalla, control, archivo, fragmento de la línea donde aparece).
IMPLICITOS = [
    ('S05', 'BackButton de AppBar', _P + 'pages/recent_voyages_page.dart', "appBar: AppBar(title: const Text('Viajes recientes')"),
    ('S06', 'BackButton de AppBar', _P + 'pages/vessel_profiles_page.dart', "appBar: AppBar(title: const Text('Perfiles guardados')"),
    ('S07', 'BackButton de AppBar', _P + 'pages/parameters_page.dart', "appBar: AppBar(title: const Text('Parámetros')"),
    ('S08', 'BackButton de AppBar', _P + 'pages/privacy_policy_page.dart', 'appBar: AppBar('),
    ('S10', 'BackButton de AppBar', _P + 'pages/hatch_covers_page.dart', "appBar: AppBar(title: const Text('Tapas de escotilla')"),
    ('S11', 'BackButton de AppBar', _P + 'pages/stowage_alerts_page.dart', "appBar: AppBar(title: const Text('Alertas de estiba')"),
    ('S12', 'BackButton de AppBar', _P + 'pages/export_list_import_page.dart', "appBar: AppBar(title: const Text('Listado de la agencia')"),
    ('S13', 'BackButton de AppBar', _P + 'pages/departure_baplie_page.dart', "appBar: AppBar(title: const Text('BAPLIE de salida')"),
    ('S14', 'BackButton de AppBar', _P + 'pages/voyage_comparison_page.dart', "appBar: AppBar(title: const Text('Comparar BAPLIE')"),
    ('S15', 'BackButton de AppBar', _P + 'pages/discharge_sequence_page.dart', "appBar: AppBar(title: const Text('Orden de descarga')"),
    ('S16', 'BackButton de AppBar', _P + 'pages/operation_progress_page.dart', 'appBar: AppBar(title: const FittedBox('),
    ('S17', 'BackButton de AppBar', _P + 'widgets/hatch_operation_controls.dart', "appBar: AppBar(title: const Text('Tapas en la operación')"),
    ('S18', 'BackButton de AppBar (bandeja y formulario)', _P + 'pages/change_requests_page.dart', 'appBar: AppBar('),
    ('S19', 'BackButton de AppBar', _P + 'pages/cloud_page.dart', "appBar: AppBar(title: const Text('Nube y cuenta')"),
    ('S04', 'Campo de búsqueda de SearchDelegate (tema de appBarTheme con colorScheme)',
     _P + 'widgets/container_search_delegate.dart', 'appBarTheme: AppBarTheme('),
    ('S02', 'Selector de fecha de showDatePicker (botones y calendario del framework)',
     _P + 'widgets/loading_controls.dart', 'showDatePicker('),
]
# El sistema de diseño de T-114 (componentes, tema y vistas previas) todavía no
# está en una pantalla.
for _rel in ('lib/core/design/bs_tema.dart', 'lib/core/design/vistas_previas.dart',
             'lib/core/design/bs_iconos.dart', 'lib/core/design/bs_iconos_catalogo.dart',
             'lib/core/design/bs_ilustraciones.dart', 'lib/core/design/vistas_previas_iconos.dart',
             'lib/core/design/componentes/bs_ilustracion.dart',
             'lib/core/design/componentes/bs_travesia.dart',
             'lib/core/design/componentes/bs_banda.dart',
             'lib/core/design/componentes/bs_barra_de_operacion.dart',
             'lib/core/design/componentes/bs_cartela.dart',
             'lib/core/design/componentes/bs_celda.dart',
             'lib/core/design/componentes/bs_cifra.dart',
             'lib/core/design/componentes/bs_hoja_de_detalle.dart',
             'lib/core/design/componentes/bs_numero_de_contenedor.dart',
             'lib/core/design/componentes/bs_tira_de_bahias.dart',
             'lib/core/design/componentes/bs_anillo_avance.dart',
             'lib/core/design/componentes/bs_banda_muelle.dart',
             'lib/core/design/componentes/bs_casco_bodega.dart',
             'lib/core/design/componentes/bs_fondo_de_plano.dart',
             'lib/core/design/componentes/bs_marca.dart',
             'lib/core/design/componentes/bs_panel_en_vivo.dart',
             'lib/core/design/componentes/bs_silueta_buque.dart',
             'lib/core/design/componentes/bs_tarjeta_cifra.dart'):
    PANTALLA_DE[_rel] = 'T114'
# El inicio nuevo es parte de S01; lo que vive dentro del plano por bahía, S02.
for _rel in ('widgets/inicio_view.dart', 'providers/voyage_ui_state.dart', 'widgets/navegacion_del_viaje.dart'):
    PANTALLA_DE[_P + _rel] = 'S01'
for _rel in ('widgets/detalle_contenedor.dart', 'widgets/cifras_del_viaje.dart',
             'widgets/en_vivo_del_viaje.dart', 'widgets/silueta_del_viaje.dart',
             'providers/plano_providers.dart', 'widgets/zoom_del_plano.dart'):
    PANTALLA_DE[_P + _rel] = 'S02'
del _rel


# ---------------------------------------------------------------------------
def preparar(root, antes):
    """Rehace con anclas por texto las tablas de T-98. Devuelve (vivas, muertas)."""
    anclas, omision = anclas_de_t98(antes)
    for (rel, texto), (rel_hoy, texto_hoy, motivo) in REANCLADAS.items():
        if (rel, texto) not in anclas:
            raise SystemExit(f'REANCLADAS apunta a un ancla que no sale de la referencia: {rel} · {texto}')
        decision = anclas.pop((rel, texto))
        if rel_hoy is not None:
            anclas[(rel_hoy, texto_hoy)] = decision
    anclas.update(ANCLAS)
    omision.update(POR_ARCHIVO)
    usadas = resolver_idioma(root, anclas, omision)
    muertas = set(anclas) - usadas

    rel, texto = CORRECCION
    I.CORRECCIONES = {(rel, c.linea): NV('NV-MEDICION', 'texto que solo se mide (TextPainter) para calcular el '
                                                        'alto de una línea')
                      for c in cadenas_de(root, rel) if c.texto == texto}
    if not I.CORRECCIONES:
        muertas.add((rel, f'corrección · {texto}'))
    # T-114 (10.19): en el archivo generado de las ilustraciones solo se lee la
    # descripción de cada dibujo, que se localiza por su rótulo.
    rel = _DISENO + 'bs_ilustraciones.dart'
    for n, linea in enumerate(L.leer(root / rel).splitlines(), 1):
        if linea.lstrip().startswith("descripcion: '"):
            I.POR_ARCHIVO.setdefault(rel, {})[n] = DESCRIPCION_ILUSTRACION
    # T-112 quitó de la pantalla los cuatro valores interpolados en inglés.
    I.INTERPOLA_INGLES = {}
    I.VOCABULARIO.update(T112_VOCABULARIO)
    I.FRAMEWORK = [(ES_FLUTTER[f'F{k:02d}'],) + fila[1:] for k, fila in enumerate(I.FRAMEWORK, 1)]

    # T-152 (D12): los mensajes que ya no existen se declaran en la tabla con
    # r(); se saltan y se anotan en el resumen, para que los identificadores
    # de T-112 (M001…M218) no se corran. Lo nuevo desde T-117 va después.
    MSG.M = [x for x in N.M if not x.get('retirado')]
    MSG.ENVOLTURAS = N.ENVOLTURAS
    return len(usadas), muertas


def retirados():
    """(identificador, motivo) de los mensajes que la tabla declara retirados."""
    return [(f'M{k:03d}', x['texto']) for k, x in enumerate(N.M, 1) if x.get('retirado')]


def tabla(cabeceras, filas, alinear=None):
    alinear = alinear or ['---'] * len(cabeceras)
    out = ['| ' + ' | '.join(cabeceras) + ' |', '|' + '|'.join(alinear) + '|']
    out += ['| ' + ' | '.join(C.md(c) for c in fila) + ' |' for fila in filas]
    return out


def tablas_md(ri, idioma, m3, msgs, metr):
    vis = [f for f in idioma if f['visible'] == 'sí']
    o = ['<!-- Generado por tool/t112_censos.py; no editar a mano. -->', '']
    o += ['## Tabla T1 · Idioma: visibles por canal e idioma', '']
    canales = ['pantalla', 'accesibilidad', 'sistema', 'pdf', 'archivo']
    cats = ['español', 'sin idioma (siglas, nombres o unidades)', 'mixta', 'otro idioma']
    filas = []
    for canal in canales:
        c = collections.Counter(f['idioma'] for f in vis if f['canal'] == canal)
        filas.append([canal] + [str(c.get(k, 0)) for k in cats] + [str(sum(c.values()))])
    total = collections.Counter(f['idioma'] for f in vis)
    filas.append(['**Total**'] + [f'**{total.get(k, 0)}**' for k in cats] + [f'**{len(vis)}**'])
    o += tabla(['Canal'] + cats + ['Total'], filas, ['---'] + ['---:'] * 5) + ['']

    o += ['## Tabla T2 · Idioma: la métrica de T-98, repetida', '',
          'Las dos lecturas de T-98: (a) español / (español + inglés o mixto); (b) (español + sin idioma) / '
          'visibles. Los 20 textos de Flutter ya salen en español y suman como español.', '']
    interfaz = [f for f in vis if f['canal'] in ('pantalla', 'accesibilidad', 'sistema')]
    filas = []
    for nombre, grupo, flutter in (('Interfaz (pantalla, accesibilidad y diálogos del sistema)', interfaz, 0),
                                   ('Interfaz, con los textos de Flutter', interfaz, len(I.FRAMEWORK)),
                                   ('Todo lo visible, también el PDF y el CSV', vis, 0),
                                   ('Todo lo visible, con los textos de Flutter', vis, len(I.FRAMEWORK))):
        c = collections.Counter(f['idioma'] for f in grupo)
        es, sin = c.get('español', 0) + flutter, c.get('sin idioma (siglas, nombres o unidades)', 0)
        en = c.get('mixta', 0) + c.get('otro idioma', 0)
        a = 100 * es / (es + en) if es + en else 0
        b = 100 * (es + sin) / (es + sin + en) if es + sin + en else 0
        filas.append([nombre, str(es), str(sin), str(en), f'{a:.1f} %', f'{b:.1f} %'])
    o += tabla(['Alcance', 'Español (con Flutter)', 'Sin idioma', 'Inglés o mixto', '(a)', '(b)'], filas,
               ['---', '---:', '---:', '---:', '---:', '---:']) + ['']

    o += ['## Tabla T3 · Idioma: lo visible que no es español', '']
    otras = [f for f in vis if f['idioma'] in ('mixta', 'otro idioma')]
    if otras:
        o += tabla(['Archivo:línea', 'Canal', 'Texto', 'Palabras'],
                   [[f"`{C.corto(f['archivo'])}:{f['linea']}`", f['canal'], f['texto'], f['palabras_no_espanolas']]
                    for f in otras])
    else:
        o += ['Ninguna: las cadenas visibles están en español o no tienen idioma (siglas, nombres, unidades).']
    o += ['']

    o += ['## Tabla T4 · Textos de Flutter, ahora en español', '']
    o += tabla(['#', 'Texto en español', 'Origen en el SDK 3.38.9 (en material_es.arb)', 'Dónde aparece'],
               [[f'F{k:02d}', f[0], f[1], f[3]] for k, f in enumerate(I.FRAMEWORK, 1)]) + ['']

    o += ['## Tabla T5 · Material 3 por pantalla', '']
    incluidos = [f for f in m3 if f['incluido'] == 'sí']
    filas = []
    for clave, nombre in M3.PANTALLAS.items():
        grupo = [f for f in incluidos if clave in (f['pantalla'] or '').split('+')]
        filas.append([f'{clave} · {nombre}', str(len(grupo)), str(sum(1 for f in grupo if f['material'] == 'sí')),
                      str(sum(1 for f in grupo if (f['color'] or '').startswith('sí'))),
                      str(sum(1 for f in grupo if f['excepcion'] == 'sí'))])
    o += tabla(['Pantalla', 'Controles', 'Material', 'Color del esquema o del tema', 'Excepciones'], filas,
               ['---', '---:', '---:', '---:', '---:'])
    o += ['', f"Denominador: **{len(incluidos)}** controles; excepciones: "
              f"**{sum(1 for f in incluidos if f['excepcion'] == 'sí')}**.", '']

    o += ['## Tabla T6 · Mensajes: métricas', '']
    n = metr['mensajes']
    pct = lambda x: f'{100 * x / n:.1f}' if n else '0'  # noqa: E731
    filas = [['Mensajes distintos', str(n), '', ''],
             ['Dicen la causa (sí)', str(metr['causa'].get('sí', 0)), str(n), pct(metr['causa'].get('sí', 0))],
             ['Dicen la acción (sí)', str(metr['accion'].get('sí', 0)), str(n), pct(metr['accion'].get('sí', 0))],
             ['**Causa y acción explícitas**', f"**{metr['causa_y_accion_estricto']}**", str(n),
              f"**{pct(metr['causa_y_accion_estricto'])}**"],
             [f'Declarados: {N.EN_PANTALLA}', str(metr['declarados_por_clase'].get(N.EN_PANTALLA, 0)), str(n),
              pct(metr['declarados_por_clase'].get(N.EN_PANTALLA, 0))],
             [f'Declarados: {N.DE_ESTADO}', str(metr['declarados_por_clase'].get(N.DE_ESTADO, 0)), str(n),
              pct(metr['declarados_por_clase'].get(N.DE_ESTADO, 0))],
             ['**Cubiertos (explícitas y declarados)**', f"**{metr['cubiertos']}**", str(n),
              f"**{pct(metr['cubiertos'])}**"],
             ['Errores de lectura de un BAPLIE que nombran el segmento', str(metr['parseo_con_segmento']),
              str(metr['parseo_edifact']),
              f"{100 * metr['parseo_con_segmento'] / metr['parseo_edifact']:.1f}" if metr['parseo_edifact'] else '—']]
    o += tabla(['Medida', 'Cantidad', 'De', '%'], filas, ['---', '---:', '---:', '---:']) + ['']

    o += ['## Tabla T7 · Mensajes: inventario', '']
    filas, grupo = [], None
    for f in msgs:
        if f['grupo'] != grupo:
            grupo = f['grupo']
            filas.append(['', f'**{grupo}**', '', '', '', '', '', ''])
        filas.append([f['id'], f"`{f['ubicacion']}`", f['texto'], f['tipo'], f['causa'], f['accion'],
                      f['parseo'], f['segmento']])
    o += tabla(['#', 'Archivo:línea', 'Texto como se ve', 'Tipo', 'Causa', 'Acción', 'Parseo', 'Segmento'], filas)
    o += ['']

    o += ['## Tabla T8 · Mensajes sin causa o sin acción explícitas: los declarados', '']
    incompletos = [f for f in msgs if f['causa'] != 'sí' or f['accion'] != 'sí']
    declarados = [f for f in incompletos if f['declarado']]
    sin_declarar = [f for f in incompletos if not f['declarado']]
    o += ['Los mensajes que no dicen la causa o la acción explícitas están declarados en la tabla (T-152, 10.195), '
          'con su clase y su motivo, como las exclusiones de Material 3. Declararlos no cambia su texto.', '']
    if declarados:
        o += tabla(['#', 'Texto como se ve', 'Causa', 'Acción', 'Declarado como', 'Motivo'],
                   [[f['id'], f['texto'], f['causa'], f['accion'], f['declarado'], f['arreglo']] for f in declarados])
    else:
        o += ['Ninguno: todos los mensajes dicen la causa y la acción explícitas.']
    if sin_declarar:
        o += ['', 'Sin declarar: mientras haya uno aquí, el censo no cierra en verde.', '']
        o += tabla(['#', 'Texto como se ve', 'Causa', 'Acción', 'Qué falta'],
                   [[f['id'], f['texto'], f['causa'], f['accion'], f['arreglo']] for f in sin_declarar])
    o += ['']
    return '\n'.join(o)


def main():
    # Salida UTF-8 digan lo que digan la consola y la zona: la invocación de
    # arriba no necesita -X utf8 (T-152, D8).
    for flujo in (sys.stdout, sys.stderr):
        try:
            flujo.reconfigure(encoding='utf-8')
        except (AttributeError, ValueError):
            pass
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('fuente', type=Path)
    ap.add_argument('salida')
    ap.add_argument('--antes', type=Path, required=True, help='raíz con el lib/ de la referencia: 5406e20 (10.15, O3); '
                        'de ahí se lee el texto completo de cada clave por línea de T-98')
    a = ap.parse_args()
    root = a.fuente.resolve()
    out = C.salida(a.salida)
    vivas, muertas = preparar(root, a.antes.resolve())
    exigir_vivas(muertas, 'idioma')
    exigir_vivas(resolver_material3(root), 'Material 3')
    alc = L.alcanzables(root)

    idioma, cand, lits, anid = C.censo_idioma(root, alc)
    pendientes = [f for f in idioma if f['regla'] == 'PENDIENTE']
    if pendientes:
        C.escribir_csv(out / 'pendientes.csv', pendientes,
                       ['archivo', 'linea', 'texto'])
        por_archivo = collections.Counter(f['archivo'] for f in pendientes)
        for rel, n in sorted(por_archivo.items(), key=lambda kv: -kv[1]):
            print(f'PENDIENTE {n:>4}  {rel}')
        raise SystemExit(f'{len(pendientes)} cadenas sin decisión; la lista quedó en {out / "pendientes.csv"}')
    ri = C.resumen_idioma(idioma)
    m3, codex_total, codex_producto = C.censo_material3(root, alc)
    msgs, env, _ = C.censo_mensajes(root, None)
    # El identificador es la posición en la tabla de tool/t112_mensajes.py, con
    # los retirados en su sitio: así M001…M218 son los de T-112 y no se corren.
    vivos = iter(msgs)
    for k, fila in enumerate(N.M, 1):
        if not fila.get('retirado'):
            next(vivos)['id'] = f'M{k:03d}'
    metr = C.metricas_mensajes(msgs)
    # T-152, Fase 2 bis (10.195): los avisos declarados en la tabla cuentan como
    # cubiertos, como las exclusiones declaradas de Material 3. Los demás
    # mensajes tienen que decir la causa y la acción explícitas.
    declarados = [f for f in msgs if f['declarado']]
    sin_declarar = [f for f in msgs
                    if (f['causa'] != 'sí' or f['accion'] != 'sí') and not f['declarado']]
    metr = {**metr,
            'declarados': len(declarados),
            'declarados_por_clase': dict(collections.Counter(f['declarado'] for f in declarados)),
            'cubiertos': metr['causa_y_accion_estricto'] + len(declarados)}

    # Lo que el censo exige para cerrar en verde (T-152). Los archivos se
    # escriben siempre: el que corre decide con la evidencia en la mano, y el
    # código de salida dice si todo cerró.
    problemas = {
        'cadenas visibles en inglés o mixtas':
            [f"{C.corto(f['archivo'])}:{f['linea']} · {f['texto'][:70]}" for f in idioma
             if f['visible'] == 'sí' and f['idioma'] in ('mixta', 'otro idioma')],
        'controles con color fijo':
            [f"{C.corto(f['archivo'])}:{f['linea']} · {f['control']}" for f in m3
             if f['incluido'] == 'sí' and f['color'].startswith('no')],
        'controles incluidos sin pantalla':
            [f"{f['archivo']}:{f['linea']} · {f['control']}" for f in m3 if f['incluido'] == 'sí' and not f['pantalla']],
        'mensajes sin causa o sin acción explícitas y sin declarar':
            [f"{f['id']} · {f['causa']}/{f['accion']} · {f['texto'][:70]}" for f in sin_declarar],
    }
    fallas = {k: v for k, v in problemas.items() if v}

    C.escribir_csv(out / 'idioma.csv', idioma, ['archivo', 'linea', 'regla', 'visible', 'canal', 'idioma',
                                                'palabras_no_espanolas', 'texto', 'motivo'])
    C.escribir_csv(out / 'framework.csv',
                   [dict(zip(['texto', 'origen_sdk', 'widget', 'donde', 'canal', 'plataformas'], f))
                    for f in I.FRAMEWORK], ['texto', 'origen_sdk', 'widget', 'donde', 'canal', 'plataformas'])
    C.escribir_csv(out / 'material3.csv', m3, ['pantalla', 'archivo', 'linea', 'control', 'origen', 'incluido',
                                               'material', 'color', 'excepcion', 'motivo'])
    C.escribir_csv(out / 'mensajes.csv', msgs, ['id', 'grupo', 'ubicacion', 'texto', 'tipo', 'causa', 'accion',
                                                'parseo', 'segmento', 'declarado', 'arreglo'])
    C.escribir_csv(out / 'envolturas.csv', env, ['archivo', 'lineas', 'motivo'])
    resumen = {
        'idioma': {**ri, 'literales': lits, 'anidados': anid, 'framework_en_espanol': len(I.FRAMEWORK)},
        'material3': {'incluidos': sum(1 for f in m3 if f['incluido'] == 'sí'),
                      'excluidos': sum(1 for f in m3 if f['incluido'] == 'no'),
                      'excepciones': sum(1 for f in m3 if f['excepcion'] == 'sí'),
                      'color_fijo': len(problemas['controles con color fijo']),
                      'color_por_variable_sin_resolver': sum(1 for f in m3 if f['color'].startswith('revisar')),
                      'sin_pantalla': len(problemas['controles incluidos sin pantalla'])},
        'mensajes': {**metr, 'envolturas': len(env), 'retirados': retirados(),
                     'sin_causa_o_accion': [f['id'] for f in msgs if f['causa'] != 'sí' or f['accion'] != 'sí'],
                     'ids_declarados': [f['id'] for f in declarados],
                     'sin_causa_o_accion_sin_declarar': [f['id'] for f in sin_declarar]},
        'anclas': {'idioma_vivas': vivas, 'muertas': 0},
        'en_verde': not fallas,
    }
    (out / 'resumen.json').write_text(json.dumps(resumen, ensure_ascii=False, indent=2), encoding='utf-8')
    (out / 'tablas.md').write_text(tablas_md(ri, idioma, m3, msgs, metr), encoding='utf-8')
    huellas = {n: L.sha256(out / n) for n in ('idioma.csv', 'framework.csv', 'material3.csv', 'mensajes.csv',
                                               'envolturas.csv', 'resumen.json', 'tablas.md')}
    (out / 'huellas.json').write_text(json.dumps(huellas, indent=2), encoding='utf-8')
    print(json.dumps({'idioma': {k: ri[k] for k in ('cadenas', 'visibles', 'visibles_por_idioma')},
                      'material3': resumen['material3'],
                      'mensajes': {k: metr[k] for k in ('mensajes', 'causa_y_accion_estricto', 'declarados',
                                                         'cubiertos', 'parseo_edifact', 'parseo_con_segmento')},
                      'anclas': resumen['anclas'],
                      'en_verde': not fallas,
                      'salida': str(out)}, ensure_ascii=False, indent=1))
    if fallas:
        for k, v in fallas.items():
            print(f'{k}: {len(v)}')
            for linea in v[:60]:
                print('   ', linea)
        raise SystemExit('El censo no cierra en verde: ' + '; '.join(f'{k} ({len(v)})' for k, v in fallas.items()))


if __name__ == '__main__':
    main()
