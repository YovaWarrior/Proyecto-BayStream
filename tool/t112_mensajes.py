"""T-112 · El censo de los mensajes de error (RNF-006), sobre el árbol de hoy.

Los 218 mensajes de tool/t98c_mensajes.py, con el mismo orden y los mismos
identificadores (M001…M218), cada uno con su texto nuevo, el fragmento que lo
ubica en el código y su juicio. El script de T-98 aporta ubicar() y censo():
t112_censos.py reemplaza su tabla por esta antes de correrlo, así que un
fragmento que no aparece detiene el censo.

T-152 (D12) · Lo que entró desde T-117 (T-115, T-130, T-132, T-143, T-144,
T-147, T-149) se agrega después, con identificadores nuevos (M219…), para que
los de T-112 no se corran. Los mensajes que ya no existen se declaran con
r() y el censo los salta.

Juicios: los mismos de T-98 (causa y acción «sí», «impl.» o «no»; segmento
solo en los errores de lectura de un BAPLIE).

T-152, Fase 2 bis (10.195) · Los avisos declarados. Un mensaje que no dice la
causa o la acción explícitas por decisión de producto se declara con
`declarado` (su clase: EN_PANTALLA o DE_ESTADO) y `arreglo` (su motivo). El
censo lo cuenta como cubierto y lo lista con su motivo, como las exclusiones
declaradas de Material 3. Los demás tienen que decirlas.
"""
_P = 'lib/features/vessel/presentation/'
_D = 'lib/features/vessel/domain/'
_DA = 'lib/features/vessel/data/'

F_ERR = _P + 'formatters/vessel_error_message.dart'
F_OVR = _P + 'pages/vessel_overview_page.dart'
F_VPR = _P + 'providers/vessel_providers.dart'
F_SES = _DA + 'repositories/firebase_session_repository.dart'
F_FOS = _DA + 'repositories/firestore_operation_sync.dart'
F_CLD = _P + 'pages/cloud_page.dart'
F_SYN = _P + 'widgets/sync_status_chip.dart'
F_MOV = _D + 'entities/movement.dart'
F_CHG = _D + 'services/change_requests.dart'
F_LOP = _D + 'services/loading_operation.dart'
F_LCK = _D + 'services/load_check.dart'
F_HAT = _D + 'entities/hatch_covers.dart'
F_ELP = _P + 'providers/export_list_providers.dart'
F_ELS = _DA + 'services/export_list_parser_service.dart'
F_ELI = _P + 'pages/export_list_import_page.dart'
F_DBW = _D + 'services/departure_baplie_writer.dart'
F_DBP = _P + 'pages/departure_baplie_page.dart'
F_GEO = _P + 'pages/vessel_geometry_page.dart'
F_RSR = _D + 'services/reefer_socket_ranges.dart'
F_OSD = _D + 'services/operation_state_deriver.dart'
F_CAR = _P + 'widgets/voyage_summary_card.dart'
# T-152 (D12): archivos con mensajes nuevos desde T-117.
F_ADM = _DA + 'repositories/firestore_account_admin_repository.dart'
F_PCM = _DA + 'repositories/firestore_port_colors_repository.dart'
F_ADP = _P + 'pages/account_admin_page.dart'
F_PCS = _P + 'widgets/port_colors_section.dart'
F_ACC = _D + 'entities/authorized_account.dart'
F_PCA = _D + 'entities/port_color_assignments.dart'
F_UNL = _D + 'services/un_locode.dart'
F_OSR = _D + 'services/operation_sources.dart'
F_PAP = _P + 'providers/plan_attach_provider.dart'
F_DAP = _P + 'widgets/dialogo_agregar_plan.dart'
F_REP = _D + 'services/repeated_containers.dart'
F_DBR = _D + 'services/departure_baplie_review.dart'
F_EXC = _D + 'services/export_list_cross_checker.dart'
F_OTX = _P + 'formatters/operation_text.dart'
F_VUI = _P + 'providers/voyage_ui_state.dart'
F_BPS = _DA + 'services/baplie_parser_service.dart'
F_CIE = _P + 'widgets/aviso_del_cierre.dart'
F_DES = _P + 'widgets/aviso_de_la_desactivacion.dart'

INTERNO = ('por un error interno de la aplicación; el detalle técnico quedó en el registro. '
           'Inténtalo de nuevo y, si se repite, reinicia la aplicación.')
ALMACEN = (': falló la lectura o la escritura de los datos guardados en este dispositivo. '
           'Inténtalo de nuevo y, si se repite, reinicia la aplicación.')

# T-152, Fase 2 bis (10.195): las dos clases de aviso declarado.
# - EN_PANTALLA: la acción se lee en la misma pantalla, al lado del aviso
#   (el encabezado de la lista o el propio elemento que lo causa); repetirla en
#   el aviso sería decirlo dos veces.
# - DE_ESTADO: dice lo que pasó o lo que la app hizo; no hay nada que hacer.
EN_PANTALLA = 'aviso con la acción en pantalla'
DE_ESTADO = 'aviso de estado sin acción propio'

M = []


def m(grupo, archivo, fragmento, texto, tipo, causa='sí', accion='sí', arreglo='',
      parseo='no', segmento='—', declarado=''):
    # Un aviso se declara solo si le falta algo y con una clase de las dos; si
    # no, la cuenta de cubiertos lo sumaría dos veces o sería cualquier cosa.
    if declarado and (declarado not in (EN_PANTALLA, DE_ESTADO)
                      or (causa == 'sí' and accion == 'sí')):
        raise SystemExit(f'Declaración inválida ({declarado}): {texto}')
    M.append({'grupo': grupo, 'archivo': archivo, 'fragmento': fragmento,
              'texto': texto, 'tipo': tipo, 'causa': causa, 'accion': accion,
              'parseo': parseo, 'segmento': segmento, 'arreglo': arreglo,
              'declarado': declarado})


def r(motivo):
    """Un mensaje que ya no existe en la app. Ocupa su número para que los
    demás no se corran; t112_censos.py lo salta y lo anota aparte."""
    M.append({'grupo': 'Retirados', 'archivo': None, 'fragmento': None, 'texto': motivo, 'tipo': 'retirado',
              'causa': '—', 'accion': '—', 'parseo': 'no', 'segmento': '—', 'arreglo': '',
              'declarado': '', 'retirado': True})


G = 'Formateador común (vessel_error_message.dart)'
m(G, F_ERR, "'No se pudo completar la operación por un error interno de la aplicación; '",
  'No se pudo {la operación que nombra el llamador|completar la operación} ' + INTERNO, 'falla')
m(G, F_ERR, 'no parece un BAPLIE',
  'Este archivo no parece un BAPLIE: no se reconoce su cabecera UNH/S009. Selecciona una exportación BAPLIE '
  'completa. (También con «Archivo «nombre»: » delante.)', 'falla', parseo='sí', segmento='sí')
m(G, F_ERR, 'no trae el nombre del buque en el segmento TDT',
  'El archivo no trae el nombre del buque en el segmento TDT. Revisa que sea un BAPLIE completo o pide una nueva '
  'exportación.', 'falla', parseo='sí', segmento='sí')
m(G, F_ERR, 'No se pudo interpretar $where del BAPLIE: trae un dato que el',
  'No se pudo interpretar el segmento {segmento} (n.º {n} del archivo) del BAPLIE: trae un dato que el lector no '
  'esperaba. Revisa ese segmento en el archivo o pide una nueva exportación. (Fuera de la carga: «los segmentos '
  'UNH y DTM», «el segmento TDT»…)', 'falla', parseo='sí', segmento='sí')
m(G, F_ERR, 'Hay un perfil con el mismo nombre y no se puede identificar',
  'Hay un perfil con el mismo nombre y no se puede identificar el buque. Confirma su identidad antes de guardar.',
  'rechazo')
m(G, F_ERR, "return 'No se pudo ${operation ?? 'completar la operación'}: falló la '",
  'No se pudo {la operación que nombra el llamador|completar la operación}' + ALMACEN, 'falla')

G = 'Carga del BAPLIE, perfil y viajes (vessel_providers.dart y pantallas)'
# T-117 reemplazó la preferencia de la barra plegable por la del panel lateral.
m(G, _P + 'pages/parameters_page.dart', "'No se guardó la preferencia: falló el almacén local de '",
  'No se guardó la preferencia: falló el almacén local de este equipo. Vale hasta cerrar la app; elígela de nuevo al '
  'volver a abrirla. (corto: «No se guardó la preferencia.»)', 'falla')
m(G, F_OVR, "'exportar ${format.label}'",
  'No se pudo exportar {PDF|CSV|JSON} ' + INTERNO + ' (con el almacén local: «…' + ALMACEN + '»)', 'falla')
m(G, F_VPR, 'No hay un buque nuevo confirmado para usar la plantilla',
  'No hay un buque nuevo confirmado para usar la plantilla. Confirma primero el buque o inicia otra carga.',
  'rechazo')
m(G, F_VPR, 'Ya hay una carga en curso. Termínala o cancélala',
  'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.', 'rechazo')
m(G, F_VPR, 'Hay una operación en curso. Espera a que termine e inténtalo de nuevo.',
  'Hay una operación en curso. Espera a que termine e inténtalo de nuevo.', 'rechazo')
m(G, F_VPR, 'No hay una identidad pendiente.',
  'No hay una identidad pendiente. Carga un BAPLIE para elegir el buque.', 'rechazo')
m(G, F_VPR, 'El perfil no corresponde a este buque.',
  'El perfil no corresponde a este buque. Elige uno de los perfiles propuestos.', 'validación')
m(G, F_VPR, 'No se pueden distinguir estos buques solo por nombre.',
  'No se pueden distinguir estos buques solo por nombre. Pide una exportación con IMO o indicativo en el archivo.',
  'rechazo')
m(G, F_VPR, 'Falta indicar si este BAPLIE es de llegada o de carga: elige una opción.',
  'Falta indicar si este BAPLIE es de llegada o de carga: elige una opción.', 'validación')
m(G, F_VPR, 'La identidad del buque está sin confirmar: confírmala primero.',
  'La identidad del buque está sin confirmar: confírmala primero.', 'validación')
m(G, F_VPR, 'No hay un viaje para confirmar.',
  'No hay un viaje para confirmar. Carga un BAPLIE primero.', 'rechazo')
m(G, F_VPR, 'La geometría deja posiciones del archivo fuera del plano.',
  'La geometría deja posiciones del archivo fuera del plano. Amplía las filas o niveles para incluirlas.',
  'validación')
m(G, F_VPR, 'La edición de parámetros no permite cambiar la identidad del buque.',
  'La edición de parámetros no permite cambiar la identidad del buque. Abre el perfil correcto antes de editar.',
  'rechazo')
m(G, F_VPR, 'La geometría deja posiciones del viaje abierto fuera del plano.',
  'La geometría deja posiciones del viaje abierto fuera del plano. Amplía las filas o niveles para incluirlas.',
  'validación')
m(G, F_VPR, 'El perfil cambió. Vuelve a abrirlo antes de editar.',
  'El perfil cambió. Vuelve a abrirlo antes de editar.', 'rechazo')
m(G, F_VPR, 'El viaje ya no está guardado. Vuelve a cargar su BAPLIE.',
  'El viaje ya no está guardado. Vuelve a cargar su BAPLIE.', 'falla')
m(G, F_VPR, 'Este viaje no tiene una geometría válida guardada.',
  'Este viaje no tiene una geometría válida guardada. Vuelve a cargar el BAPLIE.', 'falla')
m(G, _DA + 'services/baplie_parser_service.dart', "        : 'la cabecera UNH declara $identifier';",
  'Archivo «{nombre}»: Versión BAPLIE no admitida: la cabecera UNH declara {identificador S009}. BayStream lee la '
  'familia 2.x (SMDG20, SMDG21 y SMDG22). [El archivo contiene más de un mensaje.] Pide una exportación '
  'compatible.', 'falla', parseo='sí', segmento='sí')
# T-61: el aviso se ve sobre el plano, también al reabrir desde «Viajes recientes».
m(G, _P + 'widgets/avisos_del_viaje.dart', "texto: 'No se aplicó del perfil vigente: ",
  'No se aplicó del perfil vigente: {parámetros}. Dejaría contenedores de este viaje fuera del plano; se conserva '
  'el valor guardado con el viaje. Revisa el perfil del buque. (corto: «No se aplicó todo el perfil vigente.»)',
  'aviso de datos')
m(G, _P + 'pages/parameters_page.dart', "vesselErrorMessage(error, stack, 'guardar el tema')",
  'No se pudo guardar el tema ' + INTERNO + ' (con el almacén local: «…' + ALMACEN + '»)', 'falla')
m(G, _P + 'pages/parameters_page.dart', "'No se pudo leer el tema guardado: falló la lectura de las preferencias '",
  'No se pudo leer el tema guardado: falló la lectura de las preferencias de este dispositivo; se usa el del '
  'sistema. Elígelo de nuevo.', 'falla')
m(G, 'lib/main.dart', "'Esta versión de BayStream no tiene todas las opciones '",
  'Falta la configuración de Firebase · Esta versión de BayStream no tiene todas las opciones necesarias para '
  'iniciar. Solicita una compilación configurada al responsable.', 'falla')

G = 'Cuenta y nube (Nube y cuenta)'
m(G, F_SES, "'Correo o contraseña incorrectos. Revísalos e inténtalo de nuevo, o usa '",
  'Correo o contraseña incorrectos. Revísalos e inténtalo de nuevo, o usa «Olvidé mi contraseña».', 'rechazo')
m(G, F_SES, "'El correo no es válido: escríbelo completo, como nombre@dominio.'",
  'El correo no es válido: escríbelo completo, como nombre@dominio.', 'validación')
m(G, F_SES, 'Esta cuenta está deshabilitada. Habla con el responsable.',
  'Esta cuenta está deshabilitada. Habla con el responsable.', 'rechazo')
m(G, F_SES, 'Demasiados intentos. Espera un momento.',
  'Demasiados intentos. Espera un momento.', 'rechazo')
m(G, F_SES, "'Sin conexión: iniciar sesión requiere red. Conéctate e inténtalo de nuevo.'",
  'Sin conexión: iniciar sesión requiere red. Conéctate e inténtalo de nuevo.', 'falla')
m(G, F_SES, "'No se pudo iniciar sesión: el servicio de cuentas respondió con un '",
  'No se pudo iniciar sesión: el servicio de cuentas respondió con un error que BayStream no reconoce; el código '
  'quedó en el registro. Inténtalo de nuevo y, si se repite, avisa al responsable.', 'falla')
m(G, F_SES, "'No se pudo iniciar sesión por un error inesperado del servicio '",
  'No se pudo iniciar sesión por un error inesperado del servicio de cuentas; el detalle quedó en el registro. '
  'Inténtalo de nuevo.', 'falla')
m(G, F_SES, "'No se pudo cerrar la sesión por un error del servicio de '",
  'No se pudo cerrar la sesión por un error del servicio de cuentas; el detalle quedó en el registro. Inténtalo de '
  'nuevo.', 'falla')
m(G, F_SES, "'No se pudo enviar el correo de recuperación: el servicio de cuentas '",
  'No se pudo enviar el correo de recuperación: el servicio de cuentas respondió con un error; el código quedó en '
  'el registro. Revisa la conexión y el correo, e inténtalo de nuevo.', 'falla')
m(G, F_CLD, "'Falta el correo: escríbelo para recuperar la contraseña.'",
  'Falta el correo: escríbelo para recuperar la contraseña.', 'validación')
m(G, F_CLD, "'No hay un plano abierto con perfil de buque: abre el plano de la '",
  'No hay un plano abierto con perfil de buque: abre el plano de la escala para publicarla con su perfil.',
  'rechazo')
m(G, F_CLD, "'No se pudieron leer las operaciones abiertas de la nube: puede faltar '",
  'No se pudieron leer las operaciones abiertas de la nube: puede faltar la conexión o el permiso de la cuenta. '
  'Revisa la conexión y la cuenta.', 'falla')
m(G, F_CLD, "'La operación no tiene esa fuente: la oficina no la publicó. Abre otra '",
  'La operación no tiene esa fuente: la oficina no la publicó. Abre otra fuente o pide a la oficina que la '
  'publique.', 'rechazo')
m(G, F_CLD, "const _sourceNotOpened = 'No se abrió la fuente publicada: la lectura terminó sin '",
  'No se abrió la fuente publicada: la lectura terminó sin el viaje ni un motivo. Inténtalo de nuevo y, si se '
  'repite, avisa al responsable.', 'falla')
m(G, F_FOS, "'Publicar y cerrar exige sesión: inicia sesión con una cuenta de oficina.'",
  'Publicar y cerrar exige sesión: inicia sesión con una cuenta de oficina.', 'rechazo')
m(G, F_FOS, "message: 'Solo una cuenta de oficina autorizada publica y cierra '",
  'Solo una cuenta de oficina autorizada publica y cierra operaciones: inicia sesión con una o pide al responsable '
  'que autorice la tuya.', 'rechazo')
m(G, F_FOS, "'Sin respuesta de la nube. Publicar requiere conexión: '",
  'Sin respuesta de la nube. Publicar requiere conexión: revisa la red e inténtalo de nuevo.', 'falla')
m(G, F_FOS, "'La nube no aceptó la publicación: revisa que la cuenta sea de oficina '",
  'La nube no aceptó la publicación: revisa que la cuenta sea de oficina y esté activa.', 'rechazo')
m(G, F_FOS, "'unavailable' => 'Sin conexión con la nube: publicar o cerrar requiere '",
  'Sin conexión con la nube: publicar o cerrar requiere red. Conéctate e inténtalo de nuevo.', 'falla')
m(G, F_FOS, "return 'La nube devolvió un error que BayStream no reconoce; el código '",
  'La nube devolvió un error que BayStream no reconoce; el código técnico quedó en el registro. Inténtalo de nuevo '
  'y, si se repite, avisa al responsable.', 'falla')
m(G, F_FOS, "message: 'La operación ya no está en la nube: se retiró después de '",
  'La operación ya no está en la nube: se retiró después de publicarse. Publícala de nuevo antes de importar el '
  'listado|antes de agregar el plan. (T-127 y T-130: dos sitios)', 'falla')
m(G, F_FOS, "message: 'La fuente «${_sourceName(kind)}» llegó incompleta o '",
  'La fuente «{plano de llegada|plan de carga|listado de la agencia}» llegó incompleta o distinta de la publicada. '
  'No se guardó nada: vuelve a intentarlo.', 'falla')
m(G, F_FOS, "'Tu cuenta no puede leer esta operación: revisa que esté autorizada.'",
  'Tu cuenta no puede leer esta operación: revisa que esté autorizada.', 'rechazo')
m(G, F_FOS, ": 'Sin conexión con la nube: unirse requiere red. Conéctate e '",
  'Sin conexión con la nube: unirse requiere red. Conéctate e inténtalo de nuevo.', 'falla')
m(G, F_FOS, "message: 'Sin respuesta de la nube: unirse requiere red. Revisa la red e '",
  'Sin respuesta de la nube: unirse requiere red. Revisa la red e inténtalo de nuevo.', 'falla')
m(G, F_FOS, "message: 'No se encontró la operación para cerrarla en este dispositivo '",
  'No se encontró la operación para cerrarla en este dispositivo o en la nube. Vuelve a abrir «Nube y cuenta» e '
  'inténtalo de nuevo.', 'falla')
m(G, F_FOS, "message: 'Sin respuesta de la nube: cerrar requiere red. Revisa la red e '",
  'Sin respuesta de la nube: cerrar requiere red. Revisa la red e inténtalo de nuevo.', 'falla')
m(G, _DA + 'repositories/local_only_operation_sync.dart',
  "'en un solo dispositivo. Para sincronizar, pide al responsable una '",
  'Esta compilación no tiene la nube configurada: la app trabaja en un solo dispositivo. Para sincronizar, pide al '
  'responsable una compilación con la nube.', 'rechazo')
# T-130: la búsqueda de la oficina decide por tipo (PlanAttachment) y el
# texto de «ya está» lo escribe replaceMessage.
m(G, _D + 'services/operation_sources.dart', "static String replaceMessage(OperationSourceKind kind, String fileName) =>",
  'La operación publicada de esta escala ya tiene el {plano de llegada|plan de carga} («{archivo}») y los BAPLIE de '
  'una operación publicada no cambian. Si este archivo lo corrige, cierra la operación y publica una nueva con los '
  'planos correctos; si es otra escala o viaje, cámbialo en «Parámetros del buque». (T-130; también en la banda del '
  'previo)', 'rechazo')

G = 'Estado de envío con error (sync_status_chip.dart: barra, Bay Plan, Avance, Solicitudes)'
m(G, F_SYN, "'Sesión vencida: inicia sesión para enviar ${status.pending}'",
  'Sesión vencida: inicia sesión para enviar {n}', 'estado de error')
m(G, F_SYN, "' · pide al responsable que la autorice',",
  'Tu cuenta no está autorizada · {n} espera(n) · pide al responsable que la autorice', 'estado de error')
m(G, F_SYN, "SyncState.unconfirmed => 'Sesión sin confirmar desde las '",
  'Sesión sin confirmar desde las {hh:mm} · inicia sesión de nuevo', 'estado de error')
m(G, F_SYN, "'1 rechazado por la nube, fuera del plan: regístralo de nuevo si hace falta'",
  '{n} rechazado(s) por la nube, fuera del plan: regístralo(s) de nuevo si hace(n) falta', 'estado de error')

G = 'Registro de movimientos (bitácora y validación del borrador)'
m(G, _DA + 'repositories/movement_log_repository_impl.dart',
  "message: 'No se pudo usar la bitácora local de este dispositivo: falló su '",
  'No se pudo usar la bitácora local de este dispositivo: falló su lectura o su escritura y el movimiento no se '
  'registró. Inténtalo de nuevo y, si se repite, reinicia la aplicación.', 'falla')
m(G, F_MOV, "'Este tipo de movimiento no admite corrección: deshazlo y regístralo de nuevo.'",
  'Este tipo de movimiento no admite corrección: deshazlo y regístralo de nuevo.', 'validación')
m(G, F_MOV, "'Falta el número de contenedor: escríbelo.'",
  'Falta el número de contenedor: escríbelo.', 'validación')
m(G, F_MOV, "'La posición debe tener 6 o 7 cifras (BBBRRTT): corrígela.'",
  'La posición debe tener 6 o 7 cifras (BBBRRTT): corrígela.', 'validación')
m(G, F_MOV, "'Falta la celda reservada: elige una.'", 'Falta la celda reservada: elige una.', 'validación')
m(G, F_MOV, "'Falta el número del vacío: indícalo.'", 'Falta el número del vacío: indícalo.', 'validación')
m(G, F_MOV, "'Tara fuera de rango: debe ser mayor que 0 y menor que 15 000 kg. '",
  'Tara fuera de rango: debe ser mayor que 0 y menor que 15 000 kg. Corrígela.', 'validación')
m(G, F_MOV, "'Falta el movimiento a anular: vuelve a elegirlo en el detalle de la celda.'",
  'Falta el movimiento a anular: vuelve a elegirlo en el detalle de la celda.', 'validación')
m(G, F_MOV, "'Anular exige un motivo: escríbelo.'", 'Anular exige un motivo: escríbelo.', 'validación')
m(G, F_MOV, "'Falta el contenedor o la reserva a cancelar: vuelve a elegirlo en el plano.'",
  'Falta el contenedor o la reserva a cancelar: vuelve a elegirlo en el plano.', 'validación')
m(G, F_MOV, "'Cancelar exige un motivo de hasta 300 caracteres: escríbelo.'",
  'Cancelar exige un motivo de hasta 300 caracteres: escríbelo.', 'validación')
m(G, F_MOV, "'El cambio llegó mal armado: sus objetos van en la lista, no aparte. '",
  'El cambio llegó mal armado: sus objetos van en la lista, no aparte. Vuelve a abrir el formulario y repite el '
  'cambio.', 'validación')
m(G, F_MOV, "'Falta el motivo: escribe uno de hasta 300 caracteres.'",
  'Falta el motivo: escribe uno de hasta 300 caracteres.', 'validación')
