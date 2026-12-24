import { describe, expect, it } from '@jest/globals';

import { formatBRLFromCents } from './money';

describe('formatBRLFromCents', () => {
  it('formats positive integer cents using pt-BR currency conventions', () => {
    expect(formatBRLFromCents(102050)).toContain('1.020,50');
  });

  it('supports negative net values', () => {
    expect(formatBRLFromCents(-250).replace(/\u00a0/g, ' ')).toContain('-R$ 2,50');
  });

  it('rejects non-integer or unsafe monetary values', () => {
    expect(() => formatBRLFromCents(1.25)).toThrow(RangeError);
    expect(() => formatBRLFromCents(Number.MAX_SAFE_INTEGER + 1)).toThrow(RangeError);
  });
});
