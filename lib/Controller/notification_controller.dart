//BottomBar Navigation Issue Solved properly working for respective dashboard------------------------------------
import 'package:get/get.dart';

class EmployeeNotification {
  final String visitorName;
  final DateTime time;
  final String status;

  EmployeeNotification({
    required this.visitorName,
    required this.time,
    required this.status,
  });
}

class NotificationController extends GetxController {
  var securityNotifications = <EmployeeNotification>[].obs;
  var hostNotifications = <EmployeeNotification>[].obs;
  var employeeNotifications = <EmployeeNotification>[].obs;

  void addSecurityNotification(String name, String status) {
    securityNotifications.add(
      EmployeeNotification(
        visitorName: name,
        time: DateTime.now(),
        status: status,
      ),
    );
  }

  void addHostNotification(String name, String status) {
    hostNotifications.add(
      EmployeeNotification(
        visitorName: name,
        time: DateTime.now(),
        status: status,
      ),
    );
  }

  void addEmployeeNotification(String name, String status) {
    employeeNotifications.add(
      EmployeeNotification(
        visitorName: name,
        time: DateTime.now(),
        status: status,
      ),
    );
  }

  void clearSecurityNotifications() {
    securityNotifications.clear();
  }

  void clearHostNotifications() {
    hostNotifications.clear();
  }

  void clearEmployeeNotifications() {
    employeeNotifications.clear();
  }

  int getUnreadCount(String userType) {
    switch (userType) {
      case 'Security':
        return securityNotifications.length;
      case 'Host':
        return hostNotifications.length;
      case 'Employee':
        return employeeNotifications.length;
      default:
        return 0;
    }
  }

  @override
  void onInit() {
    super.onInit();
    // Example data (replace with actual data source)
    addSecurityNotification('Alice Johnson', 'Checked In');
    addSecurityNotification('Bob Smith', 'Waiting for Approval');
    
    addHostNotification('Charlie Brown', 'Approved');
    addHostNotification('Diana Prince', 'Rejected');
    
    addEmployeeNotification('Edward Wilson', 'Scheduled');
    addEmployeeNotification('Fiona Gallagher', 'Checked Out');
  }
}

