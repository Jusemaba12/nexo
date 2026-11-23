import { assertEquals } from 'jsr:@std/assert@1.0.13';
import { handle, type IngestInput, type IngestResult } from './handler.ts';

const KEY = 'nexo_' + 'ab'.repeat(24);
const SENDER = 'Alertas y Notificaciones <alertasynotificaciones@ayn.notificacionesbancolombia.com>';
const PURCHASE = '| Bancolombia: Compraste $45.900,00 en TIENDAS ARA con tu T.Deb *5678, el 12/11/2026 a las 19:38. Si tienes dudas, encuentranos aqui |';

function request(body: unknown, key = KEY): Request {
  return new Request('https://example.test/bank-ingest', {
    method: 'POST',
    headers: { 'x-sync-key': key, 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });
}

function recorder(result: IngestResult = { status: 'posted', duplicate: false }) {
  const calls: IngestInput[] = [];
  return {
    calls,
    ingest: (input: IngestInput) => {
      calls.push(input);
      return Promise.resolve(result);
    },
  };
}

Deno.test('sin clave válida no entra nada', async () => {
  const r = recorder();
  const response = await handle(request({ messages: [] }, 'otra'), r.ingest);
  assertEquals(response.status, 401);
  assertEquals(r.calls.length, 0);
});

Deno.test('lee la alerta y entrega el movimiento con la huella de la clave', async () => {
  const r = recorder();
  const response = await handle(
    request({ messages: [{ id: 'm1', from: SENDER, subject: 'Alertas y Notificaciones', date: '2026-11-13T00:38:30Z', body: PURCHASE }] }),
    r.ingest,
  );
  assertEquals(response.status, 200);
  assertEquals(await response.json(), { results: [{ id: 'm1', status: 'posted' }] });
  assertEquals(r.calls.length, 1);
  assertEquals(r.calls[0].keyHash.length, 64);
  assertEquals(r.calls[0].keyHash.includes('nexo_'), false);
  assertEquals(r.calls[0].receivedAt, '2026-11-13T00:38:30.000Z');
  assertEquals(r.calls[0].parsed?.amount_cents, 4590000);
  assertEquals(r.calls[0].parsed?.card_digits, '5678');
});

Deno.test('un remitente que no es del banco se salta aunque imite el texto', async () => {
  const r = recorder();
  const response = await handle(
    request({ messages: [{ id: 'm2', from: 'alertas@phishing.test', subject: 'Alertas y Notificaciones', date: '', body: PURCHASE }] }),
    r.ingest,
  );
  assertEquals(await response.json(), { results: [{ id: 'm2', status: 'skipped' }] });
  assertEquals(r.calls.length, 0);
});

Deno.test('una alerta del banco que no se entiende va a revisión con su asunto', async () => {
  const r = recorder({ status: 'unparsed', duplicate: false });
  await handle(
    request({ messages: [{ id: 'm3', from: SENDER, subject: 'Alertas y Notificaciones', date: '', body: 'Tu clave dinámica es 000000' }] }),
    r.ingest,
  );
  assertEquals(r.calls[0].parsed, null);
  assertEquals(r.calls[0].sentence, 'Alertas y Notificaciones');
});

Deno.test('duplicados, demasiados mensajes y cuerpos inválidos', async () => {
  const dup = recorder({ status: 'posted', duplicate: true });
  const response = await handle(
    request({ messages: [{ id: 'm1', from: SENDER, subject: '', date: '', body: PURCHASE }] }),
    dup.ingest,
  );
  assertEquals(await response.json(), { results: [{ id: 'm1', status: 'duplicate' }] });

  const many = Array.from({ length: 51 }, (_, i) => ({ id: `m${i}`, from: SENDER, subject: '', date: '', body: '' }));
  assertEquals((await handle(request({ messages: many }), recorder().ingest)).status, 400);
  assertEquals((await handle(request({ nada: true }), recorder().ingest)).status, 400);
  assertEquals((await handle(request({ messages: [{ from: SENDER }] }), recorder().ingest)).status, 400);
});

Deno.test('si el servidor dice que la clave no sirve, responde 401', async () => {
  const r = recorder({ error: 'invalid_key' });
  const response = await handle(
    request({ messages: [{ id: 'm1', from: SENDER, subject: '', date: '', body: PURCHASE }] }),
    r.ingest,
  );
  assertEquals(response.status, 401);
});

Deno.test('OPTIONS responde para CORS y GET no se acepta', async () => {
  const options = await handle(new Request('https://example.test', { method: 'OPTIONS' }), recorder().ingest);
  assertEquals(options.status, 200);
  const get = await handle(new Request('https://example.test'), recorder().ingest);
  assertEquals(get.status, 405);
});
