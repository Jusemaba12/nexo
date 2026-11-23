// Filas de un PDF con texto: pdf.js da cada trozo con su posición; se
// agrupan por altura y se ordenan de izquierda a derecha. El worker se carga
// en el mismo hilo porque en Edge Functions no hay Web Workers.
import 'pdfjs-dist/legacy/build/pdf.worker.mjs';
import { getDocument } from 'pdfjs-dist/legacy/build/pdf.mjs';
import type { StatementLine } from './statement.ts';

interface Piece {
  readonly x: number;
  readonly y: number;
  readonly text: string;
}

/** Trozos de la misma altura (±2 puntos) forman una fila. */
export function piecesToLines(pieces: readonly Piece[]): StatementLine[] {
  const rows: Array<{ y: number; pieces: Piece[] }> = [];
  for (const piece of [...pieces].sort((a, b) => b.y - a.y)) {
    const row = rows.find((r) => Math.abs(r.y - piece.y) <= 2);
    if (row) row.pieces.push(piece);
    else rows.push({ y: piece.y, pieces: [piece] });
  }
  return rows.map((r) =>
    r.pieces.sort((a, b) => a.x - b.x).map((p) => p.text.trim())
  );
}

export async function pdfLines(data: Uint8Array): Promise<StatementLine[]> {
  const doc = await getDocument({
    data,
    useSystemFonts: false,
    isEvalSupported: false,
  }).promise;
  const lines: StatementLine[] = [];
  for (let number = 1; number <= doc.numPages; number++) {
    const page = await doc.getPage(number);
    const pieces: Piece[] = [];
    for (const item of (await page.getTextContent()).items) {
      if (!('str' in item) || item.str.trim() === '') continue;
      pieces.push({ x: item.transform[4], y: item.transform[5], text: item.str });
    }
    lines.push(...piecesToLines(pieces));
  }
  return lines;
}