m(G, F_MOV, "'Falta la solicitud que se rechaza: vuelve a abrirla desde la bandeja.'",
  'Falta la solicitud que se rechaza: vuelve a abrirla desde la bandeja.', 'validación')
m(G, F_MOV, "'Falta la tapa o la acción: indica una tapa y si se quita o se repone.'",
  'Falta la tapa o la acción: indica una tapa y si se quita o se repone.', 'validación')

G = 'Cambios del plan (arrastre, solicitudes, oficina)'
m(G, F_CHG, "static const signInToMove = 'Mover exige una cuenta autorizada: inicia sesión '",
  'Mover exige una cuenta autorizada: inicia sesión o pide al responsable que autorice la tuya. (También al '
  'mantener pulsada una celda sin sesión.)', 'rechazo')
m(G, (F_CHG, F_MOV), "Los cambios de la solicitud no son válidos: indica de uno a cuatro, '",
  'Los cambios de la solicitud no son válidos: indica de uno a cuatro, sin repetir objetos ni destinos.',
  'validación')
m(G, F_CHG, "'Solo se mueve un objeto pendiente del plan de carga: este ya se '",
  'Solo se mueve un objeto pendiente del plan de carga: este ya se cargó o se canceló. Elige uno pendiente.',
  'rechazo')
m(G, F_CHG, "'Las reservas del intercambio deben ser del mismo grupo (tipo, POD '",
  'Las reservas del intercambio deben ser del mismo grupo (tipo, POD y línea): elige reservas iguales.',
  'validación')
m(G, F_CHG, "'Solo se cancela un objeto pendiente del plan de carga: este ya se '",
  'Solo se cancela un objeto pendiente del plan de carga: este ya se cargó o ya está cancelado. Si se cargó, '
  'deshaz antes la carga.', 'rechazo')
m(G, F_CHG, "throw StateError('El cambio de oficina ya no está vigente: vuelve a abrir '",
  'El cambio de oficina ya no está vigente: vuelve a abrir el detalle para ver el estado actual.', 'rechazo')
m(G, F_CHG, "'Deshacer exige un motivo de hasta 300 caracteres: escríbelo.'",
  'Deshacer exige un motivo de hasta 300 caracteres: escríbelo.', 'validación')
m(G, F_CHG, "? 'Solo una cuenta de muelle autorizada puede pedir cambios: inicia '",
  'Solo una cuenta de muelle autorizada puede pedir cambios: inicia sesión con una.', 'rechazo')
m(G, F_CHG, ": 'Solo una cuenta de oficina autorizada puede decidir: inicia sesión '",
  'Solo una cuenta de oficina autorizada puede decidir: inicia sesión con una.', 'rechazo')
m(G, F_CHG, "static const operationNotOpen = 'La operación debe estar publicada y abierta: '",
  'La operación debe estar publicada y abierta: la oficina la publica desde «Nube y cuenta»; si ya se cerró, no '
  'admite cambios. (También en el arrastre.)', 'rechazo')
m(G, F_CHG, "return 'Los cambios no son válidos: indica de uno a cuatro.';",
  'Los cambios no son válidos: indica de uno a cuatro.', 'validación')
m(G, F_CHG, "no está en el plan de carga: '",
  '{Objeto} no está en el plan de carga: revisa el OR o el número.', 'validación')
m(G, F_CHG, "cambió; revisa la solicitud.'",
  'El origen de {objeto} cambió; revisa la solicitud.', 'validación')
m(G, F_CHG, "no existe en la geometría del buque: elige una '",
  'La celda {BBBRRTT} no existe en la geometría del buque: elige una celda del plano.', 'validación')
m(G, F_CHG, "'${coordinate.bay}: un 20 va en bahía impar y un 40 en par. Elige una '",
  '{Objeto} no cabe en la bahía {n}: un 20 va en bahía impar y un 40 en par. Elige una bahía de su tamaño.',
  'validación')
m(G, F_CHG, "'Es carga de paso: no se descarga aquí. Elige otra celda.',",
  '{destino} choca con {objeto} en {posición}[: un 40 ocupa las dos mitades de la celda.] Es carga de paso: no se '
  'descarga aquí. Elige otra celda.', 'validación')
m(G, F_CHG, "'La celda está ocupada a bordo; marca primero su descarga.'",
  '{destino} choca con {objeto} en {posición}[…] La celda está ocupada a bordo; marca primero su descarga.',
  'validación')
m(G, F_CHG, "'La celda está prevista para otro objeto; inclúyelo en el intercambio.'",
  '{destino} choca con {objeto} en {posición}[…] La celda está prevista para otro objeto; inclúyelo en el '
  'intercambio.', 'validación')
m(G, F_CHG, "'Un 20 y un 40 no se intercambian: elige otra celda del mismo tamaño.'",
  '{destino} choca con {objeto} en {posición}[…] Un 20 y un 40 no se intercambian: elige otra celda del mismo '
  'tamaño.', 'validación')
m(G, F_CHG, "' ${then ?? 'Elige otra celda.'}';",
  '{destino} choca con {objeto} en {posición}[: un 40 ocupa las dos mitades de la celda.] Elige otra celda. (sin '
  'regla que agregar)', 'validación')
m(G, F_CHG, "throw StateError('La solicitud ya no está pendiente: ya se decidió o se '",
  'La solicitud ya no está pendiente: ya se decidió o se anuló. Vuelve a la bandeja para ver su estado.', 'rechazo')
m(G, _P + 'widgets/plan_drag_confirmation.dart', "'El arrastre solo mueve dentro de la bahía: para otra bahía utiliza '",
  'El arrastre solo mueve dentro de la bahía: para otra bahía utiliza el formulario.', 'rechazo')
m(G, F_ERR, "const operationUnavailable = 'La operación todavía no se cargó o cambió '",
  'La operación todavía no se cargó o cambió mientras tanto: espera un momento e inténtalo de nuevo. (Arrastre, '
  'acciones de oficina y solicitudes.)', 'falla')

G = 'Registro de carga (diálogo Confirmar carga y revisión)'
m(G, F_LOP, "throw StateError('La escala no tiene operación guardada: vuelve a abrir el '",
  'La escala no tiene operación guardada: vuelve a abrir el plan de carga y confirma la escala.', 'rechazo')
m(G, F_LOP, "throw StateError('El OR ya no está en el listado de la agencia: importa de '",
  'El OR ya no está en el listado de la agencia: importa de nuevo el listado.', 'rechazo')
m(G, F_LOP, "'La corrección exige un movimiento vigente y un motivo: elige la carga '",
  'La corrección exige un movimiento vigente y un motivo: elige la carga vigente y escribe el motivo.',
  'validación')
m(G, (F_LOP, F_LCK, _P + 'widgets/office_plan_controls.dart'),
  "'Cancelado por la oficina. Debe deshacer la cancelación antes de cargar.'",
  'Cancelado por la oficina. Debe deshacer la cancelación antes de cargar.', 'rechazo')
m(G, F_LOP, "throw StateError('El contenedor ya está operado: para cambiarlo, abre su '",
  'El contenedor ya está operado: para cambiarlo, abre su detalle y usa Corregir o Deshacer carga.', 'rechazo')
m(G, F_LOP, "throw StateError('Un vacío se asigna a una celda reservada del plan: '",
  'Un vacío se asigna a una celda reservada del plan: elige una celda reservada.', 'validación')
m(G, F_LOP, "throw StateError('La reserva está cancelada: elige otra o pide a la '",
  'La reserva está cancelada: elige otra o pide a la oficina que deshaga la cancelación.', 'rechazo')
m(G, F_LOP, "que baja aquí: '",
  'La celda la ocupa {contenedor}, que baja aquí: marca primero su descarga.', 'validación')
m(G, F_LOP, "throw StateError('Esta carga se registra solo con un motivo escrito: '",
  'Esta carga se registra solo con un motivo escrito: escribe el motivo para registrarla.', 'validación')
m(G, F_LCK, "'La posición «$position» no tiene la forma BBB-RR-TT: escríbela así, '",
  '[No se registra:] La posición «{posición}» no tiene la forma BBB-RR-TT: escríbela así, por ejemplo 012-04-82.',
  'validación')
m(G, F_LCK, "'Elige una celda de su tamaño.'));",
  'No se registra: Un contenedor de {n} pies ({tipo}) no cabe en {celda}: la bahía {b} es {impar, de 20|par, de 40} '
  'pies. Elige una celda de su tamaño.', 'validación')
m(G, F_LCK, "'Para cargarlo ahí, escribe el motivo; si no, usa la celda planificada.'));",
  'Pide motivo: OR {n} está planificado en {celda}; en {celda} quedará «fuera de plan»[, y {celda} es la celda de '
  '{objeto}]. Para cargarlo ahí, escribe el motivo; si no, usa la celda planificada.', 'aviso de datos')
m(G, F_LCK, "'Para cargarlo ahí, escribe el motivo; si no, elige una reserva de su grupo.'));",
  'Pide motivo: La reserva {celda} es de otro grupo ({diferencias}); el OR {n} es {tipo} · {POD} · {línea}. Para '
  'cargarlo ahí, escribe el motivo; si no, elige una reserva de su grupo.', 'aviso de datos')
m(G, F_LCK, "'el motivo; si no, elige otra celda.'));",
  'Pide motivo: {celda} la ocupa {objeto}, que no baja en {escala}: la celda está ocupada. Para cargarlo ahí, '
  'escribe el motivo; si no, elige otra celda.', 'aviso de datos')
m(G, F_LCK, "'registrar. Elige una celda de una bahía del buque.';",
  'No se registra: La bahía {b} no existe en este buque: {celda} no se puede registrar. Elige una celda de una '
  'bahía del buque.', 'validación')
m(G, F_LCK, "'nivel ${c.tierPadded}). Revisa la celda o amplía la geometría en '",
  'No se registra: {celda} no existe en la geometría del buque (fila {f}, nivel {n}). Revisa la celda o amplía la '
  'geometría en Parámetros del buque.', 'validación')
m(G, F_LCK, "'${stack.message} Para cargarlo ahí, escribe el motivo; si no, elige otra pila.'));",
  'Pide motivo: {Pila de cubierta|bodega} {bahía}, fila {f}: quedaría en {x} t y el límite del perfil es {y} t[; '
  '{n} contenedores de la pila no traen peso, el peso real es mayor]. Para cargarlo ahí, escribe el motivo; si no, '
  'elige otra pila.', 'aviso de datos')
r('T-122 (H4, 10.51): en el muelle, un lleno del plan sin fila en el listado ya se carga por su número de '
  'contenedor, así que el aviso dejó de existir. Los que sí esperan el listado (vacíos y sin estado) dicen por qué.')
m(G, _P + 'widgets/loading_controls.dart', "throw StateError('Hora no válida: escríbela como HH:mm (00:00 a 23:59).');",
  'Hora no válida: escríbela como HH:mm (00:00 a 23:59).', 'validación')

G = 'Descarga y tapas'
m(G, _P + 'widgets/resumen_del_modo.dart', "'Esta escala todavía no tiene operación guardada: vuelve a '",
  'Esta escala no tiene operación guardada: vuelve a abrir el BAPLIE de llegada y confirma la escala para registrar. '
  '(T-117: en la ficha «revisar» del resumen del modo descarga)', 'rechazo')
m(G, F_HAT, "'Una bahía sin bodega no puede declarar tapas: déjala «Sin declarar».'",
  'Una bahía sin bodega no puede declarar tapas: déjala «Sin declarar».', 'validación')
m(G, F_HAT, "'Una bodega abierta no lleva tapas: quita las filas de tapa.'",
  'Una bodega abierta no lleva tapas: quita las filas de tapa.', 'validación')
m(G, F_HAT, "'Falta la tapa automática o hay más de una: declara exactamente una.'",
  'Falta la tapa automática o hay más de una: declara exactamente una.', 'validación')
m(G, F_HAT, "'Faltan las tapas de grúa o hay más de tres: declara de una a tres.'",
  'Faltan las tapas de grúa o hay más de tres: declara de una a tres.', 'validación')
m(G, F_HAT, "necesita al menos una fila: escribe sus filas.'",
  'La tapa {n} necesita al menos una fila: escribe sus filas.', 'validación')
m(G, F_HAT, "'no pertenece a la geometría de bodega de esta bahía. Usa filas de '",
  'La fila {nn} de la tapa {n} no pertenece a la geometría de bodega de esta bahía. Usa filas de esa geometría.',
  'validación')
m(G, F_HAT, "se solapa entre tapas: '",
  'La fila {nn} se solapa entre tapas: déjala en una sola.', 'validación')
m(G, _P + 'pages/hatch_covers_page.dart', "las filas no tienen el formato esperado; escribe filas '",
  'Tapa {n}: las filas no tienen el formato esperado; escribe filas de uno o dos dígitos separadas por coma.',
  'validación')
m(G, _P + 'pages/hatch_covers_page.dart', "hay una fila repetida; quítala.'",
  'Tapa {n}: hay una fila repetida; quítala.', 'validación')

G = 'Listado de la agencia'
m(G, F_ELP, "error: 'El archivo está vacío o no se pudo leer: vuelve a elegir el '",
  'El archivo está vacío o no se pudo leer: vuelve a elegir el Excel (.xlsx) de la agencia.', 'falla')
m(G, F_ELP, "error: 'No hay un plan de carga confirmado: abre primero el plan de '",
  'No hay un plan de carga confirmado: abre primero el plan de carga y confirma la escala.', 'rechazo')
m(G, F_ELI, "'No hay un plan de carga confirmado: abre primero el plan de carga '",
  'No hay un plan de carga confirmado: abre primero el plan de carga (BAPLIE) y confirma la escala.', 'rechazo')
m(G, F_ELP, "return 'No hay un listado leído para importar: elige primero el Excel de '",
  'No hay un listado leído para importar: elige primero el Excel de la agencia.', 'rechazo')
m(G, F_ELP, "'Elige una para cada código antes de importar.';",
  'Falta elegir equivalencias: {códigos}. Elige una para cada código antes de importar.', 'validación')
m(G, F_ELP, "if (state.busy) return 'Hay una operación en curso: espera a que termine.';",
  'Hay una operación en curso: espera a que termine.', 'rechazo')
m(G, F_ELI, "'equivalencias antes de importar. Elige una para cada código '",
  'Falta elegir {n} equivalencias antes de importar. Elige una para cada código pendiente.', 'validación')
m(G, _DA + 'repositories/export_list_repository_impl.dart',
  "message: 'No se pudo leer el listado por un error interno de la '",
  'No se pudo leer el listado por un error interno de la aplicación; el detalle técnico quedó en el registro. '
  'Revisa que sea el Excel de la agencia e inténtalo de nuevo.', 'falla')
m(G, F_ELS, "'El archivo no es un libro de Excel (.xlsx) legible: guárdalo '",
  'El archivo no es un libro de Excel (.xlsx) legible: guárdalo como .xlsx desde Excel y vuelve a elegirlo.',
  'falla', parseo='Excel')
m(G, F_ELS, "message: 'El libro no tiene hojas con datos: elige el listado de la '",
  'El libro no tiene hojas con datos: elige el listado de la agencia.', 'falla', parseo='Excel')
m(G, F_ELS, "'(OR, CONTENEDOR, TIPO…): revisa que sea el listado de exportación '",
  'No se encontró la fila de encabezados del listado (OR, CONTENEDOR, TIPO…): revisa que sea el listado de '
  'exportación de la agencia.', 'falla', parseo='Excel')
m(G, F_ELS, "message: 'Al listado le faltan columnas: ${missing.join(', ')}. Pide a '",
  'Al listado le faltan columnas: {columnas}. Pide a la agencia el listado completo.', 'falla', parseo='Excel')
# Los dos avisos de fila se guardan con el listado (y se publican con su huella):
# el texto guardado no cambia y la acción se agrega al mostrarlos.
m(G, F_ELI, "Text('Fila ${issue.sheetRow}: ${issue.message} Corrige esa fila en '",
  'Fila {n}: OR {orden}: {falta el número de contenedor; el contenedor «x» no tiene la forma ISO 6346 …; marca '
  'lleno (F) y vacío (E) a la vez; …}. Corrige esa fila en el Excel y vuelve a importarlo.', 'aviso de datos',
  parseo='Excel')
m(G, F_ELI, "Text('Fila ${issue.sheetRow}: ${issue.message} Corrige esa fila en '",
  'Fila {n}: No es un contenedor ni un separador de agencia: «{texto}». Corrige esa fila en el Excel y vuelve a '
  'importarlo.', 'aviso de datos', parseo='Excel')

G = 'BAPLIE de salida'
m(G, F_DBW, "'La operación no tiene el plan de carga (BAPLIE): '",
  'La operación no tiene el plan de carga (BAPLIE): impórtalo antes de generar la salida.', 'rechazo')
m(G, F_DBW, "'No está disponible el plan efectivo de la operación: '",
  'No está disponible el plan efectivo de la operación: espera a que termine de cargar e inténtalo de nuevo.',
  'falla')
m(G, F_DBW, "'Hay ocupantes duplicados en el estado derivado; '",
  'Hay ocupantes duplicados en el estado derivado; resuelve el conflicto antes de generar.', 'conflicto')
m(G, F_DBW, "'no se puede conservar su información. Vuelve a importar el plano '",
  'Falta la fuente del ocupante {contenedor}; no se puede conservar su información. Vuelve a importar el plano de '
  'llegada y el plan de carga.', 'falla')
# T-122 (H4): el que sí trae su grupo en el plan va con esos datos; el que
# no, y el vacío asignado, se rechazan con su motivo (M-… de T-152).
m(G, F_DBW, "'El contenedor cargado $container no está en el listado ni '",
  'El contenedor cargado {contenedor} no está en el listado ni trae su grupo en el plan de carga; faltan sus datos. '
  'Importa el listado de la agencia que lo incluye. (T-122, H4)', 'falla')
m(G, F_DBW, "'$who: el listado contiene un peso inválido. Corrige '",
  'OR {n} · {contenedor}: el listado contiene un peso inválido. Corrige los pesos en el Excel y vuelve a '
  'importarlo.', 'aviso de datos')
m(G, F_DBW, "'El listado no declara lleno/vacío para ${row.containerId}: corrige '",
  'El listado no declara lleno/vacío para {contenedor}: corrige esa fila en el Excel y vuelve a importarlo.',
  'aviso de datos')
m(G, F_DBW, "'El listado no declara el VGM de ${row.containerId}: '",
  'El listado no declara el VGM de {contenedor}: pide el VGM a la agencia y vuelve a importar el listado.',
  'aviso de datos')
m(G, F_DBW, "'El plan de carga debe contener un único mensaje BAPLIE con sus '",
  'El plan de carga debe contener un único mensaje BAPLIE con sus segmentos UNB y UNH: no se generó la salida. '
  'Vuelve a importar el plan de carga.', 'falla', parseo='sí', segmento='sí')
m(G, F_DBW, "throw StateError('Versión BAPLIE no reconocida para salida 2.x en la '",
  'Versión BAPLIE no reconocida para salida 2.x en la cabecera UNH: {identificador|sin cabecera}. No se generó el '
  'archivo. Importa el plan de carga en SMDG20, SMDG21 o SMDG22.', 'falla', parseo='sí', segmento='sí')
m(G, F_DBW, "'Separadores EDIFACT no reconocidos en el segmento UNA del plan de '",
  'Separadores EDIFACT no reconocidos en el segmento UNA del plan de carga: no se generó la salida. Pide una '
  'exportación con los separadores estándar.', 'falla', parseo='sí', segmento='sí')
m(G, F_DBP, "'No se genera el BAPLIE de salida: '",
  'No se genera el BAPLIE de salida: «{archivo}» es versión 1.5 (SMDG15) y se leyó con las reglas de 2.x. Escribir '
  'la salida con esas reglas no sería fiel a lo que llegó. Importa el plano en SMDG20, SMDG21 o SMDG22.', 'rechazo')
m(G, F_DBP, "'La escala no tiene una operación guardada con su plan de carga: abre '",
  'La escala no tiene una operación guardada con su plan de carga: abre el plan de carga (BAPLIE) y confirma la '
  'escala.', 'rechazo')
m(G, F_DBP, "'La operación se está actualizando. Intenta de nuevo.'",
  'La operación se está actualizando. Intenta de nuevo.', 'falla')

G = 'Comparar BAPLIE'
m(G, _D + 'services/voyage_comparison.dart', "'No se puede confirmar que sea el mismo buque: $how. '",
  'No se puede confirmar que sea el mismo buque: {motivo}. Confirma que es el mismo buque antes de usar la '
  'comparación.', 'aviso de datos')
m(G, _D + 'services/voyage_comparison.dart', "'que el segundo archivo sea del mismo buque.';",
  'No parece el mismo buque: {nombre} ({clave}) y {nombre} ({clave}). Revisa que el segundo archivo sea del mismo '
  'buque.', 'aviso de datos')

G = 'Parámetros del buque (validación del formulario y de las tomas)'
m(G, F_GEO, "return 'Valor no numérico: escribe un número.';",
  'Valor no numérico: escribe un número.', 'validación')
m(G, F_GEO, "? 'No puede ser menor que $minimum: escribe $minimum o más.'",
  'No puede ser menor que {mínimo}: escribe {mínimo} o más.', 'validación')
m(G, F_GEO, "'quedaría fuera del plano. Escribe al menos $minimum.';",
  'El archivo trae carga en {la fila nn}; con {v} {filas a babor|estribor} quedaría fuera del plano. Escribe al '
  'menos {mínimo}.', 'validación')
m(G, F_GEO, "return 'Falta el límite de apilamiento: escríbelo o marca que no '",
  'Falta el límite de apilamiento: escríbelo o marca que no lo tienes.', 'validación')
m(G, F_GEO, "_socketError = 'Posición de toma no válida: escribe siete dígitos y '",
  'Posición de toma no válida: escribe siete dígitos y una bahía distinta de 000.', 'validación')
m(G, F_GEO, "'La frontera y las anclas no forman una geometría válida: revísalas '",
  'La frontera y las anclas no forman una geometría válida: revísalas antes de cargar tomas.', 'validación')
m(G, F_GEO, "? 'No hay códigos pegados: pega al menos uno.'",
  'No hay códigos pegados: pega al menos uno.', 'validación')
m(G, F_GEO, "'Revisa frontera y anclas: bodega debajo de la frontera y cubierta desde ella.'",
  'Revisa frontera y anclas: bodega debajo de la frontera y cubierta desde ella.', 'validación')
m(G, F_GEO, "'Falta resolver el límite de apilamiento: escríbelo o marca que '",
  'Falta resolver el límite de apilamiento: escríbelo o marca que no lo tienes.', 'validación')
m(G, F_RSR, "'Escribe un número o un rango así.'",
  '{Bahías|Filas|Niveles}: «{x}» no es un número ni un rango como 02-08. Escribe un número o un rango así.',
  'validación')
m(G, F_RSR, "'Escribe valores entre esos dos.'",
  '{campo}: «{x}» sale de {mín} a {máx}. Escribe valores entre esos dos.', 'validación')
m(G, F_RSR, "el final es menor que el inicio: escribe '",
  '{campo}: en «{x}» el final es menor que el inicio: escribe primero el menor.', 'validación')
m(G, F_RSR, "el paso tiene que ser 1 o más: escríbelo así, '",
  '{campo}: en «{x}» el paso tiene que ser 1 o más: escríbelo así, como 002-038/4.', 'validación')
m(G, F_RSR, "error: 'Faltan las bahías: escribe al menos una.'",
  'Faltan las bahías: escribe al menos una.', 'validación')
m(G, F_RSR, "error: 'Faltan los niveles: escribe al menos uno.'",
  'Faltan los niveles: escribe al menos uno.', 'validación')
m(G, F_RSR, "'Acótalo.'",
  'El rango genera {n} códigos; el máximo es {m}. Acótalo.', 'validación')

