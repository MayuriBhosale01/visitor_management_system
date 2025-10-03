import 'package:flutter/material.dart';
import 'package:get/get.dart';

//Data Model
class VisitorStat {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  VisitorStat({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });
}

//Controller
class DashboardScreenController extends GetxController {
  /// Observable list of stats displayed on the dashboard.
  final RxList<VisitorStat> stats = <VisitorStat>[
    VisitorStat(
      title: 'Visitors Today',
      count: 0,
      icon: Icons.people,
      color: Colors.black,
    ),
    VisitorStat(
      title: 'Pending Approvals',
      count: 0,
      icon: Icons.schedule,
      color: Colors.black,
    ),
    VisitorStat(
      title: 'Currently Inside',
      count: 0,
      icon: Icons.door_front_door,
      color: Colors.black,
    ),
    VisitorStat(
      title: 'Approved Visitors',
      count: 0,
      icon: Icons.check_circle,
      color: Colors.black,
    ),
    VisitorStat(
      title: 'Visitors Request',
      count: 0,
      icon: Icons.calendar_today,
      color: Colors.black,
    ),
    VisitorStat(
      title: 'Reports',
      count: 0,
      icon: Icons.report,
      color: Colors.black,
    ),
  ].obs;

  /// Replace this mock with your real data fetch.
  Future<void> refreshStats() async {
    await Future.delayed(const Duration(seconds: 1));
    for (final stat in stats) {
      final i = stats.indexOf(stat);
      stats[i] = VisitorStat(
        title: stat.title,
        count: (10 + i * 7), // mock data
        icon: stat.icon,
        color: stat.color,
      );
    }
  }
}
