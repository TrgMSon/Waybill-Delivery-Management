import 'package:flutter/material.dart';

import '../widgets/active_delivery_card.dart';
import '../widgets/driver_availability_card.dart';
import '../widgets/home_bottom_navigation.dart';
import '../widgets/home_colors.dart';
import '../widgets/home_header.dart';
import '../widgets/home_section_header.dart';
import '../widgets/route_preview_card.dart';
import '../widgets/today_stats.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeHeader(),
              const SizedBox(height: 22),
              const DriverAvailabilityCard(),
              const SizedBox(height: 22),
              const HomeSectionHeader(
                title: 'Tổng quan hôm nay',
                trailing: '01/12/2026',
              ),
              const SizedBox(height: 12),
              const TodayStats(),
              const SizedBox(height: 24),
              const HomeSectionHeader(
                title: 'Đơn hàng hiện tại',
                trailing: 'Xem tất cả',
              ),
              const SizedBox(height: 12),
              const ActiveDeliveryCard(),
              const SizedBox(height: 24),
              const HomeSectionHeader(
                title: 'Lộ trình tiếp theo',
                trailing: 'Chi tiết',
              ),
              const SizedBox(height: 12),
              const RoutePreviewCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const HomeBottomNavigation(),
    );
  }
}
