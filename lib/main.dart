// //working code with oneSignal / PlayerId Generated and Shared to backend------------29/08/2025----
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visitor_management_system/Services/oneSignal_service.dart';
import 'package:visitor_management_system/View/utils/app_route.dart';
import 'Controller/notification_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  OneSignal.initialize("2af4d0f8-9059-4d1f-a76c-58b98a423c5f");

  OneSignal.Notifications.addClickListener((event) {
    print('event----------- ${event}');

    debugPrint("NOTIFICATION :::::::::: ${event.notification.notificationId}");
    debugPrint("TITLE :::::::::: ${event.notification.title}");
    debugPrint("BODY :::::::::: ${event.notification.body}");
  });

  OneSignal.Notifications.addForegroundWillDisplayListener((event) {
    print(
        'NOTIFICATION WILL DISPLAY LISTENER CALLED WITH: ${event.notification.jsonRepresentation()}'); //
  });

  OneSignal.InAppMessages.addClickListener((event) {
    print("IN APP MESSAGES :::: ${event}");
    print("IN APP MESSAGES :::: ${event.message}");
  });

  Get.put(NotificationController());

  // Initialize OneSignal
  OneSignalService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VMS',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoute.login,
      getPages: AppRoute.getPages,
    );
  }
}










// //working code without oneSignal
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/View/utils/app_route.dart';
// import 'Controller/notification_controller.dart'; 

// void main() {
//   Get.put(NotificationController());
//   runApp(const MyApp());
// }


// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       title: 'VMS',
//       debugShowCheckedModeBanner: false,
//       initialRoute: AppRoute.login,
//       getPages: AppRoute.getPages,
//     );
//   }
// }
