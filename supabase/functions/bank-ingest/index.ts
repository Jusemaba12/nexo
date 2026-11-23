// bank-ingest: recibe las alertas del banco que envía el script de Google
// Apps Script del titular (especificación §12.1). Autenticación con el
// encabezado x-sync-key, cuya huella SHA-256 está en email_sync_keys; por eso
// se publica sin verificación de JWT (--no-verify-jwt).

import { createClient } from '@supabase/supabase-js';
import { handle, type IngestResult } from './handler.ts';

const admin = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  { auth: { persistSession: false } },
);

Deno.serve((request) =>
  handle(request, async (input): Promise<IngestResult> => {
    const { data, error } = await admin.rpc('ingest_bank_email', {
      p_key_hash: input.keyHash,
      p_message_id: input.messageId,
      p_sender: input.sender,
      p_received_at: input.receivedAt,
      p_sentence: input.sentence,
      p_parsed: input.parsed,
    });
    if (error) {
      if (error.message === 'invalid_key') return { error: 'invalid_key' };
      console.error('ingest_bank_email', error.message);
      return { error: 'failed' };
    }
    const row = data as { status: string; duplicate: boolean };
    return {
      status: row.status as 'posted' | 'unparsed' | 'no_account' | 'ignored',
      duplicate: row.duplicate,
    };
  })
);
