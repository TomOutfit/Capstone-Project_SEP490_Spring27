import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/auth/public.decorator';
import { PrismaService } from '../../common/prisma/prisma.service';

@ApiTags('Health')
@Controller('health')
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Public()
  @Get()
  @ApiOperation({ summary: 'Health check for API service and PostgreSQL database' })
  async check() {
    const dbConnected = await this.prisma.isHealthy();
    return {
      status: dbConnected ? 'ok' : 'degraded',
      service: 'koc-sync-api',
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.floor(process.uptime()),
      database: dbConnected ? 'connected' : 'disconnected',
    };
  }
}