G = 'Búsqueda por voz'
for frag, texto in (
        ('Permiso de micrófono denegado. Puedes escribir la búsqueda.', 'Permiso de micrófono denegado. Puedes escribir la búsqueda.'),
        ('Reconocimiento sin conexión o servicio no disponible.', 'Reconocimiento sin conexión o servicio no disponible. Puedes escribir la búsqueda.'),
        ('No se entendió el dictado. Reintenta o escribe la búsqueda.', 'No se entendió el dictado. Reintenta o escribe la búsqueda.'),
        ('Reconocimiento en español no disponible.', 'Reconocimiento en español no disponible. Puedes escribir la búsqueda.'),
        ('Reconocimiento de voz no disponible. Puedes escribir la búsqueda.', 'Reconocimiento de voz no disponible. Puedes escribir la búsqueda.')):
    m(G, _P + 'widgets/voice_search_field.dart', frag, texto, 'falla')

G = 'Avisos de lectura del BAPLIE (tarjeta del viaje y Comparar)'
# El detalle de cada aviso se guarda con el viaje y no cambia: el título y la
# acción son de la pantalla.
m(G, F_CAR, "'Versión 1.5 (la cabecera UNH declara SMDG15), leída con las reglas de '",
  'Versión 1.5 (la cabecera UNH declara SMDG15), leída con las reglas de 2.x; revisa pesos y peligrosas',
  'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.weight => 'Pesos revisados en MEA',",
  'Pesos revisados en MEA: {n} contenedor(es) · revisa esos pesos antes de operar · detalle: «{número}: WT en LBR '
  'convertido a {x} kg», …', 'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.position => 'Posiciones mal formadas en LOC+147',",
  'Posiciones mal formadas en LOC+147: {n} contenedor(es) · pide una exportación corregida · detalle: «{número}: '
  '{posición}»', 'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.checkDigit => 'Dígito de control inválido en EQD',",
  'Dígito de control inválido en EQD: {n} contenedor(es) · revisa esos números con la agencia · detalle: '
  '«{número}»', 'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.incomplete => 'Archivo posiblemente incompleto'",
  'Archivo posiblemente incompleto: faltan {n} segmentos ({UNB, BGM, UNT, UNZ}) · detalle: «El archivo puede venir '
  'incompleto. Revisa los segmentos que faltan:»', 'aviso de datos', parseo='sí', segmento='sí')

G = 'Rejilla y geometría (Bay Plan y Orden de descarga)'
m(G, _P + 'widgets/bay_plan_view.dart', "'el buque declarado: ${rest > 0 ? '$shown y $rest más' : shown}. '",
  '{n} contenedores fuera de la geometría declarada · No se dibujan en la rejilla porque su posición no existe en '
  'el buque declarado: {posiciones}. Amplía la geometría en Parámetros del buque.', 'aviso de datos')
m(G, _P + 'widgets/bay_plan_view.dart', "'${outside.length > 6 ? ' y ${outside.length - 6} más' : ''}. Amplía la '",
  '{n} celdas reservadas fuera de la geometría declarada: {posiciones}[ y {n} más]. Amplía la geometría en '
  'Parámetros del buque.', 'aviso de datos')
m(G, _P + 'widgets/bay_plan_view.dart', "'Este viaje no trae la geometría del buque declarada, así que no '",
  'Este viaje no trae la geometría del buque declarada, así que no hay rejilla contra la cual dibujarlo. Declara '
  'los parámetros del buque para ver el plano.', 'aviso de datos')
m(G, _P + 'pages/discharge_sequence_page.dart', "? 'La geometría del buque está sin confirmar: confírmala para '",
  'La geometría del buque está sin confirmar: confírmala para sugerir el orden de descarga.', 'rechazo')
m(G, _P + 'pages/discharge_sequence_page.dart', ": 'El archivo no trae puertos de descarga (LOC+11) en ningún '",
  'El archivo no trae puertos de descarga (LOC+11) en ningún contenedor: no hay orden que sugerir. Pide una '
  'exportación del BAPLIE que los incluya.', 'aviso de datos')

G = 'Conflictos de la operación (detalle de la celda, Avance, Tapas en la operación)'
# Cada conflicto lleva al final la acción que lo deshace en su pantalla
# (operation_state_deriver.dart: problem() y _remedy()).
BANDEJA = ' Revísalo en la bandeja de cambios de la oficina.'
TAPA = ' Si el registro fue un error, deshazlo con «Deshacer conflicto».'
CONTENEDOR = ' Si el registro fue un error, deshazlo desde el detalle del contenedor.'
CELDA = ' Si el registro fue un error, deshazlo desde el detalle de la celda.'
CANCELACION = ' Si la cancelación fue un error, la oficina la deshace desde el detalle de la celda.'
for frag, texto, accion in (
        ("problem(m, 'Solicitud con cambios inválidos: no trae de uno a cuatro '",
         'Solicitud con cambios inválidos: no trae de uno a cuatro cambios válidos.', BANDEJA),
        ("'La decisión cita una solicitud que no está vigente.'", 'La decisión cita una solicitud que no está vigente.', BANDEJA),
        ("'La solicitud ya tiene una decisión o está en conflicto.'", 'La solicitud ya tiene una decisión o está en conflicto.', BANDEJA),
        ("'El rechazo no cita una solicitud.'", 'El rechazo no cita una solicitud.', BANDEJA),
        ("'El cambio no contiene de uno a cuatro cambios válidos.'", 'El cambio no contiene de uno a cuatro cambios válidos.', BANDEJA),
        ("'La aprobación no coincide con lo solicitado.'", 'La aprobación no coincide con lo solicitado.', BANDEJA),
        ("no está en el plan de carga.'", '{Objeto} no está en el plan de carga.', BANDEJA),
        ("origen obsoleto; plan efectivo", '{Objeto}: origen obsoleto; plan efectivo {p}, cambio desde {p}.', BANDEJA),
        ("está prevista para otro objeto del plan.'", '{celda} está prevista para otro objeto del plan.', BANDEJA),
        ("tapa sin declarar o acción inválida.'", '{tapa}: tapa sin declarar o acción inválida.', TAPA),
        ("'ya está quitada'", 'Bahía {b} · {tapa}: {ya está quitada|no está quitada para reponerla}.', TAPA),
        ("no está en el plano de llegada de esta escala.'", '{Objeto} no está en el plano de llegada de esta escala.', CONTENEDOR),
        ("está cancelado y se descargó.'", '{Objeto} está cancelado y se descargó.', CONTENEDOR),
        ("si sale para volver a subir, es una re", '{Objeto} no descarga en {escala}; si sale para volver a subir, es una re‑estiba.', CONTENEDOR),
        ("ya la ocupa ${_occupant(taken)}.'", '{celda} ya la ocupa {objeto}. (tres reglas: descarga, carga y vacío)', CELDA),
        ("no está en el plan de carga de ${plan.portOfCall}.'", '{Objeto} no está en el plan de carga de {escala}.', CELDA),
        ("está cancelado y se cargó.'", '{Objeto} está cancelado y se cargó.', CELDA),
        ("no se carga en ${plan.portOfCall}.'", '{Objeto} no se carga en {escala}.', CELDA),
        ("ya se cargó en ${status.position}.'", '{Objeto} ya se cargó en {posición}.', CELDA),
        ("planificado en ${status.plannedPosition}, registrado en $position.'", '{Objeto}: planificado en {p}, registrado en {p}.', CELDA),
        ("no es una celda reservada del plan.'", '{Objeto} no es una celda reservada del plan.', CELDA),
        ("está cancelada y se asignó.'", '{Objeto} está cancelada y se asignó.', CELDA),
        ("ya tiene asignado ${status.assignedContainer}.'", '{Objeto} ya tiene asignado {contenedor}.', CELDA),
        ("ya está en ${_shown(elsewhere)}.'", '{contenedor} ya está en {objeto}.', CELDA),
        ("quedó en una '", '{contenedor} ({tipo} · {POD} · {línea}) quedó en una reserva de {tipo} · {POD} · {línea}.', CELDA),
        ("no está en el plan de esta escala.'", '{Objeto} no está en el plan de esta escala.', CANCELACION),
        ("ya se movió; para cancelarlo, anula antes ese movimiento.'", '{Objeto} ya se movió; para cancelarlo, anula antes ese movimiento.', '')):
    m(G, F_OSD, frag, texto + accion, 'conflicto')

G = 'El toString() de una excepción, ahora con mensaje en español (T-112)'
m(G, (_P + 'widgets/plan_drag_confirmation.dart', _P + 'widgets/loading_controls.dart',
      _P + 'widgets/office_plan_controls.dart', _P + 'pages/change_requests_page.dart'),
  ": vesselErrorMessage(failure, stack, '",
  'Cuando el error no es un StateError: «No se pudo {guardar el cambio|registrar la carga|guardar la acción de la '
  'oficina|decidir la solicitud|enviar el cambio} ' + INTERNO + '» (o la variante del almacén local)', 'falla')
m(G, _P + 'widgets/hatch_operation_controls.dart', "error, stack, 'leer las tapas de la operación'))",
  'No se pudo leer las tapas de la operación ' + INTERNO + ' (con el almacén local: «…' + ALMACEN + '»)', 'falla')


# T-152 (D12) · Lo que entró desde T-117. Va al final para que los
# identificadores de T-112 (M001…M218) no se corran. Donde el mensaje no dice
# la causa o la acción explícitas (los 8 de 10.195), se declara con
# `declarado` y `arreglo` trae su motivo. Los otros 15 de esa lista ya dicen
# la causa y la acción desde la Fase 2 bis.
DESACTIVADA = 'Pídele al responsable que la reactive.'

G = 'Administrar cuentas (T-149): la nube'
m(G, F_ADM, "'La nube no permitió leer la lista de cuentas: la tuya no es de '",
  'La nube no permitió leer la lista de cuentas: la tuya no es de administrador activa o las reglas nuevas todavía '
  'no están publicadas. Revisa tu cuenta e inténtalo de nuevo.', 'rechazo')
m(G, F_ADM, "'No se pudo leer la lista de cuentas: puede faltar la conexión o '",
  'No se pudo leer la lista de cuentas: puede faltar la conexión o el servicio de la nube respondió con un error; el '
  'código quedó en el registro. Revisa la conexión y vuelve a intentar.', 'falla')
m(G, F_ADM, "message: 'Cambiar la lista de cuentas exige sesión: inicia sesión con '",
  'Cambiar la lista de cuentas exige sesión: inicia sesión con una cuenta de administrador.', 'rechazo')
m(G, F_ADM, "'Solo una cuenta de administrador autorizada puede cambiar '",
  'Solo una cuenta de administrador autorizada puede cambiar la lista de cuentas: inicia sesión con una o pide al '
  'responsable que te dé ese rol.', 'rechazo')
m(G, F_ADM, "message: 'Ese UID es el de tu propia cuenta, que ya está autorizada. '",
  'Ese UID es el de tu propia cuenta, que ya está autorizada. Para cambiar su nombre, edítala desde la lista.',
  'validación')
m(G, F_ADM, "message: 'Ese UID ya está autorizado. Para cambiar su rol o su '",
  'Ese UID ya está autorizado. Para cambiar su rol o su nombre, edita esa cuenta desde la lista en vez de crearla '
  'otra vez.', 'validación')
m(G, F_ADM, "message: 'La cuenta no tiene UID con qué guardarla: '",
  'La cuenta no tiene UID con qué guardarla: es un error interno de la aplicación. Inténtalo de nuevo y, si se '
  'repite, reinicia la aplicación.', 'validación')
m(G, F_ADM, "message: 'No puedes desactivar tu propia cuenta ni quitarte el rol '",
  'No puedes desactivar tu propia cuenta ni quitarte el rol de administrador: siempre debe quedar al menos un '
  'administrador activo. Pide a otro administrador que lo haga.', 'validación')
m(G, F_ADM, "message: 'La cuenta «${account.name.trim()}» ya no está en la '",
  'La cuenta «{nombre}» ya no está en la lista de autorizados: cambió desde otro equipo. Vuelve a cargar la lista.',
  'conflicto')
m(G, F_ADM, "message: 'Sin respuesta de la nube al $action: esta operación requiere '",
  'Sin respuesta de la nube al {autorizar la cuenta|guardar la cuenta}: esta operación requiere conexión. Revisa la '
  'red e inténtalo de nuevo.', 'falla')
