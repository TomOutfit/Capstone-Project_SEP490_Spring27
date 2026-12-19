import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { UserRole } from '@prisma/client';
import { RolesGuard } from './roles.guard';

describe('RolesGuard (RBAC 4 Roles)', () => {
  let reflector: Reflector;
  let guard: RolesGuard;

  beforeEach(() => {
    reflector = new Reflector();
    guard = new RolesGuard(reflector);
  });

  const mockContext = (role?: UserRole): ExecutionContext =>
    ({
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => ({
          user: role ? { id: 'u1', email: 'test@kocsync.vn', role } : undefined,
        }),
      }),
    }) as unknown as ExecutionContext;

  it('allows access when no @Roles metadata is required', () => {
    jest.spyOn(reflector, 'getAllAndOverride').mockReturnValue(undefined);
    expect(guard.canActivate(mockContext(UserRole.KOC))).toBe(true);
  });

  it('allows access when user role matches required roles', () => {
    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockReturnValue([UserRole.ADMIN, UserRole.BRAND_MANAGER]);
    expect(guard.canActivate(mockContext(UserRole.BRAND_MANAGER))).toBe(true);
  });

  it('throws ForbiddenException when KOC accesses ADMIN-only route', () => {
    jest.spyOn(reflector, 'getAllAndOverride').mockReturnValue([UserRole.ADMIN]);
    expect(() => guard.canActivate(mockContext(UserRole.KOC))).toThrow(ForbiddenException);
  });
});
