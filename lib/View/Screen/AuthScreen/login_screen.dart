// //working code with oneSignal------------29/08/2025-----------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visitor_management_system/Services/auth_service.dart';
import 'package:visitor_management_system/Services/oneSignal_service.dart';
import 'package:visitor_management_system/View/Screen/AuthScreen/register_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/employee_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/host_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/security_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/visitor_dashboard_screen.dart';
import 'package:visitor_management_system/Services/login_service.dart';
import 'package:visitor_management_system/Model/login_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:visitor_management_system/Controller/app_constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _oneSignalPlayerId;
  bool _oneSignalInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeOneSignal();
  }

  Future<void> _initializeOneSignal() async {
    try {
      // Enable verbose logging during development
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      // Initialize OneSignal
      OneSignal.initialize(AppConstants.oneSignalAppId);

      // Request permission for notifications
      OneSignal.Notifications.requestPermission(true);

      // Check if we have a player ID
      final pushSubscriptionState = await OneSignal.User.pushSubscription;
      setState(() {
        _oneSignalPlayerId = pushSubscriptionState.id;
        debugPrint('Fetched OneSignal Player ID: $_oneSignalPlayerId');
      });

      // Listen for player ID changes
      OneSignal.User.pushSubscription.addObserver((state) {
        if (state.current.id != null) {
          setState(() {
            _oneSignalPlayerId = state.current.id;
            debugPrint('OneSignal Player ID updated via observer: $_oneSignalPlayerId');
          });
        }
      });

      setState(() {
        _oneSignalInitialized = true;
      });
    } catch (e) {
      debugPrint('OneSignal initialization error: $e');
    }
  }

  Future<void> _registerOneSignalPlayerId(String sessionCookie) async {
    final playerId = await OneSignalService.getPlayerId();
    
    if (playerId == null) {
      debugPrint('Failed to get Player ID after multiple attempts');
      return;
    }

    try {
      final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.oneSignalRegisterEndpoint}');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cookie': sessionCookie,
        },
        body: jsonEncode({'player_id': playerId}),
      );

      if (response.statusCode == 200) {
        debugPrint('Successfully registered Player ID: $playerId');
      } else {
        debugPrint('Registration failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Registration error: $e');
    }
  }

  Future<void> _login() async {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both username and password')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await LoginService.login(username, password);
      
      if (result['success'] == true) {
        final LoginResponse user = result['user'];
        final String role = user.role;
        final String? sessionId = LoginService.getSessionCookie();

        // Debug print to see what we received
        debugPrint("🔐 Session ID received: $sessionId");

        // Save token if available
        if (result['token'] != null) {
          await AuthService.saveToken(result['token']);
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', role);
        
        if (sessionId != null) {
          await prefs.setString('sessionId', sessionId);
          
          // Register OneSignal player ID
          if (_oneSignalPlayerId == null) {
            // Try to get player ID one more time
            final pushState = await OneSignal.User.pushSubscription;
            _oneSignalPlayerId = pushState.id;
            debugPrint('Fetched player ID during login: $_oneSignalPlayerId');
          }
          
          if (_oneSignalPlayerId != null) {
            await _registerOneSignalPlayerId(sessionId);
          } else {
            debugPrint('No OneSignal Player ID available to register');
            // This is not a critical error, so we can continue with login
          }
        } else {
          // If no session ID, check if we can proceed anyway
          debugPrint('Warning: Session ID not received from server');
          // You might want to check if your backend requires session cookies
          // Some APIs use token-based authentication instead
        }

        // Navigate based on role
        Widget destination;
        switch (role) {
          case 'admin':
            destination = const HostDashboardScreen();
            break;
          case 'security':
            destination = const SecurityDashboardScreen();
            break;
          case 'employee':
            destination = const DashboardScreen();
            break;
          case 'visitor':
            destination = const VisitorDashboardScreen();
            break;
          default:
            throw Exception('Unknown user role');
        }
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => destination),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Login failed')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 400,
                minHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lets Sign You In',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome back, you\'ve been missed',
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username*',
                      hintText: 'Enter your username',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: const Color(0xFFF4F4F4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password*',
                      hintText: 'Enter password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF4F4F4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    // child: TextButton(
                    //   onPressed: () {
                    //     // TODO: Add forgot password logic
                    //   },
                    //   child: const Text('Forgot Password ?', style: TextStyle(color: Colors.black54)),
                    // ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Sign In',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_right_alt, color: Colors.white),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? ", style: TextStyle(fontSize: 16)),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterScreen()),
                          );
                        },
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_oneSignalInitialized)
                    const Padding(
                      padding: EdgeInsets.only(top: 16.0),
                      child: Text(
                        'Initializing notifications...',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}








// import 'package:flutter/material.dart';
// import 'package:onesignal_flutter/onesignal_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:visitor_management_system/Services/auth_service.dart';
// import 'package:visitor_management_system/Services/oneSignal_service.dart';
// import 'package:visitor_management_system/View/Screen/AuthScreen/register_screen.dart';
// import 'package:visitor_management_system/View/Screen/DashboardScreen/employee_dashboard_screen.dart';
// import 'package:visitor_management_system/View/Screen/DashboardScreen/host_dashboard_screen.dart';
// import 'package:visitor_management_system/View/Screen/DashboardScreen/security_dashboard_screen.dart';
// import 'package:visitor_management_system/View/Screen/DashboardScreen/visitor_dashboard_screen.dart';
// import 'package:visitor_management_system/Services/login_service.dart';
// import 'package:visitor_management_system/Model/login_model.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _usernameController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool _obscurePassword = true;
//   bool _isLoading = false;
//   String? _oneSignalPlayerId;
//   bool _oneSignalInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     _initializeOneSignal();
//   }

//   Future<void> _initializeOneSignal() async {
//     try {
//       await OneSignalService.initialize();
      
//       // Get the player ID
//       final playerId = await OneSignalService.getPlayerId(retries: 3);
      
//       setState(() {
//         _oneSignalPlayerId = playerId;
//         _oneSignalInitialized = true;
//       });
      
//       if (playerId != null) {
//         debugPrint('OneSignal initialized with Player ID: $playerId');
//       } else {
//         debugPrint('OneSignal initialized but Player ID not available yet');
//       }
//     } catch (e) {
//       debugPrint('OneSignal initialization error: $e');
//       setState(() {
//         _oneSignalInitialized = true; // Mark as initialized even if failed
//       });
//     }
//   }

//   Future<void> _registerPlayerIdWithBackend(String sessionCookie) async {
//     try {
//       // Get the player ID with retries
//       final playerId = await OneSignalService.getPlayerId(retries: 5);
      
//       if (playerId == null) {
//         debugPrint('Failed to get Player ID after multiple attempts');
//         return;
//       }

//       debugPrint('Attempting to register Player ID: $playerId');
      
//       final success = await LoginService.registerPlayerId(playerId);
      
//       if (success) {
//         debugPrint('Successfully registered Player ID with backend');
//         // Store that we've successfully registered this ID
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('last_registered_player_id', playerId);
//       } else {
//         debugPrint('Failed to register Player ID with backend');
//       }
//     } catch (e) {
//       debugPrint('Error registering Player ID: $e');
//     }
//   }

//   // Future<void> _login() async {
//   //   String username = _usernameController.text.trim();
//   //   String password = _passwordController.text.trim();

//   //   if (username.isEmpty || password.isEmpty) {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(content: Text('Please enter both username and password')),
//   //     );
//   //     return;
//   //   }

//   //   setState(() {
//   //     _isLoading = true;
//   //   });

//   //   try {
//   //     final result = await LoginService.login(username, password);
      
//   //     if (result['success'] == true) {
//   //       final LoginResponse user = result['user'];
//   //       final String role = user.role;
//   //       final String? sessionId = LoginService.getSessionCookie();

//   //       // Save authentication data
//   //       final prefs = await SharedPreferences.getInstance();
//   //       await prefs.setString('user_role', role);
//   //       await prefs.setString('user_email', user.email);
        
//   //       if (result['token'] != null) {
//   //         await AuthService.saveToken(result['token']);
//   //       }

//   //       if (sessionId != null) {
//   //         await prefs.setString('sessionId', sessionId);
          
//   //         // Register OneSignal Player ID with backend
//   //         if (_oneSignalPlayerId != null) {
//   //           await _registerPlayerIdWithBackend(sessionId);
//   //         } else {
//   //           // Try again in case it wasn't ready
//   //           final playerId = await OneSignalService.getPlayerId();
//   //           if (playerId != null) {
//   //             await _registerPlayerIdWithBackend(sessionId);
//   //           }
//   //         }
//   //       }

//   //       // Navigate based on role
//   //       Widget destination;
//   //       switch (role) {
//   //         case 'admin':
//   //           destination = const HostDashboardScreen();
//   //           break;
//   //         case 'security':
//   //           destination = const SecurityDashboardScreen();
//   //           break;
//   //         case 'employee':
//   //           destination = const DashboardScreen();
//   //           break;
//   //         case 'visitor':
//   //           destination = const VisitorDashboardScreen();
//   //           break;
//   //         default:
//   //           throw Exception('Unknown user role: $role');
//   //       }
        
//   //       if (mounted) {
//   //         Navigator.pushReplacement(
//   //           context,
//   //           MaterialPageRoute(builder: (_) => destination),
//   //         );
//   //       }
//   //     } else {
//   //       if (mounted) {
//   //         ScaffoldMessenger.of(context).showSnackBar(
//   //           SnackBar(content: Text(result['message'] ?? 'Login failed')),
//   //         );
//   //       }
//   //     }
//   //   } catch (e) {
//   //     if (mounted) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(content: Text('Error: ${e.toString()}')),
//   //       );
//   //     }
//   //   } finally {
//   //     if (mounted) {
//   //       setState(() {
//   //         _isLoading = false;
//   //       });
//   //     }
//   //   }
//   // }
//   // login_screen.dart (partial update)
// Future<void> _login() async {
//   String username = _usernameController.text.trim();
//   String password = _passwordController.text.trim();

//   if (username.isEmpty || password.isEmpty) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Please enter both username and password')),
//     );
//     return;
//   }

//   setState(() {
//     _isLoading = true;
//   });

//   try {
//     final result = await LoginService.login(username, password);
    
//     if (result['success'] == true) {
//       final LoginResponse user = result['user'];
//       final String role = user.role;
//       final String? sessionId = LoginService.getSessionCookie();

//       // Save authentication data
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('user_role', role);
//       await prefs.setString('user_email', user.email);
      
//       if (result['token'] != null) {
//         await AuthService.saveToken(result['token']);
//       }

//       if (sessionId != null) {
//         await prefs.setString('sessionId', sessionId);
//       }

//       // Navigate based on role
//       Widget destination;
//       switch (role) {
//         case 'admin':
//           destination = const HostDashboardScreen();
//           break;
//         case 'security':
//           destination = const SecurityDashboardScreen();
//           break;
//         case 'employee':
//           destination = const DashboardScreen();
//           break;
//         case 'visitor':
//           destination = const VisitorDashboardScreen();
//           break;
//         default:
//           throw Exception('Unknown user role: $role');
//       }
      
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => destination),
//         );
//       }
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(result['message'] ?? 'Login failed')),
//         );
//       }
//     }
//   } catch (e) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: ${e.toString()}')),
//       );
//     }
//   } finally {
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24),
//             child: ConstrainedBox(
//               constraints: BoxConstraints(
//                 maxWidth: 400,
//                 minHeight: MediaQuery.of(context).size.height * 0.9,
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Lets Sign You In',
//                     style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     'Welcome back, you\'ve been missed',
//                     style: TextStyle(fontSize: 15, color: Colors.black54),
//                   ),
//                   const SizedBox(height: 32),
//                   TextField(
//                     controller: _usernameController,
//                     decoration: InputDecoration(
//                       labelText: 'Username*',
//                       hintText: 'Enter your username',
//                       prefixIcon: const Icon(Icons.person_outline),
//                       filled: true,
//                       fillColor: const Color(0xFFF4F4F4),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   TextField(
//                     controller: _passwordController,
//                     obscureText: _obscurePassword,
//                     decoration: InputDecoration(
//                       labelText: 'Password*',
//                       hintText: 'Enter password',
//                       prefixIcon: const Icon(Icons.lock_outline),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                         ),
//                         onPressed: () {
//                           setState(() {
//                             _obscurePassword = !_obscurePassword;
//                           });
//                         },
//                       ),
//                       filled: true,
//                       fillColor: const Color(0xFFF4F4F4),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {
//                         // TODO: Add forgot password logic
//                       },
//                       child: const Text('Forgot Password ?', style: TextStyle(color: Colors.black54)),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _login,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       child: _isLoading
//                           ? const CircularProgressIndicator(color: Colors.white)
//                           : const Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Text(
//                                   'Sign In',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Icon(Icons.arrow_right_alt, color: Colors.white),
//                               ],
//                             ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Text("Don't have an account? ", style: TextStyle(fontSize: 16)),
//                       GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (context) => const RegisterScreen()),
//                           );
//                         },
//                         child: const Text(
//                           'Sign Up',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             decoration: TextDecoration.underline,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   if (!_oneSignalInitialized)
//                     const Padding(
//                       padding: EdgeInsets.only(top: 16.0),
//                       child: Text(
//                         'Initializing notifications...',
//                         style: TextStyle(color: Colors.grey),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }








