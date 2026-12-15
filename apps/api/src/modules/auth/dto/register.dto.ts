import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { IsEmail, IsIn, IsNotEmpty, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

const SELF_REGISTER_ROLES = [
  UserRole.KOC,
  UserRole.BRAND_MANAGER,
  UserRole.CAMPAIGN_STAFF,
] as const;

export class RegisterDto {
  @ApiProperty({ example: 'Nguyen Linh Chi', maxLength: 120 })
  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  fullName!: string;

  @ApiProperty({ example: 'linhchi@kocsync.vn', maxLength: 150 })
  @IsEmail()
  @MaxLength(150)
  email!: string;

  @ApiProperty({ example: 'Password@123', minLength: 8 })
  @IsString()
  @MinLength(8)
  @MaxLength(128)
  password!: string;

  @ApiPropertyOptional({
    enum: SELF_REGISTER_ROLES,
    default: UserRole.KOC,
    description: 'Self-registration supports KOC, BRAND_MANAGER, or CAMPAIGN_STAFF (ADMIN is seeded/assigned only)',
  })
  @IsOptional()
  @IsIn(SELF_REGISTER_ROLES)
  role?: (typeof SELF_REGISTER_ROLES)[number];
}
