import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, MaxLength } from 'class-validator';

export class ForgotPasswordDto {
  @ApiProperty({ example: 'koc@kocsync.vn', maxLength: 150 })
  @IsEmail()
  @MaxLength(150)
  email!: string;
}
