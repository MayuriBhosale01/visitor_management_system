//Search with dropdown is properly working now
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:visitor_management_system/Model/checkin_model.dart';
import 'package:visitor_management_system/Services/checkin_service.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final formKey = GlobalKey<FormState>();
  final isLoading = false.obs;
  final showOtpField = false.obs;
  final otpController = TextEditingController();
  final visitorEntryId = Rxn<int>();
  final RxBool canResendOtp = true.obs;
  final RxInt resendCountdown = 30.obs;
  final _isFormDirty = false.obs;

  // Dropdown values
  final RxList<Visitor> visitors = <Visitor>[].obs;
  final RxList<Employee> employees = <Employee>[].obs;
  final RxList<Room> rooms = <Room>[].obs;
  
  final Rxn<Visitor> selectedVisitor = Rxn<Visitor>();
  final Rxn<Employee> selectedEmployee = Rxn<Employee>();
  final Rxn<Room> selectedRoom = Rxn<Room>();

  // Form controllers
  final numberOfPersonsController = TextEditingController();
  final vehicleNumberController = TextEditingController();
  final natureOfVisitController = TextEditingController();
  final organizationController = TextEditingController();
  final isAlumni = false.obs;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    visitorEntryId.listen((id) {
      debugPrint('VisitorEntryId updated: $id');
    });
  }

  Future<void> _loadInitialData() async {
    try {
      await Future.wait([
        _loadVisitors(),
        _loadEmployees(),
        _loadRooms(),
      ]);
    } catch (e) {
      _showErrorSnackbar('Failed to load initial data', e);
    }
  }

  @override
  void dispose() {
    numberOfPersonsController.dispose();
    vehicleNumberController.dispose();
    natureOfVisitController.dispose();
    organizationController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Future<void> _loadVisitors() async {
    try {
      final visitorList = await CheckInService.getVisitors();
      visitors.assignAll(visitorList.where((v) => v.id != -1));
    } catch (e) {
      _showErrorSnackbar('Failed to load visitors', e);
    }
  }

  Future<void> _loadEmployees() async {
    try {
      final employeeList = await CheckInService.getEmployees();
      employees.assignAll(employeeList);
    } catch (e) {
      _showErrorSnackbar('Failed to load employees', e);
    }
  }

  Future<void> _loadRooms() async {
    try {
      final roomList = await CheckInService.getRooms();
      rooms.assignAll(roomList);
    } catch (e) {
      _showErrorSnackbar('Failed to load rooms', e);
    }
  }

  Future<void> _submitForm() async {
    if (!formKey.currentState!.validate()) return;
    
    final missingFields = [
      if (selectedVisitor.value == null) 'Visitor',
      if (selectedEmployee.value == null) 'Person to Meet',
      if (selectedRoom.value == null) 'Room',
    ];
    
    if (missingFields.isNotEmpty) {
      Get.snackbar('Missing Fields', 'Please select: ${missingFields.join(', ')}');
      return;
    }

    try {
      isLoading.value = true;
      
      final checkInData = CheckInData(
        visitorId: selectedVisitor.value!.id,
        employeeId: selectedEmployee.value!.id,
        roomId: selectedRoom.value!.id,
        numberOfPersons: int.parse(numberOfPersonsController.text.trim()),
        vehicleNumber: vehicleNumberController.text.trim(),
        natureOfVisit: natureOfVisitController.text.trim(),
        organization: isAlumni.value ? organizationController.text.trim() : null,
        isAlumni: isAlumni.value,
      );

      final result = await CheckInService.submitCheckIn(checkInData);
      
      if (result.success) {
        if (result.data != null && result.data!['visitor_entry_id'] != null) {
          visitorEntryId.value = result.data!['visitor_entry_id'] as int;
          debugPrint('Stored visitor_entry_id: ${visitorEntryId.value}');
        } else {
          throw Exception('Missing visitor_entry_id in response');
        }
        
        showOtpField.value = true;
        Get.snackbar(
          'Success', 
          'OTP sent to visitor\'s mobile',
          backgroundColor: Colors.green,
        );
      } else {
        Get.snackbar('Error', result.message);
      }
    } catch (e) {
      _showErrorSnackbar('Check-in failed', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _verifyOtp() async {
    if (otpController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter OTP');
      return;
    }

    final currentEntryId = visitorEntryId.value;
    if (currentEntryId == null) {
      debugPrint('Current visitorEntryId state: $visitorEntryId');
      debugPrint('Full state dump: ${toString()}');
      
      Get.snackbar(
        'System Error', 
        'Missing visitor reference. Please try check-in again.',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    try {
      isLoading.value = true;
      
      debugPrint('Verifying OTP for entry: $currentEntryId');
      final result = await CheckInService.verifyOtp(
        currentEntryId,
        otpController.text.trim(),
      );

      if (result.success) {
        _resetForm();
        Get.back(result: true);
        Get.snackbar(
          'Success', 
          'Check-in completed!',
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar('Success', result.message);
      }
    } catch (e) {
      _showErrorSnackbar('OTP Verification Failed', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _resendOtp() async {
    if (!canResendOtp.value || visitorEntryId.value == null) {
      return;
    }
    
    try {
      isLoading.value = true;
      canResendOtp.value = false;
      
      resendCountdown.value = 30;
      final timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (resendCountdown.value > 0) {
          resendCountdown.value--;
        } else {
          timer.cancel();
          canResendOtp.value = true;
        }
      });

      final result = await CheckInService.resendOtp(visitorEntryId.value!);
      
      if (result.success) {
        Get.snackbar(
          'Success', 
          'OTP resent to visitor\'s mobile',
          backgroundColor: Colors.green,
        );
      } else {
        Get.snackbar(
          'Error', 
          result.message,
          backgroundColor: Colors.red,
        );
        timer.cancel();
        canResendOtp.value = true;
        resendCountdown.value = 30;
      }
    } catch (e) {
      _showErrorSnackbar('Failed to resend OTP', e);
      canResendOtp.value = true;
      resendCountdown.value = 30;
    } finally {
      isLoading.value = false;
    }
  }

  void _showErrorSnackbar(String title, dynamic error) {
    final message = error is String ? error : error.toString();
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 5),
    );
  }

  void _resetForm() {
    formKey.currentState?.reset();
    selectedVisitor.value = null;
    selectedEmployee.value = null;
    selectedRoom.value = null;
    numberOfPersonsController.clear();
    vehicleNumberController.clear();
    natureOfVisitController.clear();
    organizationController.clear();
    otpController.clear();
    showOtpField.value = false;
    isAlumni.value = false;
    visitorEntryId.value = null;
    canResendOtp.value = true;
    resendCountdown.value = 30;
    _isFormDirty.value = false;
  }

  Widget _buildDropdown<T>({
    required String label,
    required Rxn<T> selectedValue,
    required RxList<T> items,
    required String Function(T) displayText,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Obx(() {
          return DropdownSearch<T>(
            popupProps: PopupProps.menu(
              showSearchBox: true,
              searchFieldProps: TextFieldProps(
                decoration: InputDecoration(
                  hintText: "Search $label...",
                  border: const OutlineInputBorder(),
                ),
              ),
              itemBuilder: (context, item, isSelected) => ListTile(
                title: Text(displayText(item)),
              ),
            ),
            items: items,
            selectedItem: selectedValue.value,
            itemAsString: displayText,
            dropdownDecoratorProps: DropDownDecoratorProps(
              dropdownSearchDecoration: InputDecoration(
                hintText: "Select $label",
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
            onChanged: (value) {
              selectedValue.value = value;
              _isFormDirty.value = true;
            },
            validator: required ? (v) => v == null ? 'Please select a $label' : null : null,
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildField(
    String label,
    String hint,
    TextEditingController ctrl, {
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          inputFormatters: inputFormatters,
          decoration: _inputDecoration(hint),
          validator: required 
              ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
              : null,
          onChanged: (value) => _isFormDirty.value = true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[200],
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_isFormDirty.value) {
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Saved Changes'),
              content: const Text('You have saved changes. Are you sure you want to exit?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Exit'),
                ),
              ],
            ),
          );
          return shouldExit ?? false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Check-In Visitor'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadInitialData,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _buildDropdown<Visitor>(
                  label: 'Visitor',
                  selectedValue: selectedVisitor,
                  items: visitors,
                  displayText: (v) => '${v.name} (${v.mobile})',
                ),
                
                _buildDropdown<Employee>(
                  label: 'Person to Meet',
                  selectedValue: selectedEmployee,
                  items: employees,
                  displayText: (e) => '${e.name} (${e.department})',
                ),
                
                _buildDropdown<Room>(
                  label: 'Room',
                  selectedValue: selectedRoom,
                  items: rooms,
                  displayText: (r) => r.name,
                ),
                
                _buildField(
                  'Number of Persons',
                  'Enter number of persons',
                  numberOfPersonsController,
                  type: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty 
                      ? 'Required' 
                      : int.tryParse(v) == null 
                          ? 'Enter valid number' 
                          : null,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                
                _buildField(
                  'Vehicle Number',
                  'Enter vehicle number (optional)',
                  vehicleNumberController,
                  required: false,
                ),
                
                _buildField(
                  'Nature of Visit',
                  'Enter nature of visit',
                  natureOfVisitController,
                ),
                
                // Obx(() => Column(
                //   children: [
                //     SwitchListTile(
                //       title: const Text('Is Alumni?'),
                //       value: isAlumni.value,
                //       onChanged: (value) {
                //         isAlumni.value = value;
                //         _isFormDirty.value = true;
                //       },
                //     ),
                //     if (isAlumni.value) 
                //       _buildField(
                //         'Organization',
                //         'Enter organization name',
                //         organizationController,
                //       ),
                //   ],
                // )),
                
                Obx(() => showOtpField.value
                    ? Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildField(
                            'OTP',
                            'Enter 6-digit OTP',
                            otpController,
                            type: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) => v == null || v.isEmpty 
                                ? 'OTP is required' 
                                : v.length != 6 
                                    ? 'OTP must be 6 digits'
                                    : null,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _verifyOtp,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Verify OTP', style: TextStyle(fontSize: 16)),
                          ),
                          const SizedBox(height: 16),
                          Obx(() => canResendOtp.value
                              ? TextButton(
                                  onPressed: _resendOtp,
                                  child: const Text('Resend OTP'),
                                )
                              : Text(
                                  'Resend OTP in ${resendCountdown.value}s',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                          ),
                        ],
                      )
                    : const SizedBox()),
                
                Obx(() => isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : !showOtpField.value 
                        ? ElevatedButton(
                            onPressed: _submitForm,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Submit Check-In'),
                          )
                        : const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
















// //Code is working otp send and verified Id also getting,resend otp also working
// import 'dart:async'; 
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/checkin_model.dart';
// import 'package:visitor_management_system/Services/checkin_service.dart';

// class CheckInScreen extends StatefulWidget {
//   const CheckInScreen({super.key});

//   @override
//   State<CheckInScreen> createState() => _CheckInScreenState();
// }

// class _CheckInScreenState extends State<CheckInScreen> {
//   final formKey = GlobalKey<FormState>();
//   final isLoading = false.obs;
//   final showOtpField = false.obs;
//   final otpController = TextEditingController();
//   final visitorEntryId = Rxn<int>();
//   final RxBool canResendOtp = true.obs;
//   final RxInt resendCountdown = 30.obs;
//   final _isFormDirty = false.obs;

//   // Dropdown values
//   final RxList<Visitor> visitors = <Visitor>[].obs;
//   final RxList<Employee> employees = <Employee>[].obs;
//   final RxList<Room> rooms = <Room>[].obs;
  
//   final Rxn<Visitor> selectedVisitor = Rxn<Visitor>();
//   final Rxn<Employee> selectedEmployee = Rxn<Employee>();
//   final Rxn<Room> selectedRoom = Rxn<Room>();

//   // Form controllers
//   final numberOfPersonsController = TextEditingController();
//   final vehicleNumberController = TextEditingController();
//   final natureOfVisitController = TextEditingController();
//   final organizationController = TextEditingController();
  
//   final isAlumni = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//     visitorEntryId.listen((id) {
//       debugPrint('VisitorEntryId updated: $id');
//     });
//   }

//   Future<void> _loadInitialData() async {
//     try {
//       await Future.wait([
//         _loadVisitors(),
//         _loadEmployees(),
//         _loadRooms(),
//       ]);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load initial data', e);
//     }
//   }

//   @override
//   void dispose() {
//     numberOfPersonsController.dispose();
//     vehicleNumberController.dispose();
//     natureOfVisitController.dispose();
//     organizationController.dispose();
//     otpController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadVisitors() async {
//     try {
//       final visitorList = await CheckInService.getVisitors();
//       visitors.assignAll(visitorList.where((v) => v.id != -1));
//     } catch (e) {
//       _showErrorSnackbar('Failed to load visitors', e);
//     }
//   }

//   Future<void> _loadEmployees() async {
//     try {
//       final employeeList = await CheckInService.getEmployees();
//       employees.assignAll(employeeList);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load employees', e);
//     }
//   }

//   Future<void> _loadRooms() async {
//     try {
//       final roomList = await CheckInService.getRooms();
//       rooms.assignAll(roomList);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load rooms', e);
//     }
//   }

//   Future<void> _submitForm() async {
//     if (!formKey.currentState!.validate()) return;
    
//     final missingFields = [
//       if (selectedVisitor.value == null) 'Visitor',
//       if (selectedEmployee.value == null) 'Person to Meet',
//       if (selectedRoom.value == null) 'Room',
//     ];
    
//     if (missingFields.isNotEmpty) {
//       Get.snackbar('Missing Fields', 'Please select: ${missingFields.join(', ')}');
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       final checkInData = CheckInData(
//         visitorId: selectedVisitor.value!.id,
//         employeeId: selectedEmployee.value!.id,
//         roomId: selectedRoom.value!.id,
//         numberOfPersons: int.parse(numberOfPersonsController.text.trim()),
//         vehicleNumber: vehicleNumberController.text.trim(),
//         natureOfVisit: natureOfVisitController.text.trim(),
//         organization: isAlumni.value ? organizationController.text.trim() : null,
//         isAlumni: isAlumni.value,
//       );

//       final result = await CheckInService.submitCheckIn(checkInData);
      
//       if (result.success) {
//         if (result.data != null && result.data!['visitor_entry_id'] != null) {
//           visitorEntryId.value = result.data!['visitor_entry_id'] as int;
//           debugPrint('Stored visitor_entry_id: ${visitorEntryId.value}');
//         } else {
//           throw Exception('Missing visitor_entry_id in response');
//         }
        
//         showOtpField.value = true;
//         Get.snackbar(
//           'Success', 
//           'OTP sent to visitor\'s mobile',
//           backgroundColor: Colors.green,
//         );
//       } else {
//         Get.snackbar('Error', result.message);
//       }
//     } catch (e) {
//       _showErrorSnackbar('Check-in failed', e);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _verifyOtp() async {
//     if (otpController.text.isEmpty) {
//       Get.snackbar('Error', 'Please enter OTP');
//       return;
//     }

//     final currentEntryId = visitorEntryId.value;
//     if (currentEntryId == null) {
//       debugPrint('Current visitorEntryId state: $visitorEntryId');
//       debugPrint('Full state dump: ${toString()}');
      
//       Get.snackbar(
//         'System Error', 
//         'Missing visitor reference. Please try check-in again.',
//         duration: const Duration(seconds: 5),
//       );
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       debugPrint('Verifying OTP for entry: $currentEntryId');
//       final result = await CheckInService.verifyOtp(
//         currentEntryId,
//         otpController.text.trim(),
//       );

//       if (result.success) {
//         _resetForm();
//         Get.back(result: true);
//         Get.snackbar(
//           'Success', 
//           'Check-in completed!',
//           duration: const Duration(seconds: 3),
//         );
//       } else {
//         Get.snackbar('Error', result.message);
//       }
//     } catch (e) {
//       _showErrorSnackbar('OTP Verification Failed', e);
//     } finally {
//       isLoading.value = false;
//     }
//   }

// Future<void> _resendOtp() async {
//   if (!canResendOtp.value || visitorEntryId.value == null) {
//     debugPrint('⏸️ [Resend OTP] Resend blocked - canResend: ${canResendOtp.value}, entryId: ${visitorEntryId.value}');
//     return;
//   }
  
//   try {
//     debugPrint('🔄 [Resend OTP] Starting resend OTP process');
//     isLoading.value = true;
//     canResendOtp.value = false;
    
//     // Start countdown timer
//     resendCountdown.value = 30;
//     final timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (resendCountdown.value > 0) {
//         resendCountdown.value--;
//         debugPrint('⏳ [Resend OTP] Countdown: ${resendCountdown.value}s remaining');
//       } else {
//         timer.cancel();
//         canResendOtp.value = true;
//         debugPrint('🔄 [Resend OTP] Resend available again');
//       }
//     });

//     debugPrint('📞 [Resend OTP] Calling resendOtp API with entryId: ${visitorEntryId.value}');
//     final result = await CheckInService.resendOtp(visitorEntryId.value!);
    
//     if (result.success) {
//       debugPrint('✅ [Resend OTP] API call successful');
//       Get.snackbar(
//         'Success', 
//         'OTP resent to visitor\'s mobile',
//         backgroundColor: Colors.green,
//       );
      
//       // For debugging purposes, show OTP in console if available
//       if (result.data != null && result.data!['otp'] != null) {
//         debugPrint('🔢 [Resend OTP] New OTP: ${result.data!['otp']}');
//       }
//     } else {
//       debugPrint('❌ [Resend OTP] API returned error: ${result.message}');
//       Get.snackbar(
//         'Error', 
//         result.message,
//         backgroundColor: Colors.red,
//       );
//       // Reset timer if failed
//       timer.cancel();
//       canResendOtp.value = true;
//       resendCountdown.value = 30;
//     }
//   } catch (e) {
//     debugPrint('❗❗ [Resend OTP] Exception occurred: ${e.toString()}');
    
//     // Handle authentication errors specifically
//     if (e.toString().contains('Authentication required')) {
//       Get.snackbar(
//         'Session Expired', 
//         'Please login again to continue',
//         backgroundColor: Colors.red,
//         duration: const Duration(seconds: 5),
//       );
//       // You might want to navigate to login screen here
//       // Get.offAllNamed('/login');
//     } else {
//       _showErrorSnackbar('Failed to resend OTP', e);
//     }
    
//     // Reset timer if error occurred
//     canResendOtp.value = true;
//     resendCountdown.value = 30;
//   } finally {
//     isLoading.value = false;
//     debugPrint('🏁 [Resend OTP] Process completed');
//   }
// }

//   void _showErrorSnackbar(String title, dynamic error) {
//     final message = error is String ? error : error.toString();
//     Get.snackbar(
//       title,
//       message,
//       backgroundColor: Colors.red,
//       colorText: Colors.white,
//       duration: const Duration(seconds: 5),
//     );
//   }

//   void _resetForm() {
//     formKey.currentState?.reset();
//     selectedVisitor.value = null;
//     selectedEmployee.value = null;
//     selectedRoom.value = null;
//     numberOfPersonsController.clear();
//     vehicleNumberController.clear();
//     natureOfVisitController.clear();
//     organizationController.clear();
//     otpController.clear();
//     showOtpField.value = false;
//     isAlumni.value = false;
//     visitorEntryId.value = null;
//     canResendOtp.value = true;
//     resendCountdown.value = 30;
//     _isFormDirty.value = false;
//   }

//   Widget _buildDropdown<T>({
//   required String label,
//   required Rxn<T> selectedValue,
//   required RxList<T> items,
//   required String Function(T) displayText,
//   bool required = true,
// }) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//       const SizedBox(height: 6),
//       Obx(() {
//         return DropdownButtonFormField<T>(
//           value: selectedValue.value,
//           decoration: _inputDecoration('Select $label'),
//           isExpanded: true,
//           items: items.map((item) => DropdownMenuItem<T>(
//             value: item,
//             child: Text(displayText(item)),
//           )).toList(),
//           onChanged: (value) {
//             selectedValue.value = value;
//             _isFormDirty.value = true;
//           },
//           validator: required ? (v) => v == null ? 'Please select a $label' : null : null,
//         );
//       }),
//       const SizedBox(height: 16),
//     ],
//   );
// }

//   Widget _buildField(
//     String label,
//     String hint,
//     TextEditingController ctrl, {
//     TextInputType type = TextInputType.text,
//     String? Function(String?)? validator,
//     List<TextInputFormatter>? inputFormatters,
//     bool required = true,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         TextFormField(
//           controller: ctrl,
//           keyboardType: type,
//           inputFormatters: inputFormatters,
//           decoration: _inputDecoration(hint),
//           validator: required 
//               ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//               : null,
//           onChanged: (value) => _isFormDirty.value = true,
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }

//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       filled: true,
//       fillColor: Colors.grey[200],
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         if (_isFormDirty.value) {
//           final shouldExit = await showDialog<bool>(
//             context: context,
//             builder: (context) => AlertDialog(
//               title: const Text('Unsaved Changes'),
//               content: const Text('You have unsaved changes. Are you sure you want to exit?'),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, false),
//                   child: const Text('Cancel'),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, true),
//                   child: const Text('Exit'),
//                 ),
//               ],
//             ),
//           );
//           return shouldExit ?? false;
//         }
//         return true;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Check-In Visitor'),
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: _loadInitialData,
//             ),
//           ],
//         ),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: formKey,
//             child: Column(
//               children: [
//                 _buildDropdown<Visitor>(
//                   label: 'Visitor',
//                   selectedValue: selectedVisitor,
//                   items: visitors,
//                   displayText: (v) => '${v.name} (${v.mobile})',
//                 ),
                
//                 _buildDropdown<Employee>(
//                   label: 'Person to Meet',
//                   selectedValue: selectedEmployee,
//                   items: employees,
//                   displayText: (e) => '${e.name} (${e.department})',
//                 ),
                
//                 _buildDropdown<Room>(
//                   label: 'Room',
//                   selectedValue: selectedRoom,
//                   items: rooms,
//                   displayText: (r) => r.name,
//                 ),
                
//                 _buildField(
//                   'Number of Persons',
//                   'Enter number of persons',
//                   numberOfPersonsController,
//                   type: TextInputType.number,
//                   validator: (v) => v == null || v.isEmpty 
//                       ? 'Required' 
//                       : int.tryParse(v) == null 
//                           ? 'Enter valid number' 
//                           : null,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 ),
                
//                 _buildField(
//                   'Vehicle Number',
//                   'Enter vehicle number (optional)',
//                   vehicleNumberController,
//                   required: false,
//                 ),
                
//                 _buildField(
//                   'Nature of Visit',
//                   'Enter nature of visit',
//                   natureOfVisitController,
//                 ),
                
//                 Obx(() => Column(
//                   children: [
//                     SwitchListTile(
//                       title: const Text('Is Alumni?'),
//                       value: isAlumni.value,
//                       onChanged: (value) {
//                         isAlumni.value = value;
//                         _isFormDirty.value = true;
//                       },
//                     ),
//                     if (isAlumni.value) 
//                       _buildField(
//                         'Organization',
//                         'Enter organization name',
//                         organizationController,
//                       ),
//                   ],
//                 )),
                
//                 Obx(() => showOtpField.value
//                     ? Column(
//                         children: [
//                           const SizedBox(height: 20),
//                           _buildField(
//                             'OTP',
//                             'Enter 6-digit OTP',
//                             otpController,
//                             type: TextInputType.number,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.digitsOnly,
//                               LengthLimitingTextInputFormatter(6),
//                             ],
//                             validator: (v) => v == null || v.isEmpty 
//                                 ? 'OTP is required' 
//                                 : v.length != 6 
//                                     ? 'OTP must be 6 digits'
//                                     : null,
//                           ),
//                           const SizedBox(height: 16),
//                           ElevatedButton(
//                             onPressed: _verifyOtp,
//                             style: ElevatedButton.styleFrom(
//                               minimumSize: const Size(double.infinity, 50),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               backgroundColor: Colors.green, // Add this line
//                               foregroundColor: Colors.white, // Text color
//                             ),
//                             child: const Text('Verify OTP', style: TextStyle(fontSize: 16)),
//                           ),
//                           const SizedBox(height: 16),
//                           Obx(() => canResendOtp.value
//                               ? TextButton(
//                                   onPressed: _resendOtp,
//                                   child: const Text('Resend OTP'),
//                                 )
//                               : Text(
//                                   'Resend OTP in ${resendCountdown.value}s',
//                                   style: TextStyle(color: Colors.grey[600]),
//                                 ),
//                           ),
//                         ],
//                       )
//                     : const SizedBox()),
                
//                 Obx(() => isLoading.value
//                     ? const Center(child: CircularProgressIndicator())
//                     : !showOtpField.value 
//                         ? ElevatedButton(
//                             onPressed: _submitForm,
//                             style: ElevatedButton.styleFrom(
//                               minimumSize: const Size(double.infinity, 50),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               backgroundColor: Colors.black, // Add this line
//                               foregroundColor: Colors.white, // Text color
//                             ),
//                             child: const Text('Submit Check-In'),
//                           )
//                         : const SizedBox(),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }














// //Code is working otp send and verified Id also getting
// import 'dart:async'; // Add this import for Timer
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/checkin_model.dart';
// import 'package:visitor_management_system/Services/checkin_service.dart';

// class CheckInScreen extends StatefulWidget {
//   const CheckInScreen({super.key});

//   @override
//   State<CheckInScreen> createState() => _CheckInScreenState();
// }

// class _CheckInScreenState extends State<CheckInScreen> {
//   final formKey = GlobalKey<FormState>();
//   final isLoading = false.obs;
//   final showOtpField = false.obs;
//   final otpController = TextEditingController();
//   final visitorEntryId = Rxn<int>();
//   final RxBool canResendOtp = true.obs;
//   final RxInt resendCountdown = 30.obs;
//   final _isFormDirty = false.obs;

//   // Dropdown values
//   final RxList<Visitor> visitors = <Visitor>[].obs;
//   final RxList<Employee> employees = <Employee>[].obs;
//   final RxList<Room> rooms = <Room>[].obs;
  
//   final Rxn<Visitor> selectedVisitor = Rxn<Visitor>();
//   final Rxn<Employee> selectedEmployee = Rxn<Employee>();
//   final Rxn<Room> selectedRoom = Rxn<Room>();

//   // Form controllers
//   final numberOfPersonsController = TextEditingController();
//   final vehicleNumberController = TextEditingController();
//   final natureOfVisitController = TextEditingController();
//   final organizationController = TextEditingController();
  
//   final isAlumni = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//     visitorEntryId.listen((id) {
//       debugPrint('VisitorEntryId updated: $id');
//     });
//   }

//   Future<void> _loadInitialData() async {
//     try {
//       await Future.wait([
//         _loadVisitors(),
//         _loadEmployees(),
//         _loadRooms(),
//       ]);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load initial data', e);
//     }
//   }

//   @override
//   void dispose() {
//     numberOfPersonsController.dispose();
//     vehicleNumberController.dispose();
//     natureOfVisitController.dispose();
//     organizationController.dispose();
//     otpController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadVisitors() async {
//     try {
//       final visitorList = await CheckInService.getVisitors();
//       visitors.assignAll(visitorList.where((v) => v.id != -1));
//     } catch (e) {
//       _showErrorSnackbar('Failed to load visitors', e);
//     }
//   }

//   Future<void> _loadEmployees() async {
//     try {
//       final employeeList = await CheckInService.getEmployees();
//       employees.assignAll(employeeList);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load employees', e);
//     }
//   }

//   Future<void> _loadRooms() async {
//     try {
//       final roomList = await CheckInService.getRooms();
//       rooms.assignAll(roomList);
//     } catch (e) {
//       _showErrorSnackbar('Failed to load rooms', e);
//     }
//   }

//   Future<void> _submitForm() async {
//     if (!formKey.currentState!.validate()) return;
    
//     final missingFields = [
//       if (selectedVisitor.value == null) 'Visitor',
//       if (selectedEmployee.value == null) 'Person to Meet',
//       if (selectedRoom.value == null) 'Room',
//     ];
    
//     if (missingFields.isNotEmpty) {
//       Get.snackbar('Missing Fields', 'Please select: ${missingFields.join(', ')}');
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       final checkInData = CheckInData(
//         visitorId: selectedVisitor.value!.id,
//         employeeId: selectedEmployee.value!.id,
//         roomId: selectedRoom.value!.id,
//         numberOfPersons: int.parse(numberOfPersonsController.text.trim()),
//         vehicleNumber: vehicleNumberController.text.trim(),
//         natureOfVisit: natureOfVisitController.text.trim(),
//         organization: isAlumni.value ? organizationController.text.trim() : null,
//         isAlumni: isAlumni.value,
//       );

//       final result = await CheckInService.submitCheckIn(checkInData);
      
//       if (result.success) {
//         if (result.data != null && result.data!['visitor_entry_id'] != null) {
//           visitorEntryId.value = result.data!['visitor_entry_id'] as int;
//           debugPrint('Stored visitor_entry_id: ${visitorEntryId.value}');
//         } else {
//           throw Exception('Missing visitor_entry_id in response');
//         }
        
//         showOtpField.value = true;
//         Get.snackbar(
//           'Success', 
//           'OTP sent to visitor\'s mobile',
//           backgroundColor: Colors.green,
//         );
//       } else {
//         Get.snackbar('Error', result.message);
//       }
//     } catch (e) {
//       _showErrorSnackbar('Check-in failed', e);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _verifyOtp() async {
//     if (otpController.text.isEmpty) {
//       Get.snackbar('Error', 'Please enter OTP');
//       return;
//     }

//     final currentEntryId = visitorEntryId.value;
//     if (currentEntryId == null) {
//       debugPrint('Current visitorEntryId state: $visitorEntryId');
//       debugPrint('Full state dump: ${toString()}');
      
//       Get.snackbar(
//         'System Error', 
//         'Missing visitor reference. Please try check-in again.',
//         duration: const Duration(seconds: 5),
//       );
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       debugPrint('Verifying OTP for entry: $currentEntryId');
//       final result = await CheckInService.verifyOtp(
//         currentEntryId,
//         otpController.text.trim(),
//       );

//       if (result.success) {
//         _resetForm();
//         Get.back(result: true);
//         Get.snackbar(
//           'Success', 
//           'Check-in completed!',
//           duration: const Duration(seconds: 3),
//         );
//       } else {
//         Get.snackbar('Error', result.message);
//       }
//     } catch (e) {
//       _showErrorSnackbar('OTP Verification Failed', e);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _resendOtp() async {
//     if (!canResendOtp.value || visitorEntryId.value == null) return;
    
//     try {
//       isLoading.value = true;
//       canResendOtp.value = false;
      
//       resendCountdown.value = 30;
//       Timer.periodic(const Duration(seconds: 1), (timer) {
//         if (resendCountdown.value > 0) {
//           resendCountdown.value--;
//         } else {
//           timer.cancel();
//           canResendOtp.value = true;
//         }
//       });

//       final result = await CheckInService.resendOtp(visitorEntryId.value!);
      
//       if (result.success) {
//         Get.snackbar(
//           'Success', 
//           'OTP resent to visitor\'s mobile',
//           backgroundColor: Colors.green,
//         );
//       } else {
//         Get.snackbar('Error', result.message);
//       }
//     } catch (e) {
//       _showErrorSnackbar('Failed to resend OTP', e);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   void _showErrorSnackbar(String title, dynamic error) {
//     final message = error is String ? error : error.toString();
//     Get.snackbar(
//       title,
//       message,
//       backgroundColor: Colors.red,
//       colorText: Colors.white,
//       duration: const Duration(seconds: 5),
//     );
//   }

//   void _resetForm() {
//     formKey.currentState?.reset();
//     selectedVisitor.value = null;
//     selectedEmployee.value = null;
//     selectedRoom.value = null;
//     numberOfPersonsController.clear();
//     vehicleNumberController.clear();
//     natureOfVisitController.clear();
//     organizationController.clear();
//     otpController.clear();
//     showOtpField.value = false;
//     isAlumni.value = false;
//     visitorEntryId.value = null;
//     canResendOtp.value = true;
//     resendCountdown.value = 30;
//     _isFormDirty.value = false;
//   }

//   Widget _buildDropdown<T>({
//   required String label,
//   required Rxn<T> selectedValue,
//   required RxList<T> items,
//   required String Function(T) displayText,
//   bool required = true,
// }) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//       const SizedBox(height: 6),
//       Obx(() {
//         return DropdownButtonFormField<T>(
//           value: selectedValue.value,
//           decoration: _inputDecoration('Select $label'),
//           isExpanded: true,
//           items: items.map((item) => DropdownMenuItem<T>(
//             value: item,
//             child: Text(displayText(item)),
//           )).toList(),
//           onChanged: (value) {
//             selectedValue.value = value;
//             _isFormDirty.value = true;
//           },
//           validator: required ? (v) => v == null ? 'Please select a $label' : null : null,
//         );
//       }),
//       const SizedBox(height: 16),
//     ],
//   );
// }

//   Widget _buildField(
//     String label,
//     String hint,
//     TextEditingController ctrl, {
//     TextInputType type = TextInputType.text,
//     String? Function(String?)? validator,
//     List<TextInputFormatter>? inputFormatters,
//     bool required = true,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         TextFormField(
//           controller: ctrl,
//           keyboardType: type,
//           inputFormatters: inputFormatters,
//           decoration: _inputDecoration(hint),
//           validator: required 
//               ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//               : null,
//           onChanged: (value) => _isFormDirty.value = true,
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }

//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       filled: true,
//       fillColor: Colors.grey[200],
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         if (_isFormDirty.value) {
//           final shouldExit = await showDialog<bool>(
//             context: context,
//             builder: (context) => AlertDialog(
//               title: const Text('Unsaved Changes'),
//               content: const Text('You have unsaved changes. Are you sure you want to exit?'),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, false),
//                   child: const Text('Cancel'),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, true),
//                   child: const Text('Exit'),
//                 ),
//               ],
//             ),
//           );
//           return shouldExit ?? false;
//         }
//         return true;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Check-In Visitor'),
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: _loadInitialData,
//             ),
//           ],
//         ),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: formKey,
//             child: Column(
//               children: [
//                 _buildDropdown<Visitor>(
//                   label: 'Visitor',
//                   selectedValue: selectedVisitor,
//                   items: visitors,
//                   displayText: (v) => '${v.name} (${v.mobile})',
//                 ),
                
//                 _buildDropdown<Employee>(
//                   label: 'Person to Meet',
//                   selectedValue: selectedEmployee,
//                   items: employees,
//                   displayText: (e) => '${e.name} (${e.department})',
//                 ),
                
//                 _buildDropdown<Room>(
//                   label: 'Room',
//                   selectedValue: selectedRoom,
//                   items: rooms,
//                   displayText: (r) => r.name,
//                 ),
                
//                 _buildField(
//                   'Number of Persons',
//                   'Enter number of persons',
//                   numberOfPersonsController,
//                   type: TextInputType.number,
//                   validator: (v) => v == null || v.isEmpty 
//                       ? 'Required' 
//                       : int.tryParse(v) == null 
//                           ? 'Enter valid number' 
//                           : null,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 ),
                
//                 _buildField(
//                   'Vehicle Number',
//                   'Enter vehicle number (optional)',
//                   vehicleNumberController,
//                   required: false,
//                 ),
                
//                 _buildField(
//                   'Nature of Visit',
//                   'Enter nature of visit',
//                   natureOfVisitController,
//                 ),
                
//                 Obx(() => Column(
//                   children: [
//                     SwitchListTile(
//                       title: const Text('Is Alumni?'),
//                       value: isAlumni.value,
//                       onChanged: (value) {
//                         isAlumni.value = value;
//                         _isFormDirty.value = true;
//                       },
//                     ),
//                     if (isAlumni.value) 
//                       _buildField(
//                         'Organization',
//                         'Enter organization name',
//                         organizationController,
//                       ),
//                   ],
//                 )),
                
//                 Obx(() => showOtpField.value
//                     ? Column(
//                         children: [
//                           const SizedBox(height: 20),
//                           _buildField(
//                             'OTP',
//                             'Enter 6-digit OTP',
//                             otpController,
//                             type: TextInputType.number,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.digitsOnly,
//                               LengthLimitingTextInputFormatter(6),
//                             ],
//                             validator: (v) => v == null || v.isEmpty 
//                                 ? 'OTP is required' 
//                                 : v.length != 6 
//                                     ? 'OTP must be 6 digits'
//                                     : null,
//                           ),
//                           const SizedBox(height: 16),
//                           ElevatedButton(
//                             onPressed: _verifyOtp,
//                             style: ElevatedButton.styleFrom(
//                               minimumSize: const Size(double.infinity, 50),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               backgroundColor: Colors.green, // Add this line
//                               foregroundColor: Colors.white, // Text color
//                             ),
//                             child: const Text('Verify OTP', style: TextStyle(fontSize: 16)),
//                           ),
//                           const SizedBox(height: 16),
//                           Obx(() => canResendOtp.value
//                               ? TextButton(
//                                   onPressed: _resendOtp,
//                                   child: const Text('Resend OTP'),
//                                 )
//                               : Text(
//                                   'Resend OTP in ${resendCountdown.value}s',
//                                   style: TextStyle(color: Colors.grey[600]),
//                                 ),
//                           ),
//                         ],
//                       )
//                     : const SizedBox()),
                
//                 Obx(() => isLoading.value
//                     ? const Center(child: CircularProgressIndicator())
//                     : !showOtpField.value 
//                         ? ElevatedButton(
//                             onPressed: _submitForm,
//                             style: ElevatedButton.styleFrom(
//                               minimumSize: const Size(double.infinity, 50),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               backgroundColor: Colors.black, // Add this line
//                               foregroundColor: Colors.white, // Text color
//                             ),
//                             child: const Text('Submit Check-In'),
//                           )
//                         : const SizedBox(),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
