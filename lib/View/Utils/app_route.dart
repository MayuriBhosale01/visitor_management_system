import 'package:get/get.dart';
import 'package:visitor_management_system/View/Screen/Admin/ad_all_visitors.dart';
import 'package:visitor_management_system/View/Screen/Admin/ad_request_visit.dart';
import 'package:visitor_management_system/View/Screen/Admin/ad_todays_visitor.dart';
import 'package:visitor_management_system/View/Screen/Admin/ad_upcoming_visits.dart';
import 'package:visitor_management_system/View/Screen/AuthScreen/login_screen.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/markout_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/employee_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/host_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/security_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_approved_screen.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_currently_inside.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_pending_approval.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_reports_screen.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_visitors_request.dart';
import 'package:visitor_management_system/View/Screen/EPendingReq/emp_visitors_today.dart';
import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';
import 'package:visitor_management_system/View/Screen/notification_screen.dart';

class AppRoute {
  static const String login = '/login';
  static const String hostDashboard = '/host-dashboard';
  static const String securityDashboard = '/security-dashboard';
  static const String employeeDashboard = '/employee-dashboard';
  static const String profile = '/profile';
  static const String visitorEntry = '/visitor-entry';
  static const String notification = '/notification';
  static const String markOut = '/mark-out';
  static const String pendingApprovals = '/pending-approvals';
  static const String approvedVisitors = '/approved-visitors';
  static const String currentlyInside = '/currently-inside';
  static const String visitorsToday = '/visitors-today';
  static const String VisitorsRequest = '/visitors-request'; 
  static const String adUpcomingVisits = '/ad-upcoming-visits';
  static const String adRequestVisit = '/ad-request-visit';
  static const String reports = '/reports';

  static final List<GetPage> getPages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: hostDashboard, page: () => const HostDashboardScreen()),
    GetPage(name: securityDashboard, page: () => const SecurityDashboardScreen()),
    GetPage(name: employeeDashboard, page: () => const DashboardScreen()),
    GetPage(name: '/todays-visitors', page: () => const TodaysVisitorScreen()),
    GetPage(name: '/all-visitors', page: () => const AllVisitorsScreen()),
    GetPage(
      name: profile,
      page: () {
        final args = Get.arguments as Map<String, dynamic>? ?? {};
        return ProfileScreen(
          userType: args['userType'] ?? 'Admin',
          employeeId: args['userType'] == 'Security'
              ? 'SEC001'
              : args['userType'] == 'Visitor'
                  ? 'VIS001'
                  : 'HOST001',
          name: args['userType'] == 'Security'
              ? 'John Doe'
              : args['userType'] == 'Visitor'
                  ? 'Guest User'
                  : 'Jane Smith',
          dob: args['userType'] == 'Security'
              ? '01-01-1990'
              : args['userType'] == 'Visitor'
                  ? '05-05-1995'
                  : '02-02-1985',
          mobile: args['userType'] == 'Security'
              ? '9876543210'
              : args['userType'] == 'Visitor'
                  ? '9876543212'
                  : '9876543211',
          jobTitle: args['userType'] == 'Security'
              ? 'Guard'
              : args['userType'] == 'Visitor'
                  ? 'Employee'
                  : 'Receptionist',
        );
      },
    ),
    GetPage(
      name: notification,
      page: () {
        final args = Get.arguments as Map<String, dynamic>? ?? {};
        return NotificationScreen(
          userType: args['userType'] ?? 'Admin',
        );
      },
    ),
    GetPage(
      name: pendingApprovals, 
      page: () => const EmpPendingApprovalScreen(),
    ),
    // Add to getPages list
    GetPage(
    name: approvedVisitors, 
    page: () => const EmpApprovedScreen(),
    ),
    GetPage(
    name: currentlyInside, 
    page: () => const CurrentlyInsideScreen(),
    ),
    GetPage(
    name: markOut, 
    page: () => const MarkoutVisitorScreen(),
    ),
    GetPage(
      name: visitorsToday, 
      page: () => const EmpVisitorsTodayScreen(),
    ),
    GetPage(
      name: VisitorsRequest, 
      page: () => const EmpVisitorsRequestScreen(), // Add this line
    ),
    GetPage(
      name: reports, 
      page: () => const EmpReportsScreen(),
    ),
    // Add to getPages list
    GetPage(
      name: adRequestVisit, 
      page: () => const AdRequestVisitScreen(),
    ),
    // Add to getPages list
    GetPage(
      name: adUpcomingVisits, 
      page: () => const AdUpcomingVisitsScreen(),
    ),
  ];
}
