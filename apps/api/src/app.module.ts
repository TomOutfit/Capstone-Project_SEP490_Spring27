import { Module } from '@nestjs/common';
import { AuthModule } from './modules/auth/auth.module';
import { CampaignsModule } from './modules/campaigns/campaigns.module';
import { BookingsModule } from './modules/bookings/bookings.module';
import { VideosModule } from './modules/videos/videos.module';
import { RightsModule } from './modules/rights/rights.module';
import { AffiliateModule } from './modules/affiliate/affiliate.module';
import { PayoutsModule } from './modules/payouts/payouts.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { AiModule } from './modules/ai/ai.module';

@Module({
  imports: [
    AuthModule,
    CampaignsModule,
    BookingsModule,
    VideosModule,
    RightsModule,
    AffiliateModule,
    PayoutsModule,
    NotificationsModule,
    AiModule,
  ],
})
export class AppModule {}
