// T-149 / T-115 · Batería de reglas unificadas (decisión 10.181 de SPRINT-4.md):
//   - config/port_colors (T-115): lectura para autorizados, escritura solo
//     oficina/admin, 9 ranuras '15'..'23', UN/LOCODE sin 'XX...', sin los 15
//     puertos fijos y sin duplicados; resto de config/* cerrado;
//   - authorized/{uid} (T-149 / RF-035): lectura propia o admin, listado y
//     escritura solo admin activo, 6 campos estrictos sin PII, consistencia
//     (!admin || role == 'office'), guardia anti-auto-bloqueo, no delete, no
//     escalada por JWT y compatibilidad operativa del admin en operations/**.
//
// Uso, con el emulador corriendo (tool/t113_emulador.ps1 -Proyecto demo-t149
// -Puerto 8284):
//
//     node tool/t149_reglas.mjs [puerto] [proyecto-demo] [reglas]
//
// Contra docs/T130-firestore.rules.propuesta los casos nuevos que esperan
// «permitido» deben fallar (prueba roja). Borra los datos del emulador al
// empezar. Sale con 0 si todos los casos dieron lo esperado, 1 si alguno falla.

import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const port = Number(process.argv[2] ?? 8284);
const project = process.argv[3] ?? 'demo-t149';
if (!project.startsWith('demo-')) {
  console.error('Solo se prueba contra un proyecto demo- del emulador.');
  process.exit(2);
}
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const rulesFile = process.argv[4]
  ? resolve(process.argv[4])
  : join(root, 'docs', 'T149-firestore.rules.propuesta');
const host = `http://127.0.0.1:${port}`;
const dbPath = `projects/${project}/databases/(default)/documents`;
const base = `${host}/v1/${dbPath}`;

// ------------------------------------------------------------ identidades
const DOCK = 'uid-muelle-t149';
const OFFICE = 'uid-oficina-t149';
const ADMIN = 'uid-admin-t149';
const INACTIVE = 'uid-inactivo-t149';
const INACTIVE_ADMIN = 'uid-admin-inactivo-t149';
const LEGACY = 'uid-legacy-t149';
const STRANGER = 'uid-sin-lista-t149';

