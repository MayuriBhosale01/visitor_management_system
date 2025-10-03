
//working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/signup_model.dart';
import 'package:visitor_management_system/Services/signup_service.dart';
import 'package:country_code_picker/country_code_picker.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  String _selectedUserType = 'Select Type';
  String _countryCode = '+91';
  bool _obscurePassword = true;
  bool _otpSent = false;
  bool _isLoading = false;
  String? _sessionId;
  int? _otpRecordId; // Changed to int type
  String? _errorMessage;

  final List<String> _userTypes = ['Visitor', 'Employee', 'Security'];
  final SignupService _signupService = SignupService();

  Future<void> _sendSignupRequest() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final mobile = _mobileController.text.trim();
    final fullMobileNumber = '$_countryCode$mobile';
    final userType = _selectedUserType.toLowerCase();

    debugPrint('=== SIGNUP REQUEST DATA ===');
    debugPrint('Name: $name');
    debugPrint('Email: $email');
    debugPrint('Password: $password');
    debugPrint('Mobile: $fullMobileNumber');
    debugPrint('User Type: $userType');
    debugPrint('==========================');

    if (name.isEmpty || 
        email.isEmpty || 
        password.isEmpty || 
        mobile.isEmpty ||
        _selectedUserType == 'Select Type') {
      final error = 'Please fill all fields';
      debugPrint('Validation Error: $error');
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
      return;
    }

    try {
      final signupModel = SignupModel(
        name: name,
        email: email,
        mobile: fullMobileNumber,
        password: password,
        role: userType,
      );

      debugPrint('Sending signup request with model: ${signupModel.toJson()}');

      final response = await _signupService.registerUser(signupModel);

      debugPrint('Received response from backend: $response');

      if (response['success'] == true) {
        setState(() {
          _otpSent = true;
          _sessionId = response['session_id'];
          _otpRecordId = response['otp_record_id']; // Direct assignment as int
          _isLoading = false;
        });
        
        debugPrint('OTP sent successfully to email: $email');
        debugPrint('Session ID: $_sessionId');
        debugPrint('OTP Record ID: $_otpRecordId');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'OTP sent to your email')),
        );
      } else {
        final error = response['message'] ?? 'Signup failed';
        debugPrint('Signup failed: $error');
        setState(() {
          _isLoading = false;
          _errorMessage = error;
        });
      }
    } catch (e) {
      debugPrint('Exception during signup: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error occurred: $e';
      });
    }
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final otp = _otpController.text.trim();

    debugPrint('=== OTP VERIFICATION DATA ===');
    debugPrint('OTP: $otp');
    debugPrint('Session ID: $_sessionId');
    debugPrint('OTP Record ID: $_otpRecordId');
    debugPrint('============================');

    if (otp.isEmpty) {
      final error = 'Please enter OTP';
      debugPrint('OTP Validation Error: $error');
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
      return;
    }

    if (_sessionId == null || _otpRecordId == null) {
      final error = 'Session expired. Please sign up again.';
      debugPrint('Session Validation Error: $error');
      setState(() {
        _isLoading = false;
        _errorMessage = error;
        _otpSent = false;
      });
      return;
    }

    try {
      final verifyOtpModel = VerifyOtpModel(
        sessionId: _sessionId!,
        otp: otp,
        otpRecordId: _otpRecordId!, // Using the int directly
      );

      debugPrint('Sending OTP verification with model: ${verifyOtpModel.toJson()}');

      final response = await _signupService.verifyOtp(verifyOtpModel);

      debugPrint('Received OTP verification response: $response');

      if (response['success'] == true) {
        debugPrint('OTP verification successful');
        debugPrint('User role: ${_selectedUserType.toLowerCase()}');
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', _selectedUserType.toLowerCase());
        
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created successfully! Please login')),
          );
        }
      } else {
        String errorMessage = response['message'] ?? 'OTP verification failed';
        
        if (errorMessage.toLowerCase().contains('invalid otp record') || 
            errorMessage.toLowerCase().contains('expired')) {
          setState(() {
            _otpSent = false;
            _sessionId = null;
            _otpRecordId = null;
          });
        }

        debugPrint('OTP verification failed: $errorMessage');
        setState(() {
          _isLoading = false;
          _errorMessage = errorMessage;
        });
      }
    } catch (e) {
      debugPrint('Exception during OTP verification: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error occurred: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Let's Sign up",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                "Welcome",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),

              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              // Name
              const Text("Name", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _nameController,
                hint: "Enter your name",
                icon: Icons.person,
                enabled: !_otpSent,
              ),
              const SizedBox(height: 16),

              // Email
              const Text("Email", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _emailController,
                hint: "Enter email address",
                icon: Icons.email,
                enabled: !_otpSent,
              ),
              const SizedBox(height: 16),

              // Mobile Number with Country Code
              const Text("Mobile Number", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4F4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: CountryCodePicker(
                      onChanged: (code) {
                        debugPrint('Country code changed to: ${code.dialCode}');
                        setState(() {
                          _countryCode = code.dialCode ?? '+91';
                        });
                      },
                      initialSelection: 'IN',
                      favorite: ['+91', 'IN'],
                      showCountryOnly: false,
                      showOnlyCountryWhenClosed: false,
                      alignLeft: false,
                      enabled: !_otpSent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      enabled: !_otpSent,
                      decoration: InputDecoration(
                        hintText: "Enter mobile number",
                        filled: true,
                        fillColor: const Color(0xFFF4F4F4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // User Type
              const Text("User Type", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<String>(
                  value: _selectedUserType == 'Select Type' ? null : _selectedUserType,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),  
                  hint: const Text('Select Type'),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                  items: _userTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: _otpSent 
                      ? null 
                      : (value) {
                          debugPrint('User type changed to: $value');
                          setState(() => _selectedUserType = value!);
                        },
                ),
              ),
              const SizedBox(height: 16),

              // Password
              const Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _passwordController,
                hint: "Enter password",
                icon: Icons.lock,
                isPassword: true,
                enabled: !_otpSent,
              ),
              const SizedBox(height: 16),

              // OTP Field (visible only after signup)
              if (_otpSent) ...[
                const Text("OTP Verification", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _otpController,
                  hint: "Enter 6-digit OTP",
                  icon: Icons.email,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                Text(
                  "OTP sent to ${_emailController.text.trim()}",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 14),

              // Sign Up or Verify OTP Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading 
                      ? null 
                      : _otpSent ? _verifyOtp : _sendSignupRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _otpSent ? Colors.green : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _otpSent ? "Verify OTP" : "Sign up",
                          style: const TextStyle(
                            fontSize: 16, 
                            color: Colors.white
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Already have an account
              if (!_otpSent)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an Account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Sign in",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    )
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool enabled = true,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () {
                  debugPrint('Password visibility toggled');
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF4F4F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}



















// //working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/signup_model.dart';
// import 'package:visitor_management_system/Services/signup_service.dart';
// import 'package:country_code_picker/country_code_picker.dart';

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _otpController = TextEditingController();
//   String _selectedUserType = 'Select Type';
//   String _countryCode = '+91';
//   bool _obscurePassword = true;
//   bool _otpSent = false;
//   bool _isLoading = false;
//   String? _sessionId;
//   int? _otpRecordId; // Changed to int type
//   String? _errorMessage;

//   final List<String> _userTypes = ['Visitor', 'Employee', 'Security'];
//   final SignupService _signupService = SignupService();

//   Future<void> _sendSignupRequest() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     final name = _nameController.text.trim();
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();
//     final mobile = _mobileController.text.trim();
//     final fullMobileNumber = '$_countryCode$mobile';
//     final userType = _selectedUserType.toLowerCase();

//     debugPrint('=== SIGNUP REQUEST DATA ===');
//     debugPrint('Name: $name');
//     debugPrint('Email: $email');
//     debugPrint('Password: $password');
//     debugPrint('Mobile: $fullMobileNumber');
//     debugPrint('User Type: $userType');
//     debugPrint('==========================');

//     if (name.isEmpty || 
//         email.isEmpty || 
//         password.isEmpty || 
//         mobile.isEmpty ||
//         _selectedUserType == 'Select Type') {
//       final error = 'Please fill all fields';
//       debugPrint('Validation Error: $error');
//       setState(() {
//         _isLoading = false;
//         _errorMessage = error;
//       });
//       return;
//     }

//     try {
//       final signupModel = SignupModel(
//         name: name,
//         email: email,
//         mobile: fullMobileNumber,
//         password: password,
//         role: userType,
//       );

//       debugPrint('Sending signup request with model: ${signupModel.toJson()}');

//       final response = await _signupService.registerUser(signupModel);

//       debugPrint('Received response from backend: $response');

//       if (response['success'] == true) {
//         setState(() {
//           _otpSent = true;
//           _sessionId = response['session_id'];
//           _otpRecordId = response['otp_record_id']; // Direct assignment as int
//           _isLoading = false;
//         });
        
//         debugPrint('OTP sent successfully to email: $email');
//         debugPrint('Session ID: $_sessionId');
//         debugPrint('OTP Record ID: $_otpRecordId');
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response['message'] ?? 'OTP sent to your email')),
//         );
//       } else {
//         final error = response['message'] ?? 'Signup failed';
//         debugPrint('Signup failed: $error');
//         setState(() {
//           _isLoading = false;
//           _errorMessage = error;
//         });
//       }
//     } catch (e) {
//       debugPrint('Exception during signup: $e');
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Error occurred: $e';
//       });
//     }
//   }

//   Future<void> _verifyOtp() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     final otp = _otpController.text.trim();

//     debugPrint('=== OTP VERIFICATION DATA ===');
//     debugPrint('OTP: $otp');
//     debugPrint('Session ID: $_sessionId');
//     debugPrint('OTP Record ID: $_otpRecordId');
//     debugPrint('============================');

//     if (otp.isEmpty) {
//       final error = 'Please enter OTP';
//       debugPrint('OTP Validation Error: $error');
//       setState(() {
//         _isLoading = false;
//         _errorMessage = error;
//       });
//       return;
//     }

//     if (_sessionId == null || _otpRecordId == null) {
//       final error = 'Session expired. Please sign up again.';
//       debugPrint('Session Validation Error: $error');
//       setState(() {
//         _isLoading = false;
//         _errorMessage = error;
//         _otpSent = false;
//       });
//       return;
//     }

//     try {
//       final verifyOtpModel = VerifyOtpModel(
//         sessionId: _sessionId!,
//         otp: otp,
//         otpRecordId: _otpRecordId!, // Using the int directly
//       );

//       debugPrint('Sending OTP verification with model: ${verifyOtpModel.toJson()}');

//       final response = await _signupService.verifyOtp(verifyOtpModel);

//       debugPrint('Received OTP verification response: $response');

//       if (response['success'] == true) {
//         debugPrint('OTP verification successful');
//         debugPrint('User role: ${_selectedUserType.toLowerCase()}');
        
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('user_role', _selectedUserType.toLowerCase());
        
//         if (mounted) {
//           Navigator.pop(context);
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Account created successfully! Please login')),
//           );
//         }
//       } else {
//         String errorMessage = response['message'] ?? 'OTP verification failed';
        
//         if (errorMessage.toLowerCase().contains('invalid otp record') || 
//             errorMessage.toLowerCase().contains('expired')) {
//           setState(() {
//             _otpSent = false;
//             _sessionId = null;
//             _otpRecordId = null;
//           });
//         }

//         debugPrint('OTP verification failed: $errorMessage');
//         setState(() {
//           _isLoading = false;
//           _errorMessage = errorMessage;
//         });
//       }
//     } catch (e) {
//       debugPrint('Exception during OTP verification: $e');
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Error occurred: $e';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Let's Sign up",
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 4),
//               const Text(
//                 "Welcome",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
//               ),
//               const SizedBox(height: 24),

//               if (_errorMessage != null)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 16),
//                   child: Text(
//                     _errorMessage!,
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),

//               // Name
//               const Text("Name", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _nameController,
//                 hint: "Enter your name",
//                 icon: Icons.person,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // Email
//               const Text("Email", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _emailController,
//                 hint: "Enter email address",
//                 icon: Icons.email,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // Mobile Number with Country Code
//               const Text("Mobile Number", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF4F4F4),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: CountryCodePicker(
//                       onChanged: (code) {
//                         debugPrint('Country code changed to: ${code.dialCode}');
//                         setState(() {
//                           _countryCode = code.dialCode ?? '+91';
//                         });
//                       },
//                       initialSelection: 'IN',
//                       favorite: ['+91', 'IN'],
//                       showCountryOnly: false,
//                       showOnlyCountryWhenClosed: false,
//                       alignLeft: false,
//                       enabled: !_otpSent,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: TextField(
//                       controller: _mobileController,
//                       keyboardType: TextInputType.phone,
//                       enabled: !_otpSent,
//                       decoration: InputDecoration(
//                         hintText: "Enter mobile number",
//                         filled: true,
//                         fillColor: const Color(0xFFF4F4F4),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(16),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               // User Type
//               const Text("User Type", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Container(
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF4F4F4),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: DropdownButtonFormField<String>(
//                   value: _selectedUserType == 'Select Type' ? null : _selectedUserType,
//                   isExpanded: true,
//                   icon: const Icon(Icons.keyboard_arrow_down),  
//                   hint: const Text('Select Type'),
//                   decoration: const InputDecoration(
//                     border: InputBorder.none,
//                   ),
//                   items: _userTypes.map((type) {
//                     return DropdownMenuItem(
//                       value: type,
//                       child: Text(type),
//                     );
//                   }).toList(),
//                   onChanged: _otpSent 
//                       ? null 
//                       : (value) {
//                           debugPrint('User type changed to: $value');
//                           setState(() => _selectedUserType = value!);
//                         },
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Password
//               const Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _passwordController,
//                 hint: "Enter password",
//                 icon: Icons.lock,
//                 isPassword: true,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // OTP Field (visible only after signup)
//               if (_otpSent) ...[
//                 const Text("OTP Verification", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 8),
//                 _buildTextField(
//                   controller: _otpController,
//                   hint: "Enter 6-digit OTP",
//                   icon: Icons.email,
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   "OTP sent to ${_emailController.text.trim()}",
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                     fontSize: 12,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               const SizedBox(height: 14),

//               // Sign Up or Verify OTP Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isLoading 
//                       ? null 
//                       : _otpSent ? _verifyOtp : _sendSignupRequest,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: _otpSent ? Colors.green : Colors.black,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : Text(
//                           _otpSent ? "Verify OTP" : "Sign up",
//                           style: const TextStyle(
//                             fontSize: 16, 
//                             color: Colors.white
//                           ),
//                         ),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Already have an account
//               if (!_otpSent)
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Already have an Account? "),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pop(context);
//                       },
//                       child: const Text(
//                         "Sign in",
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           decoration: TextDecoration.underline,
//                         ),
//                       ),
//                     )
//                   ],
//                 )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     bool isPassword = false,
//     bool enabled = true,
//     TextInputType? keyboardType,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: isPassword ? _obscurePassword : false,
//       enabled: enabled,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         hintText: hint,
//         prefixIcon: Icon(icon),
//         suffixIcon: isPassword
//             ? IconButton(
//                 icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
//                 onPressed: () {
//                   debugPrint('Password visibility toggled');
//                   setState(() => _obscurePassword = !_obscurePassword);
//                 },
//               )
//             : null,
//         filled: true,
//         fillColor: const Color(0xFFF4F4F4),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }















//  otp sent to email id    --------------------------------------------------------------
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/signup_model.dart';
// import 'package:visitor_management_system/Services/signup_service.dart';
// import 'package:country_code_picker/country_code_picker.dart';

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _otpController = TextEditingController();
//   String _selectedUserType = 'Select Type';
//   String _countryCode = '+1';
//   bool _obscurePassword = true;
//   bool _otpSent = false;
//   bool _isLoading = false;
//   String? _sessionId;
//   String? _otpRecordId;
//   String? _errorMessage;

//   final List<String> _userTypes = ['Visitor', 'Employee', 'Security'];
//   final SignupService _signupService = SignupService();

//   Future<void> _sendSignupRequest() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     final name = _nameController.text.trim();
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();
//     final mobile = _mobileController.text.trim();
//     final fullMobileNumber = '$_countryCode$mobile';
//     final userType = _selectedUserType.toLowerCase();

//     if (name.isEmpty || 
//         email.isEmpty || 
//         password.isEmpty || 
//         mobile.isEmpty ||
//         _selectedUserType == 'Select Type') {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Please fill all fields';
//       });
//       return;
//     }

//     try {
//       final signupModel = SignupModel(
//         name: name,
//         email: email,
//         mobile: fullMobileNumber,
//         password: password,
//         role: userType,
//       );

//       final response = await _signupService.registerUser(signupModel);

//       if (response['success'] == true) {
//         setState(() {
//           _otpSent = true;
//           _sessionId = response['session_id'];
//           _otpRecordId = response['otp_record_id'];
//           _isLoading = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response['message'] ?? 'OTP sent successfully')),
//         );
//       } else {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = response['message'] ?? 'Signup failed';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Error occurred: $e';
//       });
//     }
//   }

//   Future<void> _verifyOtp() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     final otp = _otpController.text.trim();

//     if (otp.isEmpty || _sessionId == null || _otpRecordId == null) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Please enter OTP and try again';
//       });
//       return;
//     }

//     try {
//       final verifyOtpModel = VerifyOtpModel(
//         sessionId: _sessionId!,
//         otp: otp,
//         otpRecordId: _otpRecordId!,
//       );

//       final response = await _signupService.verifyOtp(verifyOtpModel);

//       if (response['success'] == true) {
//         // Save user data and navigate to home screen
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('user_role', _selectedUserType.toLowerCase());
        
//         Navigator.pop(context); // Go back to login screen
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Account created successfully! Please login')),
//         );
//       } else {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = response['message'] ?? 'OTP verification failed';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Error occurred: $e';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Let's Sign up",
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 4),
//               const Text(
//                 "Welcome",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
//               ),
//               const SizedBox(height: 24),

//               if (_errorMessage != null)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 16),
//                   child: Text(
//                     _errorMessage!,
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),

//               // Name
//               const Text("Name", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _nameController,
//                 hint: "Enter your name",
//                 icon: Icons.person,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // Email
//               const Text("Email", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _emailController,
//                 hint: "Enter email address",
//                 icon: Icons.email,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // Mobile Number with Country Code
//               const Text("Mobile Number", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF4F4F4),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: CountryCodePicker(
//                       onChanged: (code) {
//                         setState(() {
//                           _countryCode = code.dialCode ?? '+1';
//                         });
//                       },
//                       initialSelection: 'US',
//                       favorite: ['+1', 'US'],
//                       showCountryOnly: false,
//                       showOnlyCountryWhenClosed: false,
//                       alignLeft: false,
//                       enabled: !_otpSent,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: TextField(
//                       controller: _mobileController,
//                       keyboardType: TextInputType.phone,
//                       enabled: !_otpSent,
//                       decoration: InputDecoration(
//                         hintText: "Enter mobile number",
//                         filled: true,
//                         fillColor: const Color(0xFFF4F4F4),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(16),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               // User Type
//               const Text("User Type", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Container(
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF4F4F4),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: DropdownButtonFormField<String>(
//                   value: _selectedUserType == 'Select Type' ? null : _selectedUserType,
//                   isExpanded: true,
//                   icon: const Icon(Icons.keyboard_arrow_down),  
//                   hint: const Text('Select Type'),
//                   decoration: const InputDecoration(
//                     border: InputBorder.none,
//                   ),
//                   items: _userTypes.map((type) {
//                     return DropdownMenuItem(
//                       value: type,
//                       child: Text(type),
//                     );
//                   }).toList(),
//                   onChanged: _otpSent 
//                       ? null 
//                       : (value) {
//                           setState(() => _selectedUserType = value!);
//                         },
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Password
//               const Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               _buildTextField(
//                 controller: _passwordController,
//                 hint: "Enter password",
//                 icon: Icons.lock,
//                 isPassword: true,
//                 enabled: !_otpSent,
//               ),
//               const SizedBox(height: 16),

//               // OTP Field (visible only after signup)
//               if (_otpSent) ...[
//                 const Text("OTP", style: TextStyle(fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 _buildTextField(
//                   controller: _otpController,
//                   hint: "Enter OTP received",
//                   icon: Icons.sms,
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               const SizedBox(height: 14),

//               // Sign Up or Verify OTP Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isLoading 
//                       ? null 
//                       : _otpSent ? _verifyOtp : _sendSignupRequest,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: _otpSent ? Colors.green : Colors.black,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(
//                               _otpSent ? "Verify OTP" : "Sign up",
//                               style: const TextStyle(
//                                 fontSize: 16, 
//                                 color: Colors.white
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Icon(
//                               _otpSent ? Icons.verified : Icons.arrow_forward,
//                               color: Colors.white,
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Already have an account
//               if (!_otpSent)
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Already have an Account? "),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pop(context);
//                       },
//                       child: const Text(
//                         "Sign in",
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           decoration: TextDecoration.underline,
//                         ),
//                       ),
//                     )
//                   ],
//                 )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     bool isPassword = false,
//     bool enabled = true,
//     TextInputType? keyboardType,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: isPassword ? _obscurePassword : false,
//       enabled: enabled,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         hintText: hint,
//         prefixIcon: Icon(icon),
//         suffixIcon: isPassword
//             ? IconButton(
//                 icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
//                 onPressed: () {
//                   setState(() => _obscurePassword = !_obscurePassword);
//                 },
//               )
//             : null,
//         filled: true,
//         fillColor: const Color(0xFFF4F4F4),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }
