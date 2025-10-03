//BottomBar Navigation Issue Solved properly working for respective dashboard------------------------------------
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visitor_management_system/Controller/notification_controller.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/employee_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/host_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/security_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';

class NotificationScreen extends StatefulWidget {
  final String userType;

  const NotificationScreen({
    super.key,
    required this.userType,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final Color primaryColor = const Color(0xFF006E80);
  final NotificationController notificationController = Get.find();
  int _selectedIndex = 1; // Notifications is the middle tab

  @override
  Widget build(BuildContext context) {
    // Select notifications based on userType
    final List<EmployeeNotification> notifications = widget.userType == 'Security'
        ? notificationController.securityNotifications
        : widget.userType == 'Host'
            ? notificationController.hostNotifications
            : widget.userType == 'Employee'
                ? notificationController.employeeNotifications
                : [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text(
                "No notifications yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.notifications, color: Colors.blue),
                    title: Text("${notification.visitorName} ${notification.status}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Time: ${notification.time.hour.toString().padLeft(2, '0')}:${notification.time.minute.toString().padLeft(2, '0')}",
                        ),
                      ],
                    ),
                  ),
                );
              },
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
          
          if (index == 0) {
            // Home navigation
            Navigator.popUntil(context, (route) => route.isFirst);
            
            // If we're not already on the correct dashboard, navigate to it
            if (widget.userType == 'Security') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SecurityDashboardScreen()),
              );
            } else if (widget.userType == 'Host') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HostDashboardScreen()),
              );
            } else if (widget.userType == 'Employee') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            }
          } else if (index == 2) {
            // Profile navigation
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(
                  userType: widget.userType,
                  employeeId: widget.userType == 'Security'
                      ? 'SEC001'
                      : widget.userType == 'Host'
                          ? 'HOST001'
                          : 'EMP001',
                  name: widget.userType == 'Security'
                      ? 'John Doe'
                      : widget.userType == 'Host'
                          ? 'Jane Smith'
                          : 'Employee Name',
                  dob: widget.userType == 'Security'
                      ? '01-01-1990'
                      : widget.userType == 'Host'
                          ? '02-02-1985'
                          : '03-03-1995',
                  mobile: widget.userType == 'Security'
                      ? '9876543210'
                      : widget.userType == 'Host'
                          ? '9876543211'
                          : '9876543212',
                  jobTitle: widget.userType == 'Security'
                      ? 'Guard'
                      : widget.userType == 'Host'
                          ? 'Receptionist'
                          : 'Employee',
                ),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),
    );
  }
}

