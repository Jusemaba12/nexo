import 'dart:convert';

/// Remitentes de las alertas de movimientos de Bancolombia. Los mismos que
/// acepta `bank-ingest` (`_shared/banks/bancolombia.ts`); el servidor vuelve a
/// comprobarlos.
const List<String> bancolombiaAlertSenders = <String>[
  'alertasynotificaciones@ayn.notificacionesbancolombia.com',
  'alertasynotificaciones@an.notificacionesbancolombia.com',
  'alertasynotificaciones@bancolombia.com.co',
];

/// Versión del script; súbela si cambia lo que hace.
const int bankAlertsScriptVersion = 1;

/// Script de Google Apps Script que se pega en el Gmail del titular. Cada 5
/// minutos busca las alertas del banco que no ha enviado y las manda a
/// [endpoint] con la clave [key]. Solo lee esos remitentes; no envía, borra
/// ni marca correos. Si el servidor no responde, no avanza y lo reintenta.
String bankAlertsScript({required String endpoint, required String key}) {
  final String senders = bancolombiaAlertSenders
      .map((String s) => 'from:$s')
      .join(' OR ');
  return '''
// NEXO · alertas de Bancolombia (v$bankAlertsScriptVersion)
// 1. Pega todo esto en un proyecto nuevo de script.google.com.
// 2. Elige la función «instalar» y pulsa Ejecutar. Acepta los permisos.
// Desde ahí corre solo cada 5 minutos. Solo lee los correos de alertas de
// Bancolombia; no envía, borra ni marca nada.

const NEXO_URL = ${jsonEncode(endpoint)};
const NEXO_KEY = ${jsonEncode(key)};
const BUSQUEDA = ${jsonEncode('($senders) newer_than:2d')};
const UN_DIA = 24 * 60 * 60 * 1000;

function instalar() {
  ScriptApp.getProjectTriggers().forEach(function (t) {
    if (t.getHandlerFunction() === 'enviarAlertas') ScriptApp.deleteTrigger(t);
  });
  ScriptApp.newTrigger('enviarAlertas').timeBased().everyMinutes(5).create();
  const props = PropertiesService.getScriptProperties();
  if (!props.getProperty('desde')) {
    props.setProperty('desde', String(Date.now() - UN_DIA));
  }
  enviarAlertas();
}

function enviarAlertas() {
  const props = PropertiesService.getScriptProperties();
  const desde = Number(props.getProperty('desde') || Date.now() - UN_DIA);
  const mensajes = [];
  GmailApp.search(BUSQUEDA, 0, 50).forEach(function (hilo) {
    hilo.getMessages().forEach(function (m) {
      if (m.getDate().getTime() <= desde) return;
      mensajes.push({
        id: m.getId(),
        from: m.getFrom(),
        subject: m.getSubject(),
        date: m.getDate().toISOString(),
        body: m.getPlainBody().slice(0, 20000),
      });
    });
  });
  if (mensajes.length === 0) return;
  mensajes.sort(function (a, b) { return a.date < b.date ? -1 : 1; });
  for (let i = 0; i < mensajes.length; i += 50) {
    const lote = mensajes.slice(i, i + 50);
    const respuesta = UrlFetchApp.fetch(NEXO_URL, {
      method: 'post',
      contentType: 'application/json',
      headers: { 'x-sync-key': NEXO_KEY },
      payload: JSON.stringify({ messages: lote }),
      muteHttpExceptions: true,
    });
    if (respuesta.getResponseCode() !== 200) {
      console.error('NEXO respondió ' + respuesta.getResponseCode() + ': ' +
        respuesta.getContentText());
      return;
    }
    const ultimo = new Date(lote[lote.length - 1].date).getTime();
    props.setProperty('desde', String(ultimo));
  }
}
''';
}
