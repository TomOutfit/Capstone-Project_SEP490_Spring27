import { PrismaService } from '../../common/prisma/prisma.service';
import { HealthController } from './health.controller';

describe('HealthController (FUNC-CORE-01)', () => {
  it('returns status ok when PostgreSQL is reachable', async () => {
    const prisma = { isHealthy: jest.fn().mockResolvedValue(true) } as unknown as PrismaService;
    const controller = new HealthController(prisma);

    const res = await controller.check();
    expect(res.status).toBe('ok');
    expect(res.database).toBe('connected');
    expect(res.service).toBe('koc-sync-api');
  });

  it('returns status degraded when PostgreSQL is unreachable', async () => {
    const prisma = { isHealthy: jest.fn().mockResolvedValue(false) } as unknown as PrismaService;
    const controller = new HealthController(prisma);

    const res = await controller.check();
    expect(res.status).toBe('degraded');
    expect(res.database).toBe('disconnected');
  });
});
