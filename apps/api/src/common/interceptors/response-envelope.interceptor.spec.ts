import { serializeBigInt } from './response-envelope.interceptor';

describe('serializeBigInt', () => {
  it('converts nested BigInt fields to strings while preserving Date and primitives', () => {
    const now = new Date('2026-12-19T00:00:00.000Z');
    const input = {
      id: BigInt('9007199254740993'),
      nested: { fileSizeBytes: BigInt(104857600) },
      items: [BigInt(1), 'ok', null],
      createdAt: now,
    };

    const output = serializeBigInt(input);
    expect(output).toEqual({
      id: '9007199254740993',
      nested: { fileSizeBytes: '104857600' },
      items: ['1', 'ok', null],
      createdAt: now,
    });
    expect(() => JSON.stringify(output)).not.toThrow();
  });
});
