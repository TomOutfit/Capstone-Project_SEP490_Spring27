import { PrismaClient, UserRole } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

const DEFAULT_DEV_PASSWORD = 'Password@123';

async function main() {
  const passwordHash = await bcrypt.hash(DEFAULT_DEV_PASSWORD, 10);

  const seedUsers = [
    {
      email: 'admin@kocsync.vn',
      fullName: 'KOC-Sync System Admin',
      role: UserRole.ADMIN,
    },
    {
      email: 'brand@kocsync.vn',
      fullName: 'Minh Anh (Brand Manager)',
      role: UserRole.BRAND_MANAGER,
    },
    {
      email: 'staff@kocsync.vn',
      fullName: 'Hoang Nam (Campaign Staff)',
      role: UserRole.CAMPAIGN_STAFF,
    },
    {
      email: 'koc@kocsync.vn',
      fullName: 'Linh Chi (Beauty KOC)',
      role: UserRole.KOC,
    },
  ];

  for (const item of seedUsers) {
    const user = await prisma.user.upsert({
      where: { email: item.email },
      update: {
        fullName: item.fullName,
        role: item.role,
        isActive: true,
      },
      create: {
        email: item.email,
        fullName: item.fullName,
        passwordHash,
        role: item.role,
        isActive: true,
      },
    });

    if (item.role === UserRole.KOC) {
      await prisma.kocProfile.upsert({
        where: { userId: user.id },
        update: {},
        create: {
          userId: user.id,
          handleTiktok: '@linhchi.beauty',
          niche: 'Beauty & Skincare',
          followersCount: 85000,
          engagementRate: 6.45,
          bankBin: '970436',
          bankAccount: '1012345678',
        },
      });
    }
  }

  console.log('Seeded 4 role accounts successfully (default password: Password@123).');
}

main()
  .catch((error) => {
    console.error('Failed to seed database:', error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
