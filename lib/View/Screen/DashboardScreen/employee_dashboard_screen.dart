//BottomBar Navigation Issue Solved properly working for respective dashboard------------------------------------
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:visitor_management_system/View/Screen/notification_screen.dart';
import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';
import 'package:visitor_management_system/View/Utils/app_route.dart';
import 'dashboard_screen_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardScreenController controller =
      Get.put(DashboardScreenController());

  int _selectedIndex = 0;
  int activeIndex = 0;
  final Color primaryColor = const Color(0xFF006E80);

  final List<String> imageList = [
    'assets/images/add1.jpg',
    'assets/images/add2.jpg',
    'assets/images/add3.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshStats,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CarouselSlider.builder(
                  itemCount: imageList.length,
                  options: CarouselOptions(
                    height: 160,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    viewportFraction: 0.9,
                    autoPlayInterval: const Duration(seconds: 3),
                    onPageChanged: (index, reason) {
                      setState(() => activeIndex = index);
                    },
                  ),
                  itemBuilder: (context, index, realIndex) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        imageList[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Center(
                  child: AnimatedSmoothIndicator(
                    activeIndex: activeIndex,
                    count: imageList.length,
                    effect: ExpandingDotsEffect(
                      dotHeight: 8,
                      dotWidth: 8,
                      activeDotColor: primaryColor,
                      dotColor: Colors.grey.shade300,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _StatsGrid(controller: controller),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          
          // Navigation logic matching Security Dashboard pattern
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationScreen(
                  userType: 'Employee',
                ),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(
                  userType: 'Employee',
                  employeeId: 'EMP001', // Replace with actual employee data
                  name: 'Jacob Deo',
                  dob: '01-01-1990',
                  mobile: '9876543210',
                  jobTitle: 'Employee',
                ),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.controller});
  final DashboardScreenController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
        ),
        itemCount: controller.stats.length,
        itemBuilder: (_, index) {
          final stat = controller.stats[index];
          return GestureDetector(
            onTap: () {
              if (stat.title == 'Pending Approvals') {
                Get.toNamed(AppRoute.pendingApprovals);
              }
              else if (stat.title == 'Approved Visitors') {
                Get.toNamed(AppRoute.approvedVisitors);
              }
              else if (stat.title == 'Currently Inside') {
                Get.toNamed(AppRoute.currentlyInside);
              }
              else if (stat.title == 'Visitors Today') {
                Get.toNamed(AppRoute.visitorsToday);
              }
              else if (stat.title == 'Visitors Request') {
                Get.toNamed(AppRoute.VisitorsRequest);
              }
              else if (stat.title == 'Reports') {
                Get.toNamed(AppRoute.reports);
              }
            },
            child: _StatCard(stat: stat),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});
  final VisitorStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(stat.icon, color: stat.color, size: 30),
          const SizedBox(height: 4),
          Text(
            stat.title,
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
        ],
      ),
    );
  }
}