m(G, F_ADM, "'La nube no aceptó el cambio en la lista de cuentas: la tuya no '",
  'La nube no aceptó el cambio en la lista de cuentas: la tuya no es de administrador activa o las reglas nuevas '
  'todavía no lo admiten. Revisa tu cuenta e inténtalo de nuevo.', 'rechazo')
m(G, F_ADM, "'Sin conexión con la nube al $action: esta operación requiere '",
  'Sin conexión con la nube al {autorizar la cuenta|guardar la cuenta}: esta operación requiere red. Conéctate e '
  'inténtalo de nuevo.', 'falla')
m(G, F_ADM, "message: 'No se pudo $action por un error inesperado de la nube; el '",
  'No se pudo {autorizar la cuenta|guardar la cuenta} por un error inesperado de la nube; el detalle quedó en el '
  'registro. Inténtalo de nuevo.', 'falla')
m(G, F_ADM, "return 'No se pudo $action: la nube respondió con un error que BayStream '",
  'No se pudo {autorizar la cuenta|guardar la cuenta}: la nube respondió con un error que BayStream no reconoce; el '
  'código quedó en el registro. Revisa la conexión e inténtalo de nuevo.', 'falla')

G = 'Administrar cuentas (T-149): la pantalla y el aviso de la cuenta'
m(G, F_ADP, "'No se pudieron leer las cuentas. Revisa la conexión y vuelve '",
  'No se pudieron leer las cuentas. Revisa la conexión y vuelve a intentar. (solo si el error no trae mensaje; si lo '
  'trae, se muestra tal cual, con «Reintentar»)', 'falla')
m(G, F_ADP, "null => 'La sesión se cerró. Para administrar cuentas, vuelve a iniciar '",
  'La sesión se cerró. Para administrar cuentas, vuelve a iniciar sesión con una cuenta de administrador.', 'rechazo')
m(G, F_ADP, "'Tu cuenta está desactivada. Se cerró la administración de cuentas: lo '",
  'Tu cuenta está desactivada. Se cerró la administración de cuentas: lo que registres se queda solo en este equipo '
  'hasta que el responsable la reactive. ' + DESACTIVADA, 'rechazo')
m(G, F_ADP, "'Esta cuenta ya no es administradora: otro administrador le quitó '",
  'Esta cuenta ya no es administradora: otro administrador le quitó el rol. Se cerró la administración de cuentas; '
  'para recuperarlo, pídeselo a otro administrador.', 'rechazo')
m(G, F_ADP, "'No se pudo copiar el UID de $nombre. Inténtalo de nuevo.'",
  'No se pudo copiar el UID de {nombre}. Inténtalo de nuevo. (dice qué falló, no por qué: el portapapeles)', 'falla')
m(G, F_ADP, "return 'Ese es tu UID: tu propia cuenta ya está autorizada. Para cambiar '",
  'Ese es tu UID: tu propia cuenta ya está autorizada. Para cambiar su nombre, edítala desde la lista.', 'validación')
m(G, F_DES, "'Tu cuenta fue desactivada: lo que registres se queda solo en este equipo '",
  'Tu cuenta fue desactivada: lo que registres se queda solo en este equipo hasta que el responsable la reactive. '
  + DESACTIVADA, 'rechazo')

G = 'Cuentas autorizadas: el formulario (T-149)'
m(G, F_ACC, "'Falta el UID: cópialo en Firebase Console (Authentication), en los '",
  'Falta el UID: cópialo en Firebase Console (Authentication), en los datos del usuario que creaste.', 'validación')
m(G, F_ACC, "'El UID tiene ${value.length} caracteres y necesita entre 4 y 128. '",
  'El UID tiene {n} caracteres y necesita entre 4 y 128. Cópialo entero desde Firebase Console (Authentication).',
  'validación')
m(G, F_ACC, "'El UID solo lleva letras, números y los signos «_», «.», «:» y '",
  'El UID solo lleva letras, números y los signos «_», «.», «:» y «-». Revísalo y cópialo de nuevo desde Firebase '
  'Console.', 'validación')
m(G, F_ACC, "'Falta el nombre: es lo que lee quien revisa quién registró cada '",
  'Falta el nombre: es lo que lee quien revisa quién registró cada movimiento. Escríbelo.', 'validación')
m(G, F_ACC, "'El nombre tiene ${value.length} caracteres y admite hasta '",
  'El nombre tiene {n} caracteres y admite hasta 80. Acórtalo.', 'validación')
m(G, F_ACC, "'Un administrador es siempre una cuenta de oficina. Elige '",
  'Un administrador es siempre una cuenta de oficina. Elige «Administrador» o quita el privilegio.', 'validación')

G = 'Colores de puerto (T-115 y T-144)'
m(G, F_PCM, "message: 'Esta compilación no tiene la nube configurada: los colores de '",
  'Esta compilación no tiene la nube configurada: los colores de puerto usan la tabla fija y el cálculo automático. '
  'Para compartir asignaciones, pide al responsable una compilación con la nube.', 'rechazo')
m(G, F_PCM, "message: 'Cambiar los colores de puerto exige sesión: inicia sesión '",
  'Cambiar los colores de puerto exige sesión: inicia sesión con una cuenta de oficina.', 'rechazo')
m(G, F_PCM, "'Solo una cuenta de oficina autorizada puede cambiar los '",
  'Solo una cuenta de oficina autorizada puede cambiar los colores de puerto: inicia sesión con una o pide al '
  'responsable que autorice la tuya.', 'rechazo')
m(G, F_PCM, "'La ranura $slot no es asignable: elige una ranura entre '",
  'La ranura {n} no es asignable: elige una ranura entre {15} y {23}. (al asignar y al liberar)', 'validación')
m(G, F_PCM, "'«$normalized» ya tiene color fijo en la paleta y no se '",
  '«{puerto}» ya tiene color fijo en la paleta y no se reasigna. Elige otro puerto.', 'validación')
m(G, F_PCM, "message: 'Sin respuesta de la nube al $action: esta operación requiere '",
  'Sin respuesta de la nube al {asignar el color de puerto|liberar la ranura de color}: esta operación requiere '
  'conexión. Revisa la red e inténtalo de nuevo.', 'falla')
m(G, F_PCM, "'La nube no aceptó los colores de puerto: la cuenta no es de '",
  'La nube no aceptó los colores de puerto: la cuenta no es de oficina autorizada o las reglas publicadas todavía '
  'no lo admiten. Revisa tu cuenta e inténtalo de nuevo.', 'rechazo')
m(G, F_PCM, "'Sin conexión con la nube al $action: esta operación requiere '",
  'Sin conexión con la nube al {asignar el color de puerto|liberar la ranura de color}: esta operación requiere red. '
  'Conéctate e inténtalo de nuevo.', 'falla')
m(G, F_PCM, "message: 'No se pudo $action por un error inesperado de la nube; el '",
  'No se pudo {asignar el color de puerto|liberar la ranura de color} por un error inesperado de la nube; el detalle '
  'quedó en el registro. Inténtalo de nuevo.', 'falla')
m(G, F_PCM, "return 'No se pudo $action: la nube respondió con un error que BayStream '",
  'No se pudo {asignar el color de puerto|liberar la ranura de color}: la nube respondió con un error que BayStream '
  'no reconoce; el código quedó en el registro. Revisa la conexión e inténtalo de nuevo.', 'falla')
m(G, F_PCA, "return 'La ranura $slot no es asignable: elige una ranura libre entre '",
  'La ranura {n} no es asignable: elige una ranura libre entre {15} y {23}.', 'validación')
m(G, F_PCA, "return '«$code» ya tiene color fijo en la paleta y no se reasigna. '",
  '«{puerto}» ya tiene color fijo en la paleta y no se reasigna. Elige otro puerto.', 'validación')
m(G, F_PCA, "return '«$code» ya está asignado a la ranura $existingSlot. '",
  '«{puerto}» ya está asignado a la ranura {n}. Libérala primero o cámbiala ahí.', 'validación')
m(G, F_UNL, "'Falta el código del puerto: escribe un UN/LOCODE de 5 caracteres '",
  'Falta el código del puerto: escribe un UN/LOCODE de 5 caracteres (por ejemplo, MXVER).', 'validación')
m(G, F_UNL, "'«$valor» no tiene forma de UN/LOCODE: escribe 2 letras de país y '",
  '«{valor}» no tiene forma de UN/LOCODE: escribe 2 letras de país y 3 caracteres de lugar (por ejemplo, MXVER).',
  'validación')
m(G, F_UNL, "'«$valor» es un código de convenio (XX…) y no se asigna a la tabla '",
  '«{valor}» es un código de convenio (XX…) y no se asigna a la tabla de colores. Escribe un puerto UN/LOCODE real.',
  'validación')
m(G, F_UNL, "'El país $pais no existe en ISO 3166-1: revisa las dos primeras '",
  'El país {país} no existe en ISO 3166-1: revisa las dos primeras letras del código.', 'validación')
m(G, F_PCS, "'No se pudieron leer los colores compartidos: se usa la tabla '",
  'No se pudieron leer los colores compartidos: se usa la tabla local. Si tienes red, revisa que tu cuenta sea de '
  'oficina autorizada e inténtalo de nuevo.', 'falla')

G = 'Publicar, reemplazar y agregar (T-127 y T-130): la nube'
m(G, F_FOS, "message: 'Ya hay una operación publicada y abierta de '",
  'Ya hay una operación publicada y abierta de {buque} · {viaje} · {escala}[, publicada el {fecha}]. No se publica '
  'otra: únete a ella desde «Operaciones abiertas en la nube».', 'rechazo')
m(G, F_FOS, "message: 'En una operación publicada solo cambia el listado de la '",
  'En una operación publicada solo cambia el listado de la agencia: los BAPLIE son el contrato de la operación. '
  'Para otro plan, publica una operación nueva.', 'rechazo')
m(G, F_FOS, "message: 'La operación ya está cerrada en la nube y su listado no '",
  'La operación ya está cerrada en la nube y su listado no cambia. Para trabajar con otro listado, abre el plan de '
  'carga como una operación nueva.', 'rechazo')
m(G, F_FOS, "'La nube no aceptó el listado: la operación está cerrada, la '",
  'La nube no aceptó el listado: la operación está cerrada, la cuenta no es de oficina o alguien acaba de cambiar '
  'el listado. Vuelve a abrir «Listado de la agencia» e inténtalo de nuevo.', 'rechazo')
m(G, F_FOS, "'unavailable' => 'Sin conexión con la nube: reemplazar el listado de '",
  'Sin conexión con la nube: reemplazar el listado de una operación publicada requiere red. Conéctate e inténtalo '
  'de nuevo.', 'falla')
m(G, F_FOS, "message: 'Sin respuesta de la nube: reemplazar el listado requiere '",
  'Sin respuesta de la nube: reemplazar el listado requiere conexión. Revisa la red e inténtalo de nuevo.', 'falla')
m(G, F_FOS, "message: 'El listado de la agencia se agrega o se reemplaza con '",
  'El listado de la agencia se agrega o se reemplaza con revisión, no como un plan: vuelve a importarlo desde '
  '«Listado de la agencia».', 'rechazo')
m(G, F_FOS, "message: 'La operación ya está cerrada en la nube y sus BAPLIE no '",
  'La operación ya está cerrada en la nube y sus BAPLIE no cambian. Para trabajar con este archivo, ábrelo como una '
  'operación nueva.', 'rechazo')
m(G, F_FOS, "message: 'La operación publicada ya tiene el '",
  'La operación publicada ya tiene el {plano de llegada|plan de carga} («{archivo}») y los BAPLIE de una operación '
  'publicada no cambian. Si este archivo lo corrige, cierra la operación y publica una nueva con los planos '
  'correctos.', 'rechazo')
m(G, F_FOS, "'La nube no aceptó el plan: la operación está cerrada, ya tiene '",
  'La nube no aceptó el plan: la operación está cerrada, ya tiene ese plan, la cuenta no es de oficina o las reglas '
  'publicadas todavía no lo admiten. Vuelve a abrir el plano e inténtalo de nuevo.', 'rechazo')
m(G, F_FOS, "'unavailable' => 'Sin conexión con la nube: agregar un plan a una '",
  'Sin conexión con la nube: agregar un plan a una operación publicada requiere red. Conéctate e inténtalo de '
  'nuevo.', 'falla')
