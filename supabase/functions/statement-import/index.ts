// statement-import: vista previa de un extracto en PDF (especificación §12.2).
// Se publica con verificación de JWT: solo la llaman personas con sesión.

import { pdfLines } from '../_shared/statements/pdf_lines.ts';
import { handle } from './handler.ts';

Deno.serve((request) => handle(request, pdfLines));
