class AppConstants {
  static const String baseUrl = 'http://143.110.185.182:8070';
  static const String databaseName = 'vms_db';

  // OneSignal Configuration
  static const String oneSignalAppId = '2af4d0f8-9059-4d1f-a76c-58b98a423c5f';

  // Auth Endpoints
  static const String authEndpoint = '/login';
  static const String signupEndpoint = '/signup';
  static const String verifyOtpEndpoint = '/signup/verify-otp';
  static const String oneSignalRegisterEndpoint = '/onesignal/register';

  // Profile Endpoints
  static const String profileEndpoint = '/api/vms/profile';
  static const String updateProfileEndpoint = '/api/vms/update-profile';

  // User Roles
  static const String roleAdmin = 'Admin';
  static const String roleSecurity = 'Security';
  static const String roleEmployee = 'Employee';
  static const String roleVisitor = 'Visitor';
  static const String roleHost = 'Host';

  // API Endpoints
  static const String adminVisitorListUrl = '/api/admin/visitor-list';
  static const String upcomingVisitsUrl = '/api/admin/visitor-list';
  static const String visitorReportsUrl = '/api/admin/visitor-list';

  // Create Visitor Endpoints
  static const String createVisitorUrl = '/api/visitor/create';
  static const String idTypesUrl = '/api/visitor/id-types';
  static const String getCountriesUrl = '/api/visitor/countries';
  static const String getStatesUrl = '/api/visitor/states';
  static const String getCitiesUrl = '/api/visitor/cities';

  // Pre-approve entry endpoints
  static const String preApproveCountryUrl = '/preapproved-entry/country';
  static const String preApproveStateUrl = '/preapproved-entry/state';
  static const String preApproveCityUrl = '/preapproved-entry/city';
  static const String preApproveEmployeesUrl = '/preapproved-entry/employees';
  static const String preApproveVisitTypesUrl = '/preapproved-entry/visit-types'; 
  static const String preApproveCreateUrl = '/api/preapproved-entry/create';  
  static const String preApproveListUrl = '/api/preapproved-entry/list'; 
  static const String preApproveDetailUrl = '/api/preapproved-entry/detail';

  // Pre-approve entry approval endpoints
  static const String preApproveApproveUrl = '/preapproved-entry/approve';
  static const String preApproveRejectUrl = '/preapproved-entry/reject'; 
  static const String preApproveShareQrUrl = '/preapproved-entry/share-qr';       
  
  // Visitor Entries Endpoints
  static const String getVisitorsUrl = '/api/visitor/list';
  static const String getEmployeesUrl = '/visitor-entries/employees';
  static const String getRoomsUrl = '/visitor-entries/rooms';
  static const String checkInUrl = '/visitor-entry/checkin';

  // Checkin Entries-OTP Endpoints
  static const String verifyOtpUrl = '/visitor-entry/verify-otp';
  static const String resendOtpUrl = '/visitor-entry/resend-otp';
  static const String getPendingApprovalsUrl = '/api/visitor-entry/list';  
  static const String getVisitorDetailsUrl = '/api/visitor-entry/detail';
  static const String approveVisitorUrl = '/visitor-entry/approve';
  static const String rejectVisitorUrl = '/visitor-entry/reject';
  static const String printVisitorUrl = '/api/visitor-entry/print';
  
  // Mark in/out endpoints
  static const String markInUrl = '/visitor-entry/mark-in';
  static const String markOutUrl = '/visitor-entry/mark-out';
}


















// class AppConstants {
//   static const String baseUrl = 'http://143.110.185.182:8070';
//   static const String databaseName = 'vms_db';

//   // OneSignal Configuration
//   static const String oneSignalAppId = '2af4d0f8-9059-4d1f-a76c-58b98a423c5f';

//   static const String authEndpoint = '/login';
//   static const String signupEndpoint = '/signup';
//   static const String profileEndpoint = '/api/vms/profile';
//   static const String verifyOtpEndpoint = '/signup/verify-otp';
//   static const String oneSignalRegisterEndpoint = '/onesignal/register';

//   static const String roleAdmin = 'admin';
//   static const String roleSecurity = 'security';
//   static const String roleEmployee = 'employee';
//   static const String roleVisitor = 'visitor';
//   // static const String roleHost = "Host";

//   // // Note: Admin and Host are treated as the same role
//   // static bool isAdminOrHost(String role) {
//   //   return role == roleAdmin || role == roleHost;
//   // }

//   // // SharedPreferences keys
//   // static const String authTokenKey = "auth_token";
//   // static const String userIdKey = "user_id";
//   // static const String userEmailKey = "user_email";
//   // static const String userNameKey = "user_name";
//   // static const String userRoleKey = "user_role";

//   // API Endpoints
//   static const String adminVisitorListUrl = '/api/admin/visitor-list';
//   // Upcoming Visits Endpoint
//   static const String upcomingVisitsUrl = '/api/admin/visitor-list';

//   // Reports Endpoint
//   static const String visitorReportsUrl = '/api/admin/visitor-list';

//   // Create Visitor Endpoints
//   static const String createVisitorUrl = '/api/visitor/create';
//   static const String idTypesUrl = '/api/visitor/id-types';
//   static const String getCountriesUrl = '/api/visitor/countries';
//   static const String getStatesUrl = '/api/visitor/states';
//   static const String getCitiesUrl = '/api/visitor/cities';