m(G, F_FOS, "message: 'Sin respuesta de la nube: agregar un plan requiere '",
  'Sin respuesta de la nube: agregar un plan requiere conexión. Revisa la red e inténtalo de nuevo.', 'falla')

G = 'Publicar, reemplazar y agregar: lo que decide este equipo (operation_sources.dart)'
m(G, F_OSR, "message: 'La operación de esta escala sigue abierta. Espera a que la '",
  'La operación de esta escala sigue abierta. Espera a que la oficina la cierre para empezar otra.', 'rechazo')
m(G, F_OSR, "message: 'La operación de esta escala ya está cerrada y su '",
  'La operación de esta escala ya está cerrada y su listado no cambia. Para trabajar con otro listado, empieza una '
  'operación nueva desde «Nube y cuenta».', 'rechazo')
m(G, F_OSR, "message: 'El listado de una operación publicada se reemplaza por '",
  'El listado de una operación publicada se reemplaza por la nube, y esta compilación no la tiene configurada. Pide '
  'al responsable una compilación con la nube.', 'rechazo')
m(G, F_OSR, "message: 'La operación de esta escala ya está publicada y no tiene '",
  'La operación de esta escala ya está publicada y no tiene este {plano de carga}: para agregarlo, confirma el plano '
  'desde la banda y acepta «Agregar a la operación».', 'rechazo')
m(G, F_OSR, "message: 'El plan que falta en una operación publicada se agrega por '",
  'El plan que falta en una operación publicada se agrega por la nube, y esta compilación no la tiene configurada. '
  'Pide al responsable una compilación con la nube.', 'rechazo')
m(G, F_OSR, 'static String closedMessage({bool added = false}) =>',
  'La operación de esta escala ya está cerrada y sus BAPLIE no cambian: {el plan no se agregó|este archivo no se '
  'guardó}. Para trabajar la escala otra vez, pulsa «Empezar una operación nueva» en «Nube y cuenta» y confirma este '
  'archivo de nuevo. En el muelle no se empieza: únete a la que publique la oficina, en «Operaciones abiertas en la '
  'nube».', 'rechazo')
# El mismo rechazo, en el diálogo que T-147 abre por rol.
m(G, F_OVR, "? 'La operación de esta escala ya está cerrada y este archivo no se '",
  'La operación de esta escala ya está cerrada y este archivo no se guardó. En el muelle no se empieza otra: únete a '
  'la que publique la oficina en «Operaciones abiertas en la nube».', 'rechazo')
m(G, F_OVR, ": 'La operación de esta escala ya está cerrada y sus BAPLIE no cambian: '",
  'La operación de esta escala ya está cerrada y sus BAPLIE no cambian: este archivo no se guardó. Para trabajar la '
  'escala otra vez, empieza una operación nueva en «Nube y cuenta» y ábrelo de nuevo.', 'rechazo')

G = 'Agregar un plan a la operación publicada (T-130): la banda y el diálogo'
m(G, F_PAP, "return 'La escala $port ya tiene una operación publicada (viaje '",
  'La escala {puerto} ya tiene una operación publicada (viaje {n}) sin {plano de carga}: confirma para agregarlo.',
  'aviso de datos')
m(G, F_PAP, "return 'La escala $port ya tiene una operación publicada de este buque '",
  'La escala {puerto} ya tiene una operación publicada de este buque (viaje {n}) que este equipo no tiene. Únete en '
  '«Nube y cuenta» y vuelve a abrir el plan para agregarlo.', 'aviso de datos')
m(G, F_PAP, "return 'Hay ${candidates.length} operaciones publicadas y abiertas de '",
  'Hay {n} operaciones publicadas y abiertas de {buque} en {puerto}: {viajes y fechas}. Cierra la que no corresponde '
  'desde «Nube y cuenta» y vuelve a abrir el plan.', 'aviso de datos')
m(G, F_VUI, "'La escala ${portOfCall ?? 'de este plano'} ya tiene una operación '",
  'La escala {puerto|de este plano} ya tiene una operación publicada de este buque: confirma para agregar este plan.',
  'aviso de datos')
m(G, F_DAP, "'«$fileName» declara el viaje '",
  '«{archivo}» declara el viaje {n}. La operación publicada es el viaje {m}. Confirma solo si es la escala y el viaje '
  'correctos.', 'aviso de datos')

G = 'Matrícula repetida en más de una celda (T-147)'
m(G, F_REP, "return '$action: el $sourceName («$fileName») trae '",
  '{No se publica|No se agrega}: el {plano de carga} («{archivo}») trae {n matrículas} en más de una celda: '
  '{cuáles}[; y {m} más]. Un contenedor solo puede estar en una. Pide el plan corregido a quien lo hizo y ábrelo de '
  'nuevo.', 'rechazo')
m(G, F_REP, "return 'Plan con $repetidas: $perdidas. Pide el plan corregido.';",
  'Plan con {n matrículas repetidas}: {n cargas|descargas} no se pueden registrar. Pide el plan corregido.', 'rechazo')
m(G, F_REP, "'El plan trae ${repeated.containerId} también en '",
  'El plan trae {matrícula} también en {otras celdas}. Esta celda no se puede operar hasta abrir el plan corregido.',
  'rechazo')
m(G, F_REP, "'${repeated.containerId}: el $sourceName lo trae en '",
  'Avisos de la salida · {matrícula}: el {plano de carga} lo trae en {n} celdas ({celdas}). Un contenedor solo '
  'puede estar en una: la salida escribe un solo grupo para esa matrícula. Pide el plan corregido.', 'aviso de datos')

G = 'Avisos de lectura del BAPLIE, los nuevos (T-144 y T-147)'
# La tarjeta compone cada aviso: título, cuenta, acción y el detalle guardado con el viaje.
m(G, F_CAR, "BaplieReadNoticeKind.locode => 'Códigos de puerto que no son UN/LOCODE',",
  'Códigos de puerto que no son UN/LOCODE: {n} contenedor(es)|caso(s) · revisa esos puertos con la agencia · detalle: '
  '«Cabecera: LOC+{cualificador} «{código}»: no tiene la forma de un UN/LOCODE (2 letras de país y 3 de lugar)|el '
  'país {país} no existe en ISO 3166-1», «Celda reservada {celda}: …», «LOC+{cualificador} «{código}»: …»',
  'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.dimension => 'Medidas DIM revisadas',",
  'Medidas DIM revisadas: {n} contenedor(es) · revisa esas medidas antes de estibar · detalle: «DIM+{cualificador} '
  'con un valor que no es una medida («{texto}»)»', 'aviso de datos', parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.noNumber => 'Celdas sin matrícula en EQD',",
  'Celdas sin matrícula en EQD: {detalle con su cuenta} · se leyeron como celdas reservadas. + «El archivo trae un '
  'texto donde va la matrícula. Esas celdas se leyeron como reservadas, con su tipo, sus puertos, su línea y su '
  'peso: el vacío de cada una se asigna al cargar. Revisa esas celdas con quien hizo el plan.»', 'aviso de datos',
  parseo='sí', segmento='sí')
m(G, F_CAR, "BaplieReadNoticeKind.duplicate => 'Matrículas repetidas en EQD',",
  'Matrículas repetidas en EQD: {n} contenedor(es) · revisa esas celdas con quien hizo el plan · detalle: «La misma '
  'matrícula viene en más de una celda. Un contenedor solo puede estar en una: pide el plan corregido antes de '
  'operar esas celdas.»', 'aviso de datos', parseo='sí', segmento='sí')

G = 'BAPLIE de salida, los nuevos (T-132 y T-147)'
m(G, F_DBW, "'El vacío asignado $container no está en el listado; su fila '",
  'El vacío asignado {contenedor} no está en el listado; su fila trae la tara y el tipo exactos. Importa el listado '
  'de la agencia que lo incluye.', 'falla')
m(G, F_DBW, "'Hay discrepancias sin resolver. Elige el dato válido en cada '",
  'Hay discrepancias sin resolver. Elige el dato válido en cada una antes de guardar el BAPLIE de salida.',
  'validación')
m(G, F_DBW, "'El juego de caracteres ${charset.code} del UNB no está '",
  'Datos que impiden guardar · El juego de caracteres {juego} del UNB no está admitido para datos nuevos. Pide el '
  'plan en UNOA, UNOB o UNOC.', 'falla', parseo='sí', segmento='sí')
m(G, F_DBW, "'$who · fila ${row.sheetRow} · $name: el carácter '",
  'Datos que impiden guardar · OR {n} · {contenedor} · fila {f} · {campo}: el carácter «{c}» (U+XXXX) no cabe en '
  '{juego}. Corrige la fila y vuelve a importar el listado.', 'falla')
m(G, F_DBW, "'$who: el POD «${row.listPod}» del listado no tiene forma '",
  'Avisos de la salida · OR {n} · {contenedor}: el POD «{pod}» del listado no tiene forma de UN/LOCODE; el destino '
  'final no se escribió. Corrige el POD en el listado y vuelve a importarlo.', 'aviso de datos')
m(G, F_DBW, "'$who: destino final ${row.listPod}, del listado; el '",
  'Avisos de la salida · OR {n} · {contenedor}: destino final {pod}, del listado; el plan decía {código|«sin '
  'código»}.', 'aviso de datos', accion='no', declarado=DE_ESTADO,
  arreglo='Dice qué dato mandó en el destino final (el del listado, D6 de T-132) y cuál decía el plan; no hay nada '
          'que hacer.')
m(G, F_DBW, "'$who: solo el listado declara mercancías peligrosas. '",
  'Avisos de la salida · OR {n} · {contenedor}: solo el listado declara mercancías peligrosas. La salida lleva los '
  'datos disponibles; verifica la declaración de peligrosas.', 'aviso de datos')
m(G, F_DBW, "'$who: el plan declara mercancías peligrosas y el listado no las declara. '",
  'Avisos de la salida · OR {n} · {contenedor}: el plan declara mercancías peligrosas y el listado no las declara. '
  'Se conserva el DGS completo del plan; verifica la declaración de peligrosas con la agencia.', 'aviso de datos')
m(G, F_DBW, "'$who · fila ${row.sheetRow} · REEFER TEMP: '",
  'Datos que impiden guardar · OR {n} · {contenedor} · fila {f} · REEFER TEMP: «{t}» no es una temperatura válida. '
  'Usa un número en °C o indica C/CEL o F/FAH y vuelve a importar el listado.', 'falla')
# Las filas de «Datos por confirmar»: dos de T-132 (mercancías peligrosas) y una de T-147.
m(G, F_DBW, "'El plan dice $planLabel; el listado, ${listTemperature.label}'",
  'Datos por confirmar · {contenedor} · Temperatura del refrigerado: El plan dice {a}; el listado, {b}. + «Elige el '
  'dato válido para cada contenedor. No se puede guardar hasta resolver todas las discrepancias.»', 'aviso de datos',
  accion='impl.', declarado=EN_PANTALLA,
  arreglo='La fila solo enfrenta los dos datos; la acción está en el encabezado de la misma lista («Elige el dato '
          'válido para cada contenedor. No se puede guardar hasta resolver todas las discrepancias.») y en sus botones '
          'de elección. Con las dos filas de mercancías peligrosas («El plan dice UN …; el listado, …», «El plan dice '
          'clase …; el listado, clase …»).')
m(G, F_DBR, "'La salida contiene caracteres sin codificar: no se '",
  'La salida contiene caracteres sin codificar: no se guardó el BAPLIE. Revisa los avisos del listado.', 'falla')
m(G, F_DBP, "'conflicto vigente', 'conflictos vigentes')}. Revisa el avance de la operación; '",
  '{n conflicto(s) vigente(s)}. Revisa el avance de la operación; la salida usa las posiciones físicas registradas.',
  'conflicto')
m(G, F_DBP, "? '1 lleno va con los datos del plan de carga porque no tiene '",
  '{1 lleno va|n llenos van} con los datos del plan de carga porque no tienen fila en el listado: {cuáles}. Importa '
  'el listado de la agencia que {lo|los} incluye.', 'aviso de datos')
m(G, F_DBP, "'Elige el dato válido para cada contenedor. '",
  'Datos por confirmar · Elige el dato válido para cada contenedor. No se puede guardar hasta resolver todas las '
  'discrepancias.', 'validación')
