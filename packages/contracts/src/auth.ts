import { UserRole } from './common';

export interface AuthUserDto {
  id: string;
  fullName: string;
  email: string;
  role: UserRole;
  avatarUrl: string | null;
  isActive: boolean;
  createdAt: string;
}

export interface RegisterRequestDto {
  fullName: string;
  email: string;
  password: string;
  role?: UserRole.KOC | UserRole.BRAND_MANAGER | UserRole.CAMPAIGN_STAFF;
}

export interface LoginRequestDto {
  email: string;
  password: string;
}

export interface RefreshTokenRequestDto {
  refreshToken: string;
}

export interface ChangePasswordRequestDto {
  currentPassword: string;
  newPassword: string;
}

export interface ForgotPasswordRequestDto {
  email: string;
}

export interface ForgotPasswordResponseDto {
  accepted: boolean;
  message: string;
}

export interface LogoutResponseDto {
  loggedOut: boolean;
}

export interface AuthTokensResponseDto {
  accessToken: string;
  refreshToken: string;
  expiresIn: string;
  user: AuthUserDto;
}

export interface HealthStatusDto {
  status: 'ok' | 'degraded';
  service: string;
  timestamp: string;
  uptimeSeconds: number;
  database: 'connected' | 'disconnected';
}