//   // Pre-approve entry endpoints
//   static const String preApproveCountryUrl = '/preapproved-entry/country';
//   static const String preApproveStateUrl = '/preapproved-entry/state';
//   static const String preApproveCityUrl = '/preapproved-entry/city';
//   static const String preApproveEmployeesUrl = '/preapproved-entry/employees';
//   static const String preApproveVisitTypesUrl = '/preapproved-entry/visit-types'; 
//   static const String preApproveCreateUrl = '/api/preapproved-entry/create';  
//   static const String preApproveListUrl = '/api/preapproved-entry/list'; 
//   static const String preApproveDetailUrl = '/api/preapproved-entry/detail';

//   // Pre-approve entry approval endpoints
//   static const String preApproveApproveUrl = '/preapproved-entry/approve';
//   static const String preApproveRejectUrl = '/preapproved-entry/reject'; 
//   static const String preApproveShareQrUrl = '/preapproved-entry/share-qr';       
  
//   // Visitor Entries Endpoints
//   static const String getVisitorsUrl = '/api/visitor/list';
//   static const String getEmployeesUrl = '/visitor-entries/employees';
//   static const String getRoomsUrl = '/visitor-entries/rooms';
//   static const String checkInUrl = '/visitor-entry/checkin';

//   // Checkin Entries-OTP Endpoints
//   static const String verifyOtpUrl = '/visitor-entry/verify-otp';
//   static const String resendOtpUrl = '/visitor-entry/resend-otp';
//   static const String getPendingApprovalsUrl = '/api/visitor-entry/list';  
//   static const String getVisitorDetailsUrl = '/api/visitor-entry/detail';
//   static const String approveVisitorUrl = '/visitor-entry/approve';
//   static const String rejectVisitorUrl = '/visitor-entry/reject';
//   static const String printVisitorUrl = '/api/visitor-entry/print';
  
//   // Add these to your AppConstants class
//   static const String markInUrl = '/visitor-entry/mark-in';
//   static const String markOutUrl = '/visitor-entry/mark-out';
// }

















// // class AppConstants {
// //   static const String baseUrl = 'http://143.110.185.182:8070';
// //   static const String databaseName = 'vms_db';

// //   // OneSignal Configuration
// //   static const String oneSignalAppId = '2af4d0f8-9059-4d1f-a76c-58b98a423c5f';

// //   static const String authEndpoint = '/login';
// //   static const String signupEndpoint = '/signup';
// //   static const String verifyOtpEndpoint = '/signup/verify-otp';
// //   static const String oneSignalRegisterEndpoint = '/onesignal/register';

// //   static const String roleAdmin = 'admin';
// //   static const String roleSecurity = 'security';
// //   static const String roleEmployee = 'employee';
// //   static const String roleVisitor = 'visitor';

// //   // API Endpoints
// //   static const String adminVisitorListUrl = '/api/admin/visitor-list';
// //   // Upcoming Visits Endpoint
// //   static const String upcomingVisitsUrl = '/api/admin/visitor-list';

// //   // Create Visitor Endpoints
// //   static const String createVisitorUrl = '/api/visitor/create';
// //   static const String idTypesUrl = '/api/visitor/id-types';
// //   static const String getCountriesUrl = '/api/visitor/countries';
// //   static const String getStatesUrl = '/api/visitor/states';
// //   static const String getCitiesUrl = '/api/visitor/cities';

// //   // Pre-approve entry endpoints
// //   static const String preApproveCountryUrl = '/preapproved-entry/country';
// //   static const String preApproveStateUrl = '/preapproved-entry/state';
// //   static const String preApproveCityUrl = '/preapproved-entry/city';
// //   static const String preApproveEmployeesUrl = '/preapproved-entry/employees';
// //   static const String preApproveVisitTypesUrl = '/preapproved-entry/visit-types'; 
// //   static const String preApproveCreateUrl = '/api/preapproved-entry/create';  
// //   static const String preApproveListUrl = '/api/preapproved-entry/list'; 
// //   static const String preApproveDetailUrl = '/api/preapproved-entry/detail';

// //   // Pre-approve entry approval endpoints
// //   static const String preApproveApproveUrl = '/preapproved-entry/approve';
// //   static const String preApproveRejectUrl = '/preapproved-entry/reject'; 
// //   static const String preApproveShareQrUrl = '/preapproved-entry/share-qr';       
  
// //   // Visitor Entries Endpoints
// //   //static const String getCountriesUrl = '/visitor-entries/countries';
// //   //static const String getStatesUrl = '/visitor-entries/states';
// //   //static const String getCitiesUrl = '/visitor-entries/cities';
// //   static const String getVisitorsUrl = '/api/visitor/list';
// //   static const String getEmployeesUrl = '/visitor-entries/employees';
// //   static const String getRoomsUrl = '/visitor-entries/rooms';
// //   static const String checkInUrl = '/visitor-entry/checkin';

// //   // Checkin Entries-OTP Endpoints
// //   //static const String sendOtpUrl = '/visitor-entry/send-otp';
// //   static const String verifyOtpUrl = '/visitor-entry/verify-otp';
// //   static const String resendOtpUrl = '/visitor-entry/resend-otp';
// //   static const String getPendingApprovalsUrl = '/api/visitor-entry/list';  
// //   static const String getVisitorDetailsUrl = '/api/visitor-entry/detail';
// //   static const String approveVisitorUrl = '/visitor-entry/approve';
// //   static const String rejectVisitorUrl = '/visitor-entry/reject';
// //   static const String printVisitorUrl = '/api/visitor-entry/print';
  
// //   // Add these to your AppConstants class
// //   static const String markInUrl = '/visitor-entry/mark-in';
// //   static const String markOutUrl = '/visitor-entry/mark-out';
  
// // }

