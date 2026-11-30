// Reejecución de CP-14 sobre base scratch (DT-24).
// Uso:
//   export DB_ROOT_PASSWORD='<credencial de desarrollo>'
//   node aevidencias/sistema/comandos/qa-cp14.mjs
// Variables opcionales: QA_BASE (default http://localhost:3001), QA_DB
// (default bodega_valenur_cp14), QA_PASS (contraseña de prueba de los usuarios QA).
// No imprime tokens ni escribe secretos en el resultado.

import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';

const BASE = process.env.QA_BASE || 'http://localhost:3001';
const DB = process.env.QA_DB || 'bodega_valenur_cp14';
const PASS = process.env.QA_PASS || 'QaPass123!';
const DB_PASS = process.env.DB_ROOT_PASSWORD;
const OUT = process.env.QA_OUT || new URL('./qa-cp14-resultados.json', import.meta.url);

if (!DB_PASS) {
  console.error('Falta DB_ROOT_PASSWORD (credencial de desarrollo de MariaDB).');
  process.exit(1);
}

const db = (sql) => execFileSync('docker',
  ['exec', '-i', 'bodega-db', 'mariadb', '-uroot', `-p${DB_PASS}`, '-N', DB, '-e', sql],
  { encoding: 'utf8' }).trim();

async function api(method, path, { token, body } = {}) {
  const headers = {};
  if (token) headers.Cookie = `token=${token}`;
  let payload;
  if (body !== undefined) {
    headers['content-type'] = 'application/json';
    payload = JSON.stringify(body);
  }
  const res = await fetch(BASE + path, { method, headers, body: payload });
  const raw = await res.text();
  let data = raw;
  try { data = JSON.parse(raw); } catch { /* texto plano */ }
  return { status: res.status, data, raw: raw.slice(0, 500), cookie: res.headers.get('set-cookie') || '' };
}

const tokenOf = (r) => /(?:^|,\s*)token=([^;]+)/.exec(r.cookie || '')?.[1] ?? null;
const orderIdOf = (r) => Number(/"id_order"\s*:\s*(\d+)/.exec(r.raw)?.[1] ?? 0);
const stockOf = () => Number(db('SELECT stock FROM tb_products WHERE id_prod=2'));
const movementsOf = () => Number(db('SELECT COUNT(*) FROM tb_warehouse_movements'));
const statusOf = (id) => db(`SELECT os.status_name FROM tb_orders o JOIN tb_order_status os
  ON o.order_status_id=os.id_status WHERE o.id_order=${id}`);

async function login(email) {
  const r = await api('POST', '/api/login', { body: { identifier: email, password: PASS } });
  if (r.status !== 200) throw new Error(`Login fallido para ${email}: HTTP ${r.status}`);
  return tokenOf(r);
}

async function createApprovedOrder(tokens) {
  const created = await api('POST', '/api/orders', {
    token: tokens.cliente,
    body: { products: [{ id: 2, quantity: 1 }], department: 4 },
  });
  const id = orderIdOf(created);
  if (!id) throw new Error(`No se pudo obtener el id del pedido: ${created.raw}`);
  const approved = await api('PATCH', `/api/orders/${id}/status`, {
    token: tokens.revisor,
    body: {
      status: 'Aprobada',
      description: 'Aprobación QA para reejecución de CP-14',
      products: [{ productId: 2, approvedQuantity: 1 }],
    },
  });
  return { id, created: created.status, approved: approved.status };
}

async function run() {
  const tokens = {
    cliente: await login('qa.cp14.cliente@example.test'),
    revisor: await login('qa.cp14.revisor@example.test'),
    bodega: await login('qa.cp14.bodega@example.test'),
  };

  // Variante A: endpoint histórico del caso (PATCH /orders/:id/confirm).
  const aStockBefore = stockOf();
  const aMvBefore = movementsOf();
  const a = await createApprovedOrder(tokens);
  a.deliver = (await api('PATCH', `/api/orders/${a.id}/confirm`, {
    token: tokens.bodega,
    body: {
      status: 'Entregada',
      description: 'Entrega QA CP14 endpoint historico',
      products: [{ productId: 2, deliveredQuantity: 1 }],
    },
  })).status;
  const variantA = {
    endpoint: 'PATCH /api/orders/:id/confirm',
    orderId: a.id,
    crear: a.created,
    aprobar: a.approved,
    entregar: a.deliver,
    estadoFinal: statusOf(a.id),
    stock: `${aStockBefore}→${stockOf()}`,
    movimientos: `${aMvBefore}→${movementsOf()}`,
  };
  variantA.resultado = variantA.estadoFinal === 'Entregada' && movementsOf() > aMvBefore
    ? 'Aprobado' : 'Fallido';

  // Reestablecer el fixture: queda una sola unidad con stock para la variante B.
  db('UPDATE tb_products SET stock=1 WHERE id_prod=2');

  // Variante B: flujo vigente de entrega parcial (PATCH /orders/:id/delivery).
  const bStockBefore = stockOf();
  const bMvBefore = movementsOf();
  const b = await createApprovedOrder(tokens);
  const detail = await api('GET', `/api/orders/${b.id}`, { token: tokens.cliente });
  const orderProductId = Number(detail.data?.products?.[0]?.orderProductId ?? 0);
  if (!orderProductId) throw new Error(`Sin orderProductId en el detalle: ${detail.raw}`);
  b.deliver = (await api('PATCH', `/api/orders/${b.id}/delivery`, {
    token: tokens.bodega,
    body: {
      notes: 'CP-14 reejecución sobre flujo vigente',
      items: [{ orderProductId, quantity: 1 }],
    },
  })).status;
  const variantB = {
    endpoint: 'PATCH /api/orders/:id/delivery',
    orderId: b.id,
    orderProductId,
    crear: b.created,
    aprobar: b.approved,
    entregar: b.deliver,
    estadoFinal: statusOf(b.id),
    stock: `${bStockBefore}→${stockOf()}`,
    movimientos: `${bMvBefore}→${movementsOf()}`,
  };
  variantB.resultado = variantB.estadoFinal === 'Entregada' && movementsOf() > bMvBefore
    ? 'Aprobado' : 'Fallido';

  const resultado = {
    fecha: new Date().toISOString(),
    base: BASE,
    bd: DB,
    producto: { id: 2, nombre: 'Aplicado de Acondicionador de Bambú' },
    usuarios: ['qa.cp14.cliente@example.test (Cliente)',
      'qa.cp14.revisor@example.test (Revisor)',
      'qa.cp14.bodega@example.test (Bodeguero)'],
    varianteA: variantA,
    varianteB: variantB,
    conclusion: variantA.resultado === 'Aprobado'
      ? 'El endpoint histórico ya registra movimiento de bodega.'
      : 'El endpoint histórico /confirm sigue sin registrar movimiento de bodega; el FIX de DT-24 está en /delivery.',
  };

  writeFileSync(OUT, JSON.stringify(resultado, null, 2) + '\n');
  console.log(JSON.stringify(resultado, null, 2));
}

run().catch((error) => {
  console.error(`Error de ejecución: ${error.message}`);
  process.exit(1);
});
