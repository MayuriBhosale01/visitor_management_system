//BottomBar Navigation Issue Solved properly working for respective dashboard------------------------------------
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/approved_visitor_screen.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/checkin_screen.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/markout_screen.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/rejected_visitor_screen.dart';
import 'package:visitor_management_system/View/Screen/CheckIn/visitor_log_screen.dart';
import 'package:visitor_management_system/View/Screen/CreateV/create_visitor_screen.dart';
import 'package:visitor_management_system/View/Screen/notification_screen.dart';
import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';

class SecurityDashboardScreen extends StatefulWidget {
  const SecurityDashboardScreen({super.key});

  @override
  State<SecurityDashboardScreen> createState() => _SecurityDashboardScreenState();
}

class _SecurityDashboardScreenState extends State<SecurityDashboardScreen> {
  int _selectedIndex = 0;
  int _currentIndex = 0;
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      CarouselSlider(
                        options: CarouselOptions(
                          height: 160,
                          autoPlay: true,
                          enlargeCenterPage: true,
                          viewportFraction: 1,
                          autoPlayInterval: const Duration(seconds: 3),
                          onPageChanged: (index, reason) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                        ),
                        items: imageList.map((imagePath) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(imageList.length, (index) {
                          return Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentIndex == index
                                  ? primaryColor
                                  : Colors.grey.shade400,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      DashboardButton (
                        icon: Icons.person_add,
                        label: "Create Visitor",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CreateVisitorScreen()),
                          );
                        },
                      ),

                      DashboardButton(
                        icon: Icons.login,
                        label: "Check-In Visitors",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CheckInScreen()),
                          );
                        },
                      ),

                      DashboardButton(
                        icon: Icons.logout,
                        label: "Mark-Out Visitors",
                        onTap: () {
                           Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MarkoutVisitorScreen()),
                           );
                        },
                      ),

                      DashboardButton(
                        icon: Icons.pending_actions,
                        label: "Approved Visitors",
                        onTap: () {
                           Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ApprovedVisitorScreen()),
                           );
                        },
                      ),
                      DashboardButton(
                        icon: Icons.history,
                        label: "Visitor Log",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) =>  VisitorLogScreen(baseUrl: 'http://143.110.185.182:8070',)),
                          );
                        },
                      ),
                      DashboardButton(
                        icon: Icons.block,
                        label: "Rejected Visitors",
                        onTap: () {
                         Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RejectedVisitorScreen()),
                         );
                        },
                      ),
                    ],
                  ),
                ),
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
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationScreen(
                  userType: 'Security',
                ),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(
                  userType: 'Security',
                  employeeId: 'SEC001',
                  name: 'John Doe',
                  dob: '01-01-1990',
                  mobile: '9876543210',
                  jobTitle: 'Guard',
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

class DashboardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const DashboardButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8F6FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.black87),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}









// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/View/Screen/CheckIn/approved_visitor_screen.dart';
// import 'package:visitor_management_system/View/Screen/CheckIn/checkin_screen.dart';
// import 'package:visitor_management_system/View/Screen/CheckIn/rejected_visitor_screen.dart';
// import 'package:visitor_management_system/View/Screen/CheckIn/visitor_log_screen.dart';
// import 'package:visitor_management_system/View/Screen/CreateV/create_visitor_screen.dart';
// import 'package:visitor_management_system/View/Screen/notification_screen.dart';
// import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';

// class SecurityDashboardScreen extends StatefulWidget {
//   const SecurityDashboardScreen({super.key});

//   @override
//   State<SecurityDashboardScreen> createState() => _SecurityDashboardScreenState();
// }

// class _SecurityDashboardScreenState extends State<SecurityDashboardScreen> {
//   int _selectedIndex = 0;
//   int _currentIndex = 0;
//   final Color primaryColor = const Color(0xFF006E80);

//   final List<String> imageList = [
//     'assets/images/add1.jpg',
//     'assets/images/add2.jpg',
//     'assets/images/add3.jpg',
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 6),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   child: Column(
//                     children: [
//                       CarouselSlider(
//                         options: CarouselOptions(
//                           height: 160,
//                           autoPlay: true,
//                           enlargeCenterPage: true,
//                           viewportFraction: 1,
//                           autoPlayInterval: const Duration(seconds: 3),
//                           onPageChanged: (index, reason) {
//                             setState(() {
//                               _currentIndex = index;
//                             });
//                           },
//                         ),
//                         items: imageList.map((imagePath) {
//                           return ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.asset(
//                               imagePath,
//                               fit: BoxFit.cover,
//                               width: double.infinity,
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                       const SizedBox(height: 6),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: List.generate(imageList.length, (index) {
//                           return Container(
//                             width: 8,
//                             height: 8,
//                             margin: const EdgeInsets.symmetric(horizontal: 4),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: _currentIndex == index
//                                   ? primaryColor
//                                   : Colors.grey.shade400,
//                             ),
//                           );
//                         }),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   child: GridView.count(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     crossAxisCount: 2,
//                     mainAxisSpacing: 12,
//                     crossAxisSpacing: 12,
//                     childAspectRatio: 1.2,
//                     children: [
//                       DashboardButton(
//                         icon: Icons.login,
//                         label: "Check-In Visitors",
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (_) => const CheckInScreen()),
//                           );
//                         },
//                       ),
//                       DashboardButton(
//                         icon: Icons.person_add,
//                         label: "Create Visitor",
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (_) => const CreateVisitorScreen()),
//                           );
//                         },
//                       ),
//                       const DashboardButton(
//                         icon: Icons.logout,
//                         label: "Check-Out Visitors",
//                       ),
//                       // In the GridView.children list, update the Approved Visitors button:
//                       DashboardButton(
//                         icon: Icons.pending_actions,
//                         label: "Approved Visitors",
//                         onTap: () {
//                            Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (_) => const ApprovedVisitorScreen()),
//                            );
//                         },
//                       ),
//                       DashboardButton(
//                         icon: Icons.history,
//                         label: "Visitor Log",
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (_) =>  VisitorLogScreen(baseUrl: 'http://143.110.185.182:8070',)),
//                           );
//                         },
//                       ),
//                       // In the GridView.children list, update the Rejected Visitors button:
//                       DashboardButton(
//                         icon: Icons.block,
//                         label: "Rejected Visitors",
//                         onTap: () {
//                          Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => const RejectedVisitorScreen()),
//                          );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         backgroundColor: Colors.white,
//         currentIndex: _selectedIndex,
//         selectedItemColor: primaryColor,
//         unselectedItemColor: Colors.black,
//         showSelectedLabels: false,
//         showUnselectedLabels: false,
//         onTap: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//           if (index == 1) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => const NotificationScreen(
//                   userType: 'Security',
//                 ),
//               ),
//             );
//           } else if (index == 2) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => const ProfileScreen(
//                   userType: 'Security',
//                   employeeId: 'SEC001',
//                   name: 'John Doe',
//                   dob: '01-01-1990',
//                   mobile: '9876543210',
//                   jobTitle: 'Guard',
//                 ),
//               ),
//             );
//           }
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
//           BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ""),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
//         ],
//       ),
//     );
//   }
// }

// class DashboardButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final VoidCallback? onTap;

//   const DashboardButton({
//     super.key,
//     required this.icon,
//     required this.label,
//     this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFFE8F6FA),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 36, color: Colors.black87),
//             const SizedBox(height: 8),
//             Text(label, textAlign: TextAlign.center),
//           ],
//         ),
//       ),
//     );
//   }
// }
