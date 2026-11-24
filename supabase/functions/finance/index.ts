// finance: proyección del saldo y simulador de compras (§6.8, §7). Lee los
// datos con la sesión de quien llama (`projection_inputs` comprueba el
// hogar) y calcula con el núcleo de _shared/finance. Se publica con
// verificación de JWT.

import { createClient } from '@supabase/supabase-js';
import { handle } from './handler.ts';

Deno.serve((request) =>
  handle(request, async () => {
    const client = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      {
        auth: { persistSession: false },
        global: { headers: { Authorization: request.headers.get('Authorization') ?? '' } },
      },
    );
    const { data, error } = await client.rpc('projection_inputs');
    if (error) throw new Error(error.message);
    return data as Record<string, unknown>;
  })
);