m(G, F_DBP, "La operación no tiene un listado de la agencia: impórtalo desde ",
  'Filas del listado que no cargaron (0) · La operación no tiene un listado de la agencia: impórtalo desde «Listado '
  'de la agencia» para ver qué filas no cargaron.', 'aviso de datos')

G = 'Listado de la agencia, los nuevos (T-122, T-127 y T-147)'
m(G, F_ELI, "'No se puede importar: '", 'No se puede importar: {conflictos de equivalencias}.', 'rechazo',
  accion='impl.', declarado=EN_PANTALLA,
  arreglo='El encabezado dice que no se importó; la acción viene en cada conflicto que lista («…corrige uno con el '
          'lápiz o quita el «también llena» que sobra»).')
m(G, F_EXC, "return '$code lo declaran ${names.length == 2 ? 'dos' : names.length} tipos: '",
  '{código del plan} lo declaran {n} tipos: {cuáles}. Un código del plan lo llena un solo tipo: corrige uno con el '
  'lápiz o quita el «también llena» que sobra.', 'validación')
m(G, F_ELI, "'MARCHAMO una nota que no se reconoce: «${note.key}» '",
  '{n fila(s)} traen en MARCHAMO una nota que no se reconoce: «{nota}» (OR {cuáles}). {Se carga. Si no se carga|Se '
  'cargan. Si no se cargan} en este buque, pide a la agencia que diga CANCELADO y vuelve a importar el listado.',
  'aviso de datos', parseo='Excel')
m(G, F_ELI, "return 'En este dispositivo estaba guardada ${p.listCode} → $saved, y $why: '",
  'En este dispositivo estaba guardada {código del listado} → {tipo}, y {el plan dice …|la revisión anterior de este '
  'listado usa …|el plan no carga … en esta escala}: no se usó.', 'aviso de datos', accion='no',
  declarado=DE_ESTADO,
  arreglo='Dice lo que la app hizo con la equivalencia guardada en este dispositivo (no la usó) y por qué; la ficha '
          'donde aparece es la de la equivalencia que se aplicó, con su botón para corregirla.')
m(G, F_ELI, "'en el listado: el plan no carga ninguna'",
  '{n} cancelada(s) en el listado: el plan no carga ninguna.', 'aviso de datos', accion='no', declarado=DE_ESTADO,
  arreglo='Cuenta las canceladas del listado que no afectan a esta escala: el plan no carga ninguna y no hay nada que '
          'hacer. Su hermana, la de las que el plan sí carga, trae la acción.')
m(G, F_ELI, "'en el listado que el plan todavía carga',",
  'Canceladas en el listado que el plan todavía carga ({n}): {OR · contenedor · celda}… + «Cancela su embarque desde '
  'el detalle de la celda o pide el plan corregido. Si alguna sube, el muelle la registra con motivo.»',
  'aviso de datos')
m(G, F_ELI, "? '1 contenedor ya cargado no está en el listado nuevo'",
  '{n} contenedor(es) ya cargado(s) no están en el listado nuevo. + «Los movimientos registrados no se pierden ni '
  'cambian: se vuelven a leer con el listado nuevo.»', 'aviso de datos', accion='no', declarado=DE_ESTADO,
  arreglo='Dice el efecto del listado nuevo sobre lo ya registrado, que no se pierde ni cambia (lo dice el encabezado '
          'de la tarjeta); no hay nada que hacer.')
m(G, F_LOP, "return '$containerId no está en el plan de carga de ${plan.portOfCall}: '",
  '{contenedor} no está en el plan de carga de {escala}: revisa el número o importa el listado.', 'rechazo')
m(G, F_LOP, "ContainerStatus.empty => 'El vacío $containerId espera el listado de la '",
  'El vacío {contenedor} espera el listado de la agencia: su fila trae la tara y el tipo exactos. Importa el listado '
  'para cargarlo.', 'rechazo')
m(G, F_LOP, "_ => '$containerId no declara lleno ni vacío en el plan: espera el '",
  '{contenedor} no declara lleno ni vacío en el plan: espera el listado de la agencia. Importa el listado para '
  'cargarlo.', 'rechazo')
m(G, _P + 'widgets/loading_controls.dart', "'${container.containerId} espera el listado de la agencia: '",
  '{contenedor} espera el listado de la agencia: impórtalo para cargarlo.', 'rechazo')
m(G, F_LCK, "'el listado lo marca cancelado («$note»). Si sube a bordo, escribe '",
  'Pide motivo: {OR n} · {contenedor}[; el listado lo marca cancelado («{nota}»). Si sube a bordo, escribe el '
  'motivo: la oficina lo verá como conflicto]. Para cargarlo ahí, escribe el motivo; si no, usa la celda '
  'planificada.', 'aviso de datos')
m(G, F_OSD, "'${_capital(_shown(container, order: m.payload['order'] as int?))} se '",
  '{Contenedor} se cargó y el listado lo marca cancelado («{nota}»). Si el registro fue un error, deshazlo desde el '
  'detalle de la celda.', 'conflicto')

G = 'La operación cerrada (T-143 y T-147)'
m(G, F_OTX, "'La operación está cerrada y es solo de consulta: '",
  'La operación está cerrada y es solo de consulta: no se pueden registrar ni deshacer movimientos. (corto: '
  '«Operación cerrada: solo consulta.»; en carga, descarga y deshacer)', 'rechazo')
m(G, F_CIE, "'La oficina cerró la operación de $port. Lo que registres desde ahora se '",
  'La oficina cerró la operación de {puerto}. Lo que registres desde ahora se rechazará.', 'rechazo', accion='no',
  declarado=DE_ESTADO,
  arreglo='Avisa de un hecho de la oficina y de su consecuencia: la operación queda de consulta, y la píldora y '
          '«Nube y cuenta» la dicen cerrada; en esta pantalla no hay nada que hacer.')
m(G, _P + 'widgets/sync_status_chip.dart', "'${_count(status.rejected, 'rechazado', 'rechazados')}: la operación ya '",
  '{n} rechazado(s): la operación ya estaba cerrada · operación cerrada', 'estado de error', accion='no',
  declarado=DE_ESTADO,
  arreglo='Cuenta lo que la nube rechazó y por qué: con la operación cerrada, registrar de nuevo se rechaza otra vez; '
          'no hay nada que hacer.')

# Envolturas: muestran un mensaje de la tabla sin cambiarlo o con un prefijo
# que no agrega causa ni acción. No suman filas.
ENVOLTURAS = [
    (F_OVR, "'Error al procesar archivo'", 'título del estado de error + vesselErrorMessage y botón «Intentar de nuevo»'),
    (F_OVR, 'result.errorMessage ?? unexpectedErrorMessage', 'SnackBar con el LoadFileResult.error'),
    (F_OVR, "'aplicar la plantilla del buque'", 'plantilla del buque: vesselErrorMessage'),
    # T-152: los avisos pasaron por avisoDelViaje, con su versión corta.
    (F_OVR, 'texto: error,', 'error de confirmGeometry (vessel_providers), con «No se guardaron los parámetros.» de versión corta'),
    (F_VPR, "'Archivo «${file.name}»: $notBaplieFileMessage'", 'prefijo con el nombre del archivo'),
    (F_VPR, "'Archivo «$fileName»: ${vesselFailureMessage(failure)}'", 'prefijo con el nombre del archivo'),
    (_P + 'pages/recent_voyages_page.dart', "'leer los viajes recientes'", 'estado de error + «Reintentar»'),
    (_P + 'pages/vessel_profiles_page.dart', "'leer los perfiles guardados'", 'estado de error + «Reintentar»'),
    (_P + 'pages/vessel_profiles_page.dart', "texto: error ?? 'Perfil guardado',", 'error de saveEditedProfile, con «No se guardó el perfil.» de versión corta'),
    (_P + 'pages/recent_voyages_page.dart', "avisoDelViaje(texto: error, corto: 'No se abrió el viaje.'));", 'error de openRecentVoyage'),
    (_P + 'widgets/discharge_controls.dart', "'No se quitó la tapa: ${first.error}'", 'prefijo + error del registro'),
    (_P + 'widgets/discharge_controls.dart', "'No se registró: ${result.error}'", 'prefijo + error del registro'),
    (_P + 'widgets/discharge_controls.dart', "'No se deshizo: $error'", 'prefijo + error del registro (dos sitios)'),
    (_P + 'widgets/hatch_operation_controls.dart', '_error = result.error;', 'error del registro de tapa'),
    (_P + 'widgets/loading_controls.dart', "texto: 'No se deshizo: $error',", 'error de Deshacer (dos sitios), con «No se deshizo.» de versión corta'),
    (F_GEO, "if (error != null) return 'Bahía ${entry.key}: $error';", 'prefijo con la bahía + validación de tapas'),
    (_P + 'pages/hatch_covers_page.dart', "_error = 'Bahía $target: $error'", 'prefijo con la bahía + validación de tapas'),
    (_D + 'entities/vessel_profile.dart', "if (error != null) return 'Bahía ${entry.key}: $error';", 'prefijo con la bahía'),
    (_P + 'pages/voyage_comparison_page.dart', "notice('Archivo «${file.name}»: $notBaplieFileMessage');", 'prefijo con el nombre del archivo'),
    (_P + 'pages/voyage_comparison_page.dart', "vesselFailureMessage(failure, 'leer el archivo')", 'prefijo con el nombre del archivo'),
    (_P + 'pages/voyage_comparison_page.dart', "'comparar los dos archivos'", 'vesselErrorMessage'),
    (F_DBP, 'error is StateError', 'StateError del escritor (tal cual) o vesselErrorMessage, con «No se generó el BAPLIE.» de versión corta'),
    (F_DBP, "return Text(error.message, key: const ValueKey('departure-error'));", 'StateError del escritor en la vista previa, tal cual'),
    (F_DBP, "'comparar la salida con la llegada'", 'vesselFailureMessage'),
    (F_CLD, 'error = vesselErrorMessage(failure, stack, operation);', '_run: vesselErrorMessage con la operación'),
    (F_CLD, 'rejectionText(error)', '_run: el texto de la falla sin puntos repetidos'),
    (F_ELP, 'error: e.failure.message', 'mensaje de la lectura del listado'),
    (_P + 'pages/change_requests_page.dart', 'const ChangeRequests().review(data, batch)!', 'error de la revisión del cambio'),
    (_P + 'widgets/plan_drag_confirmation.dart', 'texto: result.error!,', 'error de la revisión del arrastre, con «Ese cambio no se puede hacer.» de versión corta'),
    (_P + 'widgets/loading_controls.dart', "issue.blocks ? 'No se registra' : 'Pide motivo'", 'prefijo de la revisión de carga'),
    # T-152: las envolturas de los mensajes nuevos desde T-117.
    (F_ADP, 'texto: error!,', 'error del repositorio de cuentas (Failure), con «No se guardó el cambio.» de versión corta'),
    (F_ADP, '? error.message', 'error de la lista de cuentas (Failure), tal cual; con «Reintentar»'),
    (F_PCS, 'texto: error!,', 'error del repositorio de colores de puerto, con «No se guardó el color.» de versión corta'),
    (F_OVR, 'texto: textoDeLaBusqueda(lookup,', 'lo que dice la búsqueda de la oficina, con «No se publicó el plano.» de versión corta'),
    (_P + 'widgets/loading_controls.dart', 'texto: closedOperationReadOnlyMessage,', 'mensaje único de solo consulta, con «Operación cerrada: solo consulta.» de versión corta (dos sitios)'),
    (_P + 'widgets/discharge_controls.dart', 'texto: closedOperationReadOnlyMessage,', 'ídem, en descarga'),
    (_P + 'widgets/loading_controls.dart', 'texto: data.needsRow(container.containerId) ??', 'por qué espera el listado (needsRow) o la versión sin acción'),
    (F_ELI, "${state.conflicts.map((c) => c.message).join(' ')}", 'prefijo «No se puede importar:» + los conflictos de equivalencias'),
    (F_DBW, "? errors.join('\\n')", 'al guardar con errores, el StateError lleva los errores de la tabla, unidos por salto de línea'),
]