const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
function token(uid, claims = {}) {
  const now = Math.floor(Date.now() / 1000);
  return `${b64({ alg: 'none', typ: 'JWT' })}.${b64({
    iss: `https://securetoken.google.com/${project}`, aud: project,
    auth_time: now, iat: now, exp: now + 3600, sub: uid, user_id: uid,
    firebase: { sign_in_provider: 'password', identities: {} }, ...claims,
  })}.`;
}

// ------------------------------------------------------- valores de Firestore
const ts = (date) => ({ __ts: date.toISOString() });
function value(v) {
  if (v === null) return { nullValue: null };
  if (v?.__ts) return { timestampValue: v.__ts };
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(value) } };
  return { mapValue: { fields: fields(v) } };
}
const fields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, value(v)]));

// --------------------------------------------------------------- peticiones
async function call(method, url, who, body) {
  const headers = { 'Content-Type': 'application/json' };
  if (who === 'owner') headers.Authorization = 'Bearer owner';
  else if (who?.uid) headers.Authorization = `Bearer ${token(who.uid, who.claims)}`;
  else if (who) headers.Authorization = `Bearer ${token(who)}`;
  const res = await fetch(url, { method, headers, body: body ? JSON.stringify(body) : undefined });
  return { ok: res.ok, status: res.status, text: await res.text() };
}

function commit(who, writes) {
  return call('POST', `${base}:commit`, who, {
    writes: writes.map((w) => {
      if (w.delete) return { delete: `${dbPath}/${w.delete}` };
      const write = { update: { name: `${dbPath}/${w.path}`, fields: fields(w.data) } };
      if (w.mask) write.updateMask = { fieldPaths: w.mask };
      if (w.server?.length) {
        write.updateTransforms = w.server.map((f) => ({ fieldPath: f, setToServerValue: 'REQUEST_TIME' }));
      }
      return write;
    }),
  });
}
const get = (who, path) => call('GET', `${base}/${path}`, who);

// ------------------------------------------------------------- documentos
function portColorsDoc(uid, slots, extra = {}) {
  const data = {
    schema: 1,
    slots,
    updatedBy: uid,
    ...extra.data,
  };
  for (const k of extra.drop ?? []) delete data[k];
  return {
    path: extra.path ?? 'config/port_colors',
    data,
    server: extra.noServer ? [] : ['updatedAt'],
  };
}

function authorizedDoc(actorUid, targetUid, {
  name = 'Operador Prueba',
  role = 'dock',
  active = true,
  admin = false,
  extra = {},
  noServer = false,
} = {}) {
  const data = {
    name,
    role,
    active,
    admin,
    updatedBy: actorUid,
    ...extra,
  };
  return {
    path: `authorized/${targetUid}`,
    data,
    server: noServer ? [] : ['updatedAt'],
  };
}

const sha = 'a'.repeat(64);
const deviceId = randomUUID();
let sequence = 0;

function operationDoc(uid, id) {
  return {
    path: `operations/${id}`,
    data: {
      id, schema: 1, vessel: 'BUQUE T149', voyage: 'V-T149', portOfCall: 'GTSTC',
      status: 'open', createdBy: uid, profile: { vesselName: 'BUQUE T149' },
      sources: { loading_baplie: { fileName: 'plan.edi', sha256: sha, parts: 1, length: 8 } },
    },
    server: ['createdAt'],
  };
}
function sourceDoc(uid, op) {
  return {
    path: `operations/${op}/sources/loading_baplie-0`,
    data: {
      id: 'loading_baplie-0', kind: 'loading_baplie', sha256: sha,
      part: 0, parts: 1, content: 'UNB+UNOA', createdBy: uid,
    },
    server: ['createdAt'],
  };
}
function changePositionMov(uid, op) {
  const id = randomUUID();
  return {
    path: `operations/${op}/movements/${id}`,
    data: {
      id, schema: 1, operationId: op, type: 'change_position', target: null,
      payload: {
        changes: [{ target: 'C:TSTU1490001', from: '0140102', to: '0140104' }],
        reason: 'Ajuste de admin',
      },
      author: { uid, name: 'Admin', role: 'office' },
      deviceId, sequence: ++sequence, createdAt: ts(new Date()),
    },
    server: ['receivedAt'],
  };
}

// ------------------------------------------------------------------ batería
const results = [];
const limitHits = [];
async function expect(group, name, allowed, request) {
  const res = await request;
  const hitLimit = res.text.includes('maximum of 1000 expressions') ||
    /document access|access calls|exceeded.*(get|exists|getAfter)/i.test(res.text);
  if (hitLimit) limitHits.push({ group, name, text: res.text.replace(/\s+/g, ' ').slice(0, 240) });
  const pass = res.ok === allowed && !hitLimit;
  results.push({ group, name, allowed, got: res.ok, pass, status: res.status });
  console.log(`${pass ? 'PASA ' : 'FALLA'} · ${group} · ${name} · esperado ${allowed ? 'permitido' : 'denegado'}, ${res.ok ? 'permitido' : `denegado (${res.status})`}`);
  if ((process.env.T149_DETALLE && !res.ok) || (!pass && !res.ok)) {
    console.log(`        ${res.text.replace(/\s+/g, ' ').slice(0, 260)}`);
  }
  return res;
}

async function main() {
  const rules = readFileSync(rulesFile, 'utf8');
  const loaded = await call('PUT', `${host}/emulator/v1/projects/${project}:securityRules`, null,
    { rules: { files: [{ name: 'firestore.rules', content: rules }] } });
  if (!loaded.ok) throw new Error(`No se cargaron las reglas: ${loaded.status} ${loaded.text}`);
  await call('DELETE', `${host}/emulator/v1/projects/${project}/databases/(default)/documents`, null);

  const seeded = await commit('owner', [
    { path: `authorized/${DOCK}`, data: { role: 'dock', name: 'Muelle', active: true } },
    { path: `authorized/${OFFICE}`, data: { role: 'office', name: 'Oficina', active: true } },
    { path: `authorized/${ADMIN}`, data: { role: 'office', name: 'Admin', active: true, admin: true } },
    { path: `authorized/${INACTIVE}`, data: { role: 'office', name: 'Inactivo', active: false } },
    { path: `authorized/${INACTIVE_ADMIN}`, data: { role: 'office', name: 'Admin Inactivo', active: false, admin: true } },
    // Documento legacy de 3 campos (como los sembrados antes de T-149).
    { path: `authorized/${LEGACY}`, data: { role: 'dock', name: 'Legacy Muelle', active: true } },
  ]);
  if (!seeded.ok) throw new Error(`No se sembró la lista: ${seeded.text}`);

  // =========================================================================
  // A · T-115 config/port_colors (23 casos)
  // =========================================================================
  await expect('T-115', 'oficina crea config/port_colors con 2 ranuras válidas (15 y 16)', true,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'MXVER', 16: 'PABLB' })]));
  await expect('T-115', 'admin actualiza config/port_colors agregando ranura 23 con código alfanumérico (US234)', true,
    commit(ADMIN, [portColorsDoc(ADMIN, { 15: 'MXVER', 16: 'PABLB', 23: 'US234' })]));
  await expect('T-115', 'oficina llena las 9 ranuras (15..23) sin rebasar el límite de expresiones', true,
    commit(OFFICE, [portColorsDoc(OFFICE, {
      15: 'MXVER', 16: 'PABLB', 17: 'NLRTM', 18: 'DEHAM', 19: 'BEANR',
      20: 'ESALG', 21: 'USSAV', 22: 'USMIA', 23: 'CRLIO',
    })]));
  await expect('T-115', 'oficina libera todas las ranuras (slots vacío)', true,
    commit(OFFICE, [portColorsDoc(OFFICE, {})]));
  await expect('T-115', 'muelle lee config/port_colors (get)', true,
    get(DOCK, 'config/port_colors'));
  await expect('T-115', 'muelle no escribe config/port_colors', false,
    commit(DOCK, [portColorsDoc(DOCK, { 15: 'MXVER' })]));
  await expect('T-115', 'cuenta inactiva no lee config/port_colors', false,
    get(INACTIVE, 'config/port_colors'));
  await expect('T-115', 'cuenta inactiva no escribe config/port_colors', false,
    commit(INACTIVE, [portColorsDoc(INACTIVE, { 15: 'MXVER' })]));
  await expect('T-115', 'cuenta fuera de lista no lee config/port_colors', false,
    get(STRANGER, 'config/port_colors'));
  await expect('T-115', 'sin sesión no lee config/port_colors', false,
    get(null, 'config/port_colors'));
  await expect('T-115', 'oficina no lista la colección config', false,
    get(OFFICE, 'config'));
  await expect('T-115', 'oficina no escribe otro documento config/otro', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'MXVER' }, { path: 'config/otro' })]));
  await expect('T-115', 'oficina no borra config/port_colors', false,
    commit(OFFICE, [{ delete: 'config/port_colors' }]));
  await expect('T-115', 'ranura fuera de rango (14), no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 14: 'MXVER' })]));
  await expect('T-115', 'ranura fuera de rango (24), no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 24: 'MXVER' })]));
  await expect('T-115', 'puerto fijo (GTSTC) en ranura libre, no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'GTSTC' })]));
  await expect('T-115', 'puerto fijo (JMKIN) en ranura libre, no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 23: 'JMKIN' })]));
  await expect('T-115', 'mismo puerto duplicado en dos ranuras (15 y 16), no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'MXVER', 16: 'MXVER' })]));
  await expect('T-115', 'código de convenio XX (XXVSL), no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'XXVSL' })]));
  await expect('T-115', 'código con forma inválida (minúsculas / corto / numérico), no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'mxver' })]));
  await expect('T-115', 'campo extra en config/port_colors, no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'MXVER' }, { data: { extra: true } })]));
  await expect('T-115', 'suplantación de updatedBy, no', false,
    commit(OFFICE, [portColorsDoc(DOCK, { 15: 'MXVER' })]));
  await expect('T-115', 'updatedAt de cliente sin REQUEST_TIME, no', false,
    commit(OFFICE, [portColorsDoc(OFFICE, { 15: 'MXVER' }, { noServer: true, data: { updatedAt: ts(new Date()) } })]));

  // =========================================================================
  // B · T-149 authorized/{uid} y rol de administrador (30 casos)
  // =========================================================================
  await expect('T-149', 'admin lista la colección authorized/', true,
    get(ADMIN, 'authorized'));
  await expect('T-149', 'admin lee authorized de otro usuario (get)', true,
    get(ADMIN, `authorized/${DOCK}`));
  const NEW_DOCK = 'uid-nuevo-muelle-1';
  const NEW_OFFICE = 'uid-nueva-oficina-1';
  const NEW_ADMIN = 'uid-nuevo-admin-2';
  await expect('T-149', 'admin autoriza nuevo UID como muelle (dock, admin: false)', true,
    commit(ADMIN, [authorizedDoc(ADMIN, NEW_DOCK, { name: 'Tarjador Nuevo', role: 'dock', active: true, admin: false })]));
  await expect('T-149', 'admin autoriza nuevo UID como oficina (office, admin: false)', true,
    commit(ADMIN, [authorizedDoc(ADMIN, NEW_OFFICE, { name: 'Planificador Nuevo', role: 'office', active: true, admin: false })]));
  await expect('T-149', 'admin autoriza nuevo UID como segundo administrador (office, admin: true)', true,
    commit(ADMIN, [authorizedDoc(ADMIN, NEW_ADMIN, { name: 'Admin Dos', role: 'office', active: true, admin: true })]));
  await expect('T-149', 'admin desactiva a un muelle (active: false)', true,
    commit(ADMIN, [authorizedDoc(ADMIN, NEW_DOCK, { name: 'Tarjador Nuevo', role: 'dock', active: false, admin: false })]));
  await expect('T-149', 'admin reactiva y asciende a oficina al usuario desactivado', true,
    commit(ADMIN, [authorizedDoc(ADMIN, NEW_DOCK, { name: 'Tarjador Promovido', role: 'office', active: true, admin: false })]));
  await expect('T-149', 'admin actualiza un documento legacy de 3 campos al esquema de 6 campos', true,
    commit(ADMIN, [authorizedDoc(ADMIN, LEGACY, { name: 'Legacy Actualizado', role: 'office', active: true, admin: false })]));
  await expect('T-149', 'admin edita solo su propio nombre manteniendo active/office/admin', true,
    commit(ADMIN, [authorizedDoc(ADMIN, ADMIN, { name: 'Admin Principal', role: 'office', active: true, admin: true })]));

  // Guardias anti-bloqueo y consistencia
  await expect('T-149', 'anti-bloqueo: admin no puede desactivarse a sí mismo', false,
    commit(ADMIN, [authorizedDoc(ADMIN, ADMIN, { name: 'Admin Principal', role: 'office', active: false, admin: true })]));
  await expect('T-149', 'anti-bloqueo: admin no puede quitarse admin a sí mismo', false,
    commit(ADMIN, [authorizedDoc(ADMIN, ADMIN, { name: 'Admin Principal', role: 'office', active: true, admin: false })]));
  await expect('T-149', 'anti-bloqueo: admin no puede cambiarse a rol dock a sí mismo', false,
    commit(ADMIN, [authorizedDoc(ADMIN, ADMIN, { name: 'Admin Principal', role: 'dock', active: true, admin: false })]));
  await expect('T-149', 'consistencia: no se permite role dock con admin true', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-mal-rol-1', { name: 'Raro', role: 'dock', active: true, admin: true })]));
  await expect('T-149', 'no borrado: ni el admin puede borrar authorized/{uid}', false,
    commit(ADMIN, [{ delete: `authorized/${NEW_DOCK}` }]));

  // Escalada de privilegios y JWT
  await expect('T-149', 'oficina (sin admin) no lista authorized/', false,
    get(OFFICE, 'authorized'));
  await expect('T-149', 'oficina (sin admin) no lee authorized ajeno', false,
    get(OFFICE, `authorized/${DOCK}`));
  await expect('T-149', 'oficina (sin admin) no se auto-promueve a admin', false,
    commit(OFFICE, [authorizedDoc(OFFICE, OFFICE, { name: 'Oficina', role: 'office', active: true, admin: true })]));
  await expect('T-149', 'muelle no se auto-promueve a admin', false,
    commit(DOCK, [authorizedDoc(DOCK, DOCK, { name: 'Muelle', role: 'office', active: true, admin: true })]));
  await expect('T-149', 'admin inactivo (active: false) no lista ni se reactiva', false,
    commit(INACTIVE_ADMIN, [authorizedDoc(INACTIVE_ADMIN, INACTIVE_ADMIN, { name: 'Admin Inactivo', role: 'office', active: true, admin: true })]));
  await expect('T-149', 'oficina con claim JWT {admin: true} no lista authorized/', false,
    get({ uid: OFFICE, claims: { role: 'office', admin: true } }, 'authorized'));
  await expect('T-149', 'oficina con claim JWT {admin: true} no escribe en authorized/', false,
    commit({ uid: OFFICE, claims: { role: 'office', admin: true } },
      [authorizedDoc(OFFICE, 'uid-colado-1', { name: 'Colado', role: 'dock', active: true, admin: false })]));

  // Higiene, PII y validación de campos
  await expect('T-149', 'no PII: no admite campo email en authorized/{uid}', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-con-email', { name: 'Con Correo', role: 'dock', active: true, admin: false, extra: { email: 'x@ejemplo.test' } })]));
  await expect('T-149', 'validación: name de solo espacios, no', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-nombre-vacio', { name: '   ', role: 'dock', active: true, admin: false })]));
  await expect('T-149', 'validación: name de 81 caracteres, no', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-nombre-largo', { name: 'A'.repeat(81), role: 'dock', active: true, admin: false })]));
  await expect('T-149', 'validación: role distinto de dock/office (p. ej. admin), no', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-rol-admin', { name: 'Rol Viejo', role: 'admin', active: true, admin: true })]));
  await expect('T-149', 'validación: updatedBy suplantado, no', false,
    commit(ADMIN, [authorizedDoc(OFFICE, 'uid-suplantado', { name: 'Suplantado', role: 'dock', active: true, admin: false })]));
  await expect('T-149', 'validación: updatedAt sin REQUEST_TIME, no', false,
    commit(ADMIN, [authorizedDoc(ADMIN, 'uid-sin-ts', { name: 'Sin Hora', role: 'dock', active: true, admin: false, noServer: true, extra: { updatedAt: ts(new Date()) } })]));

  // Compatibilidad operativa del admin en operations/** (D2 Opción A)
  const opAdmin = randomUUID();
  await expect('T-149', 'operación como admin: publica operación, aprueba cambio y cierra', true,
    commit(ADMIN, [operationDoc(ADMIN, opAdmin), sourceDoc(ADMIN, opAdmin)]));
  await expect('T-149', 'operación como admin: registra change_position como oficina', true,
    commit(ADMIN, [changePositionMov(ADMIN, opAdmin)]));
  await expect('T-149', 'operación como admin: cierra operación', true,
    commit(ADMIN, [{ path: `operations/${opAdmin}`, data: { status: 'closed', closedBy: ADMIN }, mask: ['status', 'closedBy', 'closedAt'], server: ['closedAt'] }]));

  const passed = results.filter((r) => r.pass).length;
  if (limitHits.length > 0) {
    console.log(`\nALERTA · Se alcanzó límite de expresiones o accesos en ${limitHits.length} caso(s):`);
    for (const h of limitHits) console.log(`  ${h.group} · ${h.name}: ${h.text}`);
  } else {
    console.log('\nNingún caso tocó el límite de 1000 expresiones ni el de accesos a documentos.');
  }
  console.log(`Resultado: ${passed} de ${results.length} casos dieron lo esperado` +
    ` · reglas: ${rulesFile.replace(root, '.')} · emulador ${host} · proyecto ${project}`);
  process.exit(passed === results.length ? 0 : 1);
}

main().catch((error) => { console.error(error); process.exit(1); });
