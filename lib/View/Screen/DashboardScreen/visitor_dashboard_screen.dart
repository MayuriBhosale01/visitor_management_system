// // //working api with country,state,city,visit type,employee,create------------------------------------------------------
//import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:country_code_picker/country_code_picker.dart';
//import 'package:image_picker/image_picker.dart';
import 'package:visitor_management_system/Services/pre_approve_entry_service.dart';
import 'package:visitor_management_system/View/Constant/app_color.dart';
import 'package:visitor_management_system/Model/pre_approve_entry_model.dart';

class VisitorDashboardScreen extends StatefulWidget {
  const VisitorDashboardScreen({super.key});

  @override
  _VisitorDashboardScreenState createState() => _VisitorDashboardScreenState();
}

class _VisitorDashboardScreenState extends State<VisitorDashboardScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  //final ImagePicker _picker = ImagePicker();
  final PreApproveEntryService _locationService = PreApproveEntryService();
  
  //String? _photoPath;
  String _countryCode = '+91';
  String _visitType = '';
  bool _isLoading = false;

  // Visit type data
  List<VisitTypeOption> _visitTypes = [];
  bool _visitTypesLoaded = false;
  bool _loadingVisitTypes = false;
  VisitTypeOption? _selectedVisitType;

  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _numberOfPersonsController = TextEditingController();
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _street1Controller = TextEditingController();
  final TextEditingController _street2Controller = TextEditingController();
  final TextEditingController _personToMeetController = TextEditingController();
  final TextEditingController _natureOfVisitController = TextEditingController();

  // Date controllers
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  // Location dropdown data
  List<LocationOption> _countries = [];
  List<LocationOption> _states = [];
  List<LocationOption> _cities = [];
  LocationOption? _selectedCountry;
  LocationOption? _selectedState;
  LocationOption? _selectedCity;

  // Person to meet data
  List<PersonToMeet> _employees = [];
  bool _employeesLoaded = false;
  bool _loadingEmployees = false;

  // Flags to track if data has been loaded
  bool _countriesLoaded = false;
  bool _statesLoaded = false;
  bool _citiesLoaded = false;

  // Date variables
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    print('VisitorDashboardScreen initialized');
  }

  @override
  void dispose() {
    // Dispose all controllers
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _numberOfPersonsController.dispose();
    _vehicleNumberController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _personToMeetController.dispose();
    _natureOfVisitController.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
    print('VisitorDashboardScreen disposed');
  }

  // Future<void> _pickPhoto() async {
  //   print('Photo picker triggered');
  //   final ImageSource? source = await showModalBottomSheet<ImageSource>(
  //     context: context,
  //     builder: (_) => SafeArea(
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             leading: const Icon(Icons.camera_alt),
  //             title: const Text('Take Photo'),
  //             onTap: () => Navigator.pop(context, ImageSource.camera),
  //           ),
  //           ListTile(
  //             leading: const Icon(Icons.photo_library),
  //             title: const Text('Choose from Gallery'),
  //             onTap: () => Navigator.pop(context, ImageSource.gallery),
  //           ),
  //           // if (_photoPath != null)
  //           //   ListTile(
  //           //     leading: const Icon(Icons.delete, color: Colors.red),
  //           //     title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
  //           //     onTap: () {
  //           //       setState(() {
  //           //         //_photoPath = null;
  //           //       });
  //           //       Navigator.pop(context);
  //           //     },
  //           //   ),
  //         ],
  //       ),
  //     ),
  //   );

  //   if (source == null) {
  //     print('Photo source selection cancelled');
  //     return;
  //   }
    
  //   try {
  //     final picked = await _picker.pickImage(source: source, imageQuality: 80);
  //     if (picked != null) {
  //       setState(() {
  //        // _photoPath = picked.path;
  //       });
  //       print('Photo selected: ${picked.path}');
  //     } else {
  //       print('No photo selected');
  //     }
  //   } catch (e) {
  //     print('Error picking photo: $e');
  //     _showErrorSnackbar('Error picking photo: $e');
  //   }
  // }

  Future<void> _selectFromDateTime() async {
    print('Selecting from date and time');
    
    // First select date
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    
    if (pickedDate == null) return;
    
    // Then select time
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    
    if (pickedTime == null) return;
    
    // Combine date and time
    final DateTime combinedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    
    setState(() {
      _fromDate = combinedDateTime;
      _fromDateController.text = _formatDateTimeForDisplay(combinedDateTime);
    });
    
    print('From date and time selected: ${_fromDateController.text}');
    
    // If toDate is before fromDate, reset toDate
    if (_toDate != null && _toDate!.isBefore(combinedDateTime)) {
      setState(() {
        _toDate = null;
        _toDateController.clear();
      });
      print('To date reset because it was before from date');
    }
  }

  Future<void> _selectToDateTime() async {
    print('Selecting to date and time');
    
    // First select date
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: _fromDate ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    
    if (pickedDate == null) return;
    
    // Then select time
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    
    if (pickedTime == null) return;
    
    // Combine date and time
    final DateTime combinedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    
    setState(() {
      _toDate = combinedDateTime;
      _toDateController.text = _formatDateTimeForDisplay(combinedDateTime);
    });
    
    print('To date and time selected: ${_toDateController.text}');
  }

  String _formatDateTimeForDisplay(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _loadCountries() async {
    print('Loading countries...');
    setState(() {
      _isLoading = true;
    });
    
    try {
      final countries = await _locationService.getCountries();
      setState(() {
        _countries = countries;
        _countriesLoaded = true;
        _isLoading = false;
      });
      print('Countries loaded successfully: ${countries.length} countries');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load countries: $e');
      _showErrorSnackbar('Failed to load countries: $e');
    }
  }

  Future<void> _loadStates(int countryId) async {
    print('Loading states for country ID: $countryId');
    setState(() {
      _isLoading = true;
    });
    
    try {
      final states = await _locationService.getStates(countryId);
      setState(() {
        _states = states;
        _statesLoaded = true;
        _isLoading = false;
      });
      print('States loaded successfully: ${states.length} states');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load states: $e');
      _showErrorSnackbar('Failed to load states: $e');
    }
  }

  Future<void> _loadCities(int stateId) async {
    print('Loading cities for state ID: $stateId');
    setState(() {
      _isLoading = true;
    });
    
    try {
      final cities = await _locationService.getCities(stateId);
      print('Cities loaded: ${cities.length}');
      for (var city in cities) {
        print('City: ${city.name} (ID: ${city.id})');
      }
      
      setState(() {
        _cities = cities;
        _citiesLoaded = true;
        _isLoading = false;
      });
      print('Cities loaded successfully: ${cities.length} cities');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load cities: $e');
      _showErrorSnackbar('Failed to load cities: $e');
    }
  }

  Future<void> _loadEmployees() async {
    print('Loading employees...');
    setState(() {
      _loadingEmployees = true;
    });
    
    try {
      final employees = await _locationService.getEmployees();
      setState(() {
        _employees = employees;
        _employeesLoaded = true;
        _loadingEmployees = false;
      });
      print('Employees loaded successfully: ${employees.length} employees');
    } catch (e) {
      setState(() {
        _loadingEmployees = false;
      });
      print('Failed to load employees: $e');
      _showErrorSnackbar('Failed to load employees: $e');
    }
  }

  Future<void> _loadVisitTypes() async {
    print('Loading visit types...');
    setState(() {
      _loadingVisitTypes = true;
    });
    
    try {
      final visitTypes = await _locationService.getVisitTypes();
      setState(() {
        _visitTypes = visitTypes;
        _visitTypesLoaded = true;
        _loadingVisitTypes = false;
      });
      print('Visit types loaded successfully: ${visitTypes.length} types');
    } catch (e) {
      setState(() {
        _loadingVisitTypes = false;
      });
      print('Failed to load visit types: $e');
      _showErrorSnackbar('Failed to load visit types: $e');
    }
  }

  Future<void> _submitForm() async {
    print('Form submission started');
    
    // Debug prints to see current values
    print('Selected Country: ${_selectedCountry?.name}');
    print('Selected State: ${_selectedState?.name}');
    print('Selected City: ${_selectedCity?.name}');
    print('Visit Type: $_visitType');
    print('From Date: $_fromDate');
    print('To Date: $_toDate');
    
    // First validate the form fields
    if (!_formKey.currentState!.validate()) {
      print('Form validation failed for text fields');
      return;
    }
    
    // Then validate dropdowns and dates
    if (_selectedCountry == null) {
      _showErrorSnackbar('Please select a country');
      return;
    }
    
    if (_selectedState == null) {
      _showErrorSnackbar('Please select a state');
      return;
    }
    
    if (_selectedCity == null) {
      _showErrorSnackbar('Please select a city');
      return;
    }
    
    if (_selectedVisitType == null) {
      _showErrorSnackbar('Please select a visit type');
      return;
    }
    
    if (_fromDate == null) {
      _showErrorSnackbar('Please select from date and time');
      return;
    }
    
    if (_toDate == null) {
      _showErrorSnackbar('Please select to date and time');
      return;
    }
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Find the selected employee
      final selectedEmployee = _employees.firstWhere(
        (employee) => employee.name == _personToMeetController.text,
        orElse: () => PersonToMeet(
          id: 0, 
          name: _personToMeetController.text, 
          email: '', 
          department: '', 
          phone: '', 
          isActive: true
        ),
      );

      // Create the model with fromDate and toDate
      final preApproveEntry = PreApproveEntryModel(
        name: _nameController.text,
        mobile: _countryCode + _mobileController.text,
        email: _emailController.text,
        numberOfPersons: int.tryParse(_numberOfPersonsController.text) ?? 1,
        vehicleNumber: _vehicleNumberController.text,
        street1: _street1Controller.text,
        street2: _street2Controller.text,
        countryId: _selectedCountry!.id,
        stateId: _selectedState!.id,
        cityId: _selectedCity!.id,
        visitType: _selectedVisitType!.key,
        personToMeetId: selectedEmployee.id,
        natureOfVisit: _natureOfVisitController.text,
        roomAssigned: '',
        isAlumni: false,
        fromDate: _fromDate!,
        toDate: _toDate!,
        organization: null,
        //photoPath: _photoPath,
      );

      print('Pre-approve entry model created: ${preApproveEntry.toJson()}');

      // Call the API
      final response = await _locationService.createPreApprovedEntry(preApproveEntry);

      if (response['status'] == 'SUCCESS') {
        print('Pre-approved entry created successfully! Visit No: ${response['visit_no']}');
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Your Form is Submitted Successfully!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
        
        // Clear the form
        _formKey.currentState!.reset();
        setState(() {
          //_photoPath = null;
          _selectedCountry = null;
          _selectedState = null;
          _selectedCity = null;
          _selectedVisitType = null;
          _fromDate = null;
          _toDate = null;
          _countries.clear();
          _states.clear();
          _cities.clear();
          _visitTypes.clear();
          _countriesLoaded = false;
          _statesLoaded = false;
          _citiesLoaded = false;
          
          // Clear text controllers
          _nameController.clear();
          _mobileController.clear();
          _emailController.clear();
          _numberOfPersonsController.clear();
          _vehicleNumberController.clear();
          _street1Controller.clear();
          _street2Controller.clear();
          _personToMeetController.clear();
          _natureOfVisitController.clear();
          _fromDateController.clear();
          _toDateController.clear();
        });
        
        print('Form cleared successfully');
      } else {
        // Handle API response that's not successful
        print('API returned error: ${response['message']}');
        _showErrorSnackbar(response['message'] ?? 'Form submission failed');
      }
    } catch (e) {
      print('Error submitting form: $e');
      _showErrorSnackbar('Error submitting form: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
      print('Form submission completed');
    }
  }

  void _showErrorSnackbar(String message) {
    print('Showing error snackbar: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('Building VisitorDashboardScreen');
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: backGroundColor,
        centerTitle: true,
        title: const Text(
          'New Visitor Entry',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               /* // Photo picker
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickPhoto,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade400,
                              width: 1,
                            ),
                          ),
                          child: _photoPath == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.camera_alt, 
                                        size: 40, 
                                        color: Colors.grey.shade600),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Add Photo',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(_photoPath!),
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                      if (_photoPath != null)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _photoPath = null;
                            });
                          },
                          child: const Text(
                            'Remove Photo',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                */
                // Basic Info
                _buildField('Name', 'Enter your full name', _nameController,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name is required';
                  }
                  if (value.length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                }),
                
                // Mobile with country code
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mobile No:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CountryCodePicker(
                            onChanged: (code) {
                              _countryCode = code.dialCode ?? '+91';
                              print('Country code changed to: $_countryCode');
                            },
                            initialSelection: 'IN',
                            favorite: ['+91', 'IN'],
                            showCountryOnly: false,
                            showOnlyCountryWhenClosed: false,
                            alignLeft: false,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              hintText: 'Enter mobile number',
                              filled: true,
                              fillColor: Colors.grey.shade200,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              counterText: '',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Mobile number is required';
                              }
                              if (value.length != 10) {
                                return 'Mobile number must be 10 digits';
                              }
                              if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                                return 'Enter only digits (0-9)';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
                
                _buildField('Email', 'Enter email address', _emailController, 
                    type: TextInputType.emailAddress,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                }),
                
                _buildField('Number of Persons', 'Enter number', _numberOfPersonsController,
                    type: TextInputType.number),
                
                _buildField('Vehicle Number', 'Enter vehicle number', _vehicleNumberController),
                
                // Date Fields with Time
                _buildDateTimeField('From Date & Time', 'Select from date and time', _fromDateController, _selectFromDateTime),
                _buildDateTimeField('To Date & Time', 'Select to date and time', _toDateController, _selectToDateTime),
                
                // Address Section
                _buildField('Street 1', 'Enter address line 1', _street1Controller,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Address line 1 is required';
                  }
                  return null;
                }),
                
                _buildField('Street 2', 'Enter address line 2 (optional)', _street2Controller, required: false),
                
                // Country Dropdown
                const Text('Country:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                _buildCountryDropdown(),
                const SizedBox(height: 16),
                
                // State Dropdown
                const Text('State:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                _buildStateDropdown(),
                const SizedBox(height: 16),
                
                // City Dropdown
                const Text('City:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                _buildCityDropdown(),
                const SizedBox(height: 16),
                
                // Visit Type Dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Visit Type:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    DropdownSearch<VisitTypeOption>(
                      popupProps: PopupProps.menu(
                        showSearchBox: true,
                        searchFieldProps: TextFieldProps(
                          decoration: InputDecoration(
                            hintText: "Search visit type...",
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        itemBuilder: (context, item, isSelected) => ListTile(
                          title: Text(item.label),
                        ),
                      ),
                      asyncItems: (String filter) async {
                        print('Filtering visit types with: $filter');
                        if (!_visitTypesLoaded && !_loadingVisitTypes) {
                          await _loadVisitTypes();
                        }
                        
                        return _visitTypes.where((type) => 
                          type.label.toLowerCase().contains(filter.toLowerCase()) ||
                          type.key.toLowerCase().contains(filter.toLowerCase())
                        ).toList();
                      },
                      itemAsString: (item) => item.label,
                      selectedItem: _selectedVisitType,
                      dropdownDecoratorProps: DropDownDecoratorProps(
                        dropdownSearchDecoration: InputDecoration(
                          hintText: "Select visit type",
                          filled: true,
                          fillColor: Colors.grey.shade200,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        ),
                      ),
                      onChanged: (VisitTypeOption? value) {
                        print('Visit type selected: ${value?.key} - ${value?.label}');
                        setState(() {
                          _selectedVisitType = value;
                          _visitType = value?.key ?? '';
                        });
                      },
                      validator: (v) => v == null ? 'Visit type is required' : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
                
                // Person to Meet Dropdown
                _buildPersonToMeetDropdown(),
                
                // Other fields
                _buildField('Nature of Visit', 'e.g., Official, Personal', _natureOfVisitController),
                
                const SizedBox(height: 24),
                
                // Submit Button
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('SUBMIT',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountryDropdown() {
    return DropdownSearch<LocationOption>(
      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: "Search country...",
            border: const OutlineInputBorder(),
          ),
        ),
        itemBuilder: (context, item, isSelected) => ListTile(
          title: Text(item.name),
        ),
      ),
      asyncItems: (String filter) async {
        print('Filtering countries with: $filter');
        // Load countries only if not already loaded
        if (!_countriesLoaded) {
          await _loadCountries();
        }
        return _countries.where((country) => 
          country.name.toLowerCase().contains(filter.toLowerCase())
        ).toList();
      },
      itemAsString: (item) => item.name,
      selectedItem: _selectedCountry,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          hintText: "Select country",
          filled: true,
          fillColor: Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
      onChanged: (LocationOption? value) {
        print('Country selected: ${value?.name}');
        setState(() {
          _selectedCountry = value;
          _selectedState = null;
          _selectedCity = null;
          _states.clear();
          _cities.clear();
          _statesLoaded = false;
          _citiesLoaded = false;
        });
        if (value != null) {
          _loadStates(value.id);
        }
      },
      validator: (v) => v == null ? 'Country is required' : null,
    );
  }

  Widget _buildStateDropdown() {
    return DropdownSearch<LocationOption>(
      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: "Search state...",
            border: const OutlineInputBorder(),
          ),
        ),
        itemBuilder: (context, item, isSelected) => ListTile(
          title: Text(item.name),
        ),
      ),
      asyncItems: (String filter) async {
        print('Filtering states with: $filter');
        if (_selectedCountry == null) {
          print('No country selected, returning empty states list');
          return [];
        }
        // Load states only if not already loaded and country is selected
        if (!_statesLoaded && _selectedCountry != null) {
          await _loadStates(_selectedCountry!.id);
        }
        return _states.where((state) => 
          state.name.toLowerCase().contains(filter.toLowerCase())
        ).toList();
      },
      itemAsString: (item) => item.name,
      selectedItem: _selectedState,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          hintText: _selectedCountry == null 
              ? "Select country first" 
              : "Select state",
          filled: true,
          fillColor: Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
      enabled: _selectedCountry != null,
      onChanged: (LocationOption? value) {
        print('State selected: ${value?.name}');
        setState(() {
          _selectedState = value;
          _selectedCity = null;
          _cities.clear();
          _citiesLoaded = false;
        });
        if (value != null) {
          _loadCities(value.id);
        }
      },
      validator: (v) => v == null ? 'State is required' : null,
    );
  }

  Widget _buildCityDropdown() {
    return DropdownSearch<LocationOption>(
      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: "Search city...",
            border: const OutlineInputBorder(),
          ),
        ),
        itemBuilder: (context, item, isSelected) => ListTile(
          title: Text(item.name),
        ),
      ),
      asyncItems: (String filter) async {
        print('Filtering cities with: $filter');
        if (_selectedState == null) {
          print('No state selected, returning empty cities list');
          return [];
        }
        // Load cities only if not already loaded and state is selected
        if (!_citiesLoaded && _selectedState != null) {
          await _loadCities(_selectedState!.id);
        }
        return _cities.where((city) => 
          city.name.toLowerCase().contains(filter.toLowerCase())
        ).toList();
      },
      itemAsString: (item) => item.name,
      selectedItem: _selectedCity,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          hintText: _selectedState == null 
              ? "Select state first" 
              : "Select city",
          filled: true,
          fillColor: Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
      enabled: _selectedState != null,
      onChanged: (LocationOption? value) {
        print('City selected: ${value?.name}');
        setState(() {
          _selectedCity = value;
        });
      },
      validator: (v) {
        print('City validator called with: ${v?.name}');
        return v == null ? 'City is required' : null;
      },
    );
  }

  Widget _buildPersonToMeetDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Person to Meet:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownSearch<PersonToMeet>(
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                hintText: "Search employee...",
                border: const OutlineInputBorder(),
              ),
            ),
            itemBuilder: (context, item, isSelected) => ListTile(
              title: Text(item.name),
              subtitle: Text(item.department),
            ),
          ),
          asyncItems: (String filter) async {
            print('Filtering employees with: $filter');
            if (!_employeesLoaded && !_loadingEmployees) {
              await _loadEmployees();
            }
            
            return _employees.where((employee) => 
              employee.name.toLowerCase().contains(filter.toLowerCase()) ||
              employee.department.toLowerCase().contains(filter.toLowerCase())
            ).toList();
          },
          itemAsString: (item) => item.name,
          dropdownDecoratorProps: DropDownDecoratorProps(
            dropdownSearchDecoration: InputDecoration(
              hintText: "Select person to meet",
              filled: true,
              fillColor: Colors.grey.shade200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
          ),
          onChanged: (PersonToMeet? value) {
            print('Person to meet selected: ${value?.name}');
            setState(() {
              _personToMeetController.text = value?.name ?? '';
            });
          },
          validator: (v) => v == null ? 'Person to meet is required' : null,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDateTimeField(String label, String hint, TextEditingController ctrl, Function() onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: TextFormField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: hint,
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.calendar_today, size: 20),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '$label is required';
                }
                return null;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildField(String label, String hint, TextEditingController ctrl,
      {TextInputType type = TextInputType.text,
      String? Function(String?)? validator,
      bool required = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade200,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
            ),
          ),
          validator: required 
              ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
              : null,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}










// // //working api with country,state,city,visit type,employee,create------------------------------------------------------
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:country_code_picker/country_code_picker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:visitor_management_system/Services/pre_approve_entry_service.dart';
// import 'package:visitor_management_system/View/Constant/app_color.dart';
// import 'package:visitor_management_system/Model/pre_approve_entry_model.dart';

// class VisitorDashboardScreen extends StatefulWidget {
//   const VisitorDashboardScreen({super.key});

//   @override
//   _VisitorDashboardScreenState createState() => _VisitorDashboardScreenState();
// }

// class _VisitorDashboardScreenState extends State<VisitorDashboardScreen> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final ImagePicker _picker = ImagePicker();
//   final PreApproveEntryService _locationService = PreApproveEntryService();
  
//   String? _photoPath;
//   String _countryCode = '+91';
//   String _visitType = '';
//   bool _isLoading = false;

//   // Visit type data
//   List<VisitTypeOption> _visitTypes = [];
//   bool _visitTypesLoaded = false;
//   bool _loadingVisitTypes = false;
//   VisitTypeOption? _selectedVisitType;

//   // Controllers for text fields
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _numberOfPersonsController = TextEditingController();
//   final TextEditingController _vehicleNumberController = TextEditingController();
//   final TextEditingController _street1Controller = TextEditingController();
//   final TextEditingController _street2Controller = TextEditingController();
//   final TextEditingController _personToMeetController = TextEditingController();
//   final TextEditingController _natureOfVisitController = TextEditingController();

//   // Date controllers
//   final TextEditingController _fromDateController = TextEditingController();
//   final TextEditingController _toDateController = TextEditingController();

//   // Location dropdown data
//   List<LocationOption> _countries = [];
//   List<LocationOption> _states = [];
//   List<LocationOption> _cities = [];
//   LocationOption? _selectedCountry;
//   LocationOption? _selectedState;
//   LocationOption? _selectedCity;

//   // Person to meet data
//   List<PersonToMeet> _employees = [];
//   bool _employeesLoaded = false;
//   bool _loadingEmployees = false;

//   // Flags to track if data has been loaded
//   bool _countriesLoaded = false;
//   bool _statesLoaded = false;
//   bool _citiesLoaded = false;

//   // Date variables
//   DateTime? _fromDate;
//   DateTime? _toDate;

//   @override
//   void initState() {
//     super.initState();
//     print('VisitorDashboardScreen initialized');
//   }

//   @override
//   void dispose() {
//     // Dispose all controllers
//     _nameController.dispose();
//     _mobileController.dispose();
//     _emailController.dispose();
//     _numberOfPersonsController.dispose();
//     _vehicleNumberController.dispose();
//     _street1Controller.dispose();
//     _street2Controller.dispose();
//     _personToMeetController.dispose();
//     _natureOfVisitController.dispose();
//     _fromDateController.dispose();
//     _toDateController.dispose();
//     super.dispose();
//     print('VisitorDashboardScreen disposed');
//   }

//   Future<void> _pickPhoto() async {
//     print('Photo picker triggered');
//     final ImageSource? source = await showModalBottomSheet<ImageSource>(
//       context: context,
//       builder: (_) => SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Icon(Icons.camera_alt),
//               title: const Text('Take Photo'),
//               onTap: () => Navigator.pop(context, ImageSource.camera),
//             ),
//             ListTile(
//               leading: const Icon(Icons.photo_library),
//               title: const Text('Choose from Gallery'),
//               onTap: () => Navigator.pop(context, ImageSource.gallery),
//             ),
//             if (_photoPath != null)
//               ListTile(
//                 leading: const Icon(Icons.delete, color: Colors.red),
//                 title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
//                 onTap: () {
//                   setState(() {
//                     _photoPath = null;
//                   });
//                   Navigator.pop(context);
//                 },
//               ),
//           ],
//         ),
//       ),
//     );

//     if (source == null) {
//       print('Photo source selection cancelled');
//       return;
//     }
    
//     try {
//       final picked = await _picker.pickImage(source: source, imageQuality: 80);
//       if (picked != null) {
//         setState(() {
//           _photoPath = picked.path;
//         });
//         print('Photo selected: ${picked.path}');
//       } else {
//         print('No photo selected');
//       }
//     } catch (e) {
//       print('Error picking photo: $e');
//       _showErrorSnackbar('Error picking photo: $e');
//     }
//   }

//   Future<void> _selectFromDate() async {
//     print('Selecting from date');
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime(2100),
//     );
    
//     if (picked != null) {
//       setState(() {
//         _fromDate = picked;
//         _fromDateController.text = "${picked.day}/${picked.month}/${picked.year}";
//       });
//       print('From date selected: ${_fromDateController.text}');
      
//       // If toDate is before fromDate, reset toDate
//       if (_toDate != null && _toDate!.isBefore(picked)) {
//         setState(() {
//           _toDate = null;
//           _toDateController.clear();
//         });
//         print('To date reset because it was before from date');
//       }
//     }
//   }

//   Future<void> _selectToDate() async {
//     print('Selecting to date');
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: _fromDate ?? DateTime.now(),
//       firstDate: _fromDate ?? DateTime.now(),
//       lastDate: DateTime(2100),
//     );
    
//     if (picked != null) {
//       setState(() {
//         _toDate = picked;
//         _toDateController.text = "${picked.day}/${picked.month}/${picked.year}";
//       });
//       print('To date selected: ${_toDateController.text}');
//     }
//   }

//   Future<void> _loadCountries() async {
//     print('Loading countries...');
//     setState(() {
//       _isLoading = true;
//     });
    
//     try {
//       final countries = await _locationService.getCountries();
//       setState(() {
//         _countries = countries;
//         _countriesLoaded = true;
//         _isLoading = false;
//       });
//       print('Countries loaded successfully: ${countries.length} countries');
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Failed to load countries: $e');
//       _showErrorSnackbar('Failed to load countries: $e');
//     }
//   }

//   Future<void> _loadStates(int countryId) async {
//     print('Loading states for country ID: $countryId');
//     setState(() {
//       _isLoading = true;
//     });
    
//     try {
//       final states = await _locationService.getStates(countryId);
//       setState(() {
//         _states = states;
//         _statesLoaded = true;
//         _isLoading = false;
//       });
//       print('States loaded successfully: ${states.length} states');
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Failed to load states: $e');
//       _showErrorSnackbar('Failed to load states: $e');
//     }
//   }

//   Future<void> _loadCities(int stateId) async {
//     print('Loading cities for state ID: $stateId');
//     setState(() {
//       _isLoading = true;
//     });
    
//     try {
//       final cities = await _locationService.getCities(stateId);
//       print('Cities loaded: ${cities.length}');
//       for (var city in cities) {
//         print('City: ${city.name} (ID: ${city.id})');
//       }
      
//       setState(() {
//         _cities = cities;
//         _citiesLoaded = true;
//         _isLoading = false;
//       });
//       print('Cities loaded successfully: ${cities.length} cities');
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Failed to load cities: $e');
//       _showErrorSnackbar('Failed to load cities: $e');
//     }
//   }

//   Future<void> _loadEmployees() async {
//     print('Loading employees...');
//     setState(() {
//       _loadingEmployees = true;
//     });
    
//     try {
//       final employees = await _locationService.getEmployees();
//       setState(() {
//         _employees = employees;
//         _employeesLoaded = true;
//         _loadingEmployees = false;
//       });
//       print('Employees loaded successfully: ${employees.length} employees');
//     } catch (e) {
//       setState(() {
//         _loadingEmployees = false;
//       });
//       print('Failed to load employees: $e');
//       _showErrorSnackbar('Failed to load employees: $e');
//     }
//   }

//   Future<void> _loadVisitTypes() async {
//   print('Loading visit types...');
//   setState(() {
//     _loadingVisitTypes = true;
//   });
  
//   try {
//     final visitTypes = await _locationService.getVisitTypes();
//     setState(() {
//       _visitTypes = visitTypes;
//       _visitTypesLoaded = true;
//       _loadingVisitTypes = false;
//     });
//     print('Visit types loaded successfully: ${visitTypes.length} types');
//   } catch (e) {
//     setState(() {
//       _loadingVisitTypes = false;
//     });
//     print('Failed to load visit types: $e');
//     _showErrorSnackbar('Failed to load visit types: $e');
//   }
// }

//   Future<void> _submitForm() async {
//     print('Form submission started');
    
//     // Debug prints to see current values
//     print('Selected Country: ${_selectedCountry?.name}');
//     print('Selected State: ${_selectedState?.name}');
//     print('Selected City: ${_selectedCity?.name}');
//     print('Visit Type: $_visitType');
//     print('From Date: $_fromDate');
//     print('To Date: $_toDate');
    
//     // First validate the form fields
//     if (!_formKey.currentState!.validate()) {
//       print('Form validation failed for text fields');
//       return;
//     }
    
//     // Then validate dropdowns and dates
//     if (_selectedCountry == null) {
//       _showErrorSnackbar('Please select a country');
//       return;
//     }
    
//     if (_selectedState == null) {
//       _showErrorSnackbar('Please select a state');
//       return;
//     }
    
//     if (_selectedCity == null) {
//       _showErrorSnackbar('Please select a city');
//       return;
//     }
    
//     if (_visitType == 'Select Visit Type') {
//       _showErrorSnackbar('Please select a visit type');
//       return;
//     }
    
//     if (_fromDate == null) {
//       _showErrorSnackbar('Please select from date');
//       return;
//     }
    
//     if (_toDate == null) {
//       _showErrorSnackbar('Please select to date');
//       return;
//     }
    
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // Find the selected employee
//       final selectedEmployee = _employees.firstWhere(
//         (employee) => employee.name == _personToMeetController.text,
//         orElse: () => PersonToMeet(
//           id: 0, 
//           name: _personToMeetController.text, 
//           email: '', 
//           department: '', 
//           phone: '', 
//           isActive: true
//         ),
//       );

//       // Create the model with fromDate and toDate
//       final preApproveEntry = PreApproveEntryModel(
//         name: _nameController.text,
//         mobile: _countryCode + _mobileController.text,
//         email: _emailController.text,
//         numberOfPersons: int.tryParse(_numberOfPersonsController.text) ?? 1,
//         vehicleNumber: _vehicleNumberController.text,
//         street1: _street1Controller.text,
//         street2: _street2Controller.text,
//         countryId: _selectedCountry!.id,
//         stateId: _selectedState!.id,
//         cityId: _selectedCity!.id,
//         visitType: _selectedVisitType?.key ?? '', 
//         personToMeetId: selectedEmployee.id,
//         natureOfVisit: _natureOfVisitController.text,
//         roomAssigned: '',
//         isAlumni: false,
//         fromDate: _fromDate!,
//         toDate: _toDate!,
//         organization: null,
//         photoPath: _photoPath,
//       );

//       print('Pre-approve entry model created: ${preApproveEntry.toJson()}');

//       // Call the API
// final response = await _locationService.createPreApprovedEntry(preApproveEntry);

// if (response['status'] == 'SUCCESS') {
//   print('Pre-approved entry created successfully! Visit No: ${response['visit_no']}');
  
//   // Show success message
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(
//       content: Text('Your Form is Submitted Successfully!'),
//       backgroundColor: Colors.green,
//       duration: const Duration(seconds: 5),
//     ),
//   );
  
//   // Clear the form
//   _formKey.currentState!.reset();
//   setState(() {
//     _photoPath = null;
//     _selectedCountry = null;
//     _selectedState = null;
//     _selectedCity = null;
//     _selectedVisitType = null;
//     _fromDate = null;
//     _toDate = null;
//     _countries.clear();
//     _states.clear();
//     _cities.clear();
//     _visitTypes.clear();
//     _countriesLoaded = false;
//     _statesLoaded = false;
//     _citiesLoaded = false;
    
//     // Clear text controllers
//     _nameController.clear();
//     _mobileController.clear();
//     _emailController.clear();
//     _numberOfPersonsController.clear();
//     _vehicleNumberController.clear();
//     _street1Controller.clear();
//     _street2Controller.clear();
//     _personToMeetController.clear();
//     _natureOfVisitController.clear();
//     _fromDateController.clear();
//     _toDateController.clear();
//   });
  
//   print('Form cleared successfully');
// } else {
//   // Handle API response that's not successful
//   print('API returned error: ${response['message']}');
//   _showErrorSnackbar(response['message'] ?? 'Form submission failed');
// }
//     } catch (e) {
//       print('Error submitting form: $e');
//       _showErrorSnackbar('Error submitting form: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Form submission completed');
//     }
//   }

//   void _showErrorSnackbar(String message) {
//     print('Showing error snackbar: $message');
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('Building VisitorDashboardScreen');
    
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: backGroundColor,
//         centerTitle: true,
//         title: const Text(
//           'New Visitor Entry',
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//         ),
//       ),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Photo picker
//                 Center(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickPhoto,
//                         child: Container(
//                           width: 120,
//                           height: 120,
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade200,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: Colors.grey.shade400,
//                               width: 1,
//                             ),
//                           ),
//                           child: _photoPath == null
//                               ? Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(Icons.camera_alt, 
//                                         size: 40, 
//                                         color: Colors.grey.shade600),
//                                     const SizedBox(height: 8),
//                                     Text(
//                                       'Add Photo',
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w500,
//                                         color: Colors.grey.shade700,
//                                       ),
//                                     ),
//                                   ],
//                                 )
//                               : ClipRRect(
//                                   borderRadius: BorderRadius.circular(12),
//                                   child: Image.file(
//                                     File(_photoPath!),
//                                     width: 120,
//                                     height: 120,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                         ),
//                       ),
//                       if (_photoPath != null)
//                         TextButton(
//                           onPressed: () {
//                             setState(() {
//                               _photoPath = null;
//                             });
//                           },
//                           child: const Text(
//                             'Remove Photo',
//                             style: TextStyle(
//                               color: Colors.red,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
                
//                 // Basic Info
//                 _buildField('Name', 'Enter your full name', _nameController,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Name is required';
//                   }
//                   if (value.length < 3) {
//                     return 'Name must be at least 3 characters';
//                   }
//                   return null;
//                 }),
                
//                 // Mobile with country code
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Mobile No:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                     const SizedBox(height: 6),
//                     Row(
//                       children: [
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade200,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: CountryCodePicker(
//                             onChanged: (code) {
//                               _countryCode = code.dialCode ?? '+91';
//                               print('Country code changed to: $_countryCode');
//                             },
//                             initialSelection: 'IN',
//                             favorite: ['+91', 'IN'],
//                             showCountryOnly: false,
//                             showOnlyCountryWhenClosed: false,
//                             alignLeft: false,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextFormField(
//                             controller: _mobileController,
//                             keyboardType: TextInputType.phone,
//                             maxLength: 10,
//                             decoration: InputDecoration(
//                               hintText: 'Enter mobile number',
//                               filled: true,
//                               fillColor: Colors.grey.shade200,
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide.none,
//                               ),
//                               counterText: '',
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Mobile number is required';
//                               }
//                               if (value.length != 10) {
//                                 return 'Mobile number must be 10 digits';
//                               }
//                               if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
//                                 return 'Enter only digits (0-9)';
//                               }
//                               return null;
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                   ],
//                 ),
                
//                 _buildField('Email', 'Enter email address', _emailController, 
//                     type: TextInputType.emailAddress,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Email is required';
//                   }
//                   if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                     return 'Enter a valid email address';
//                   }
//                   return null;
//                 }),
                
//                 _buildField('Number of Persons', 'Enter number', _numberOfPersonsController,
//                     type: TextInputType.number),
                
//                 _buildField('Vehicle Number', 'Enter vehicle number', _vehicleNumberController),
                
//                 // Date Fields
//                 _buildDateField('From Date', 'Select from date', _fromDateController, _selectFromDate),
//                 _buildDateField('To Date', 'Select to date', _toDateController, _selectToDate),
                
//                 // Address Section
//                 _buildField('Street 1', 'Enter address line 1', _street1Controller,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Address line 1 is required';
//                   }
//                   return null;
//                 }),
                
//                 _buildField('Street 2', 'Enter address line 2 (optional)', _street2Controller, required: false),
                
//                 // Country Dropdown
//                 const Text('Country:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 6),
//                 _buildCountryDropdown(),
//                 const SizedBox(height: 16),
                
//                 // State Dropdown
//                 const Text('State:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 6),
//                 _buildStateDropdown(),
//                 const SizedBox(height: 16),
                
//                 // City Dropdown
//                 const Text('City:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 6),
//                 _buildCityDropdown(),
//                 const SizedBox(height: 16),
                
//                 // Visit Type Dropdown
// Column(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//     const Text('Visit Type:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//     const SizedBox(height: 6),
//     DropdownSearch<VisitTypeOption>(
//       popupProps: PopupProps.menu(
//         showSearchBox: true,
//         searchFieldProps: TextFieldProps(
//           decoration: InputDecoration(
//             hintText: "Search visit type...",
//             border: const OutlineInputBorder(),
//           ),
//         ),
//         itemBuilder: (context, item, isSelected) => ListTile(
//           title: Text(item.label),
//         ),
//       ),
//       asyncItems: (String filter) async {
//         print('Filtering visit types with: $filter');
//         if (!_visitTypesLoaded && !_loadingVisitTypes) {
//           await _loadVisitTypes();
//         }
        
//         return _visitTypes.where((type) => 
//           type.label.toLowerCase().contains(filter.toLowerCase()) ||
//           type.key.toLowerCase().contains(filter.toLowerCase())
//         ).toList();
//       },
//       itemAsString: (item) => item.label,
//       selectedItem: _selectedVisitType,
//       dropdownDecoratorProps: DropDownDecoratorProps(
//         dropdownSearchDecoration: InputDecoration(
//           hintText: "Select visit type",
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//       ),
//       onChanged: (VisitTypeOption? value) {
//         print('Visit type selected: ${value?.key} - ${value?.label}');
//         setState(() {
//           _selectedVisitType = value;
//           _visitType = value?.key ?? '';
//         });
//       },
//       validator: (v) => v == null ? 'Visit type is required' : null,
//     ),
//     const SizedBox(height: 16),
//   ],
// ),
                
//                 // Person to Meet Dropdown
//                 _buildPersonToMeetDropdown(),
                
//                 // Other fields
//                 _buildField('Nature of Visit', 'e.g., Official, Personal', _natureOfVisitController),
                
//                 const SizedBox(height: 24),
                
//                 // Submit Button
//                 _isLoading
//                     ? const Center(child: CircularProgressIndicator())
//                     : ElevatedButton(
//                         onPressed: _submitForm,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.black,
//                           foregroundColor: Colors.white,
//                           minimumSize: const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text('SUBMIT',
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold)),
//                       ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCountryDropdown() {
//     return DropdownSearch<LocationOption>(
//       popupProps: PopupProps.menu(
//         showSearchBox: true,
//         searchFieldProps: TextFieldProps(
//           decoration: InputDecoration(
//             hintText: "Search country...",
//             border: const OutlineInputBorder(),
//           ),
//         ),
//         itemBuilder: (context, item, isSelected) => ListTile(
//           title: Text(item.name),
//         ),
//       ),
//       asyncItems: (String filter) async {
//         print('Filtering countries with: $filter');
//         // Load countries only if not already loaded
//         if (!_countriesLoaded) {
//           await _loadCountries();
//         }
//         return _countries.where((country) => 
//           country.name.toLowerCase().contains(filter.toLowerCase())
//         ).toList();
//       },
//       itemAsString: (item) => item.name,
//       selectedItem: _selectedCountry,
//       dropdownDecoratorProps: DropDownDecoratorProps(
//         dropdownSearchDecoration: InputDecoration(
//           hintText: "Select country",
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//       ),
//       onChanged: (LocationOption? value) {
//         print('Country selected: ${value?.name}');
//         setState(() {
//           _selectedCountry = value;
//           _selectedState = null;
//           _selectedCity = null;
//           _states.clear();
//           _cities.clear();
//           _statesLoaded = false;
//           _citiesLoaded = false;
//         });
//         if (value != null) {
//           _loadStates(value.id);
//         }
//       },
//       validator: (v) => v == null ? 'Country is required' : null,
//     );
//   }

//   Widget _buildStateDropdown() {
//     return DropdownSearch<LocationOption>(
//       popupProps: PopupProps.menu(
//         showSearchBox: true,
//         searchFieldProps: TextFieldProps(
//           decoration: InputDecoration(
//             hintText: "Search state...",
//             border: const OutlineInputBorder(),
//           ),
//         ),
//         itemBuilder: (context, item, isSelected) => ListTile(
//           title: Text(item.name),
//         ),
//       ),
//       asyncItems: (String filter) async {
//         print('Filtering states with: $filter');
//         if (_selectedCountry == null) {
//           print('No country selected, returning empty states list');
//           return [];
//         }
//         // Load states only if not already loaded and country is selected
//         if (!_statesLoaded && _selectedCountry != null) {
//           await _loadStates(_selectedCountry!.id);
//         }
//         return _states.where((state) => 
//           state.name.toLowerCase().contains(filter.toLowerCase())
//         ).toList();
//       },
//       itemAsString: (item) => item.name,
//       selectedItem: _selectedState,
//       dropdownDecoratorProps: DropDownDecoratorProps(
//         dropdownSearchDecoration: InputDecoration(
//           hintText: _selectedCountry == null 
//               ? "Select country first" 
//               : "Select state",
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//       ),
//       enabled: _selectedCountry != null,
//       onChanged: (LocationOption? value) {
//         print('State selected: ${value?.name}');
//         setState(() {
//           _selectedState = value;
//           _selectedCity = null;
//           _cities.clear();
//           _citiesLoaded = false;
//         });
//         if (value != null) {
//           _loadCities(value.id);
//         }
//       },
//       validator: (v) => v == null ? 'State is required' : null,
//     );
//   }

//   Widget _buildCityDropdown() {
//     return DropdownSearch<LocationOption>(
//       popupProps: PopupProps.menu(
//         showSearchBox: true,
//         searchFieldProps: TextFieldProps(
//           decoration: InputDecoration(
//             hintText: "Search city...",
//             border: const OutlineInputBorder(),
//           ),
//         ),
//         itemBuilder: (context, item, isSelected) => ListTile(
//           title: Text(item.name),
//         ),
//       ),
//       asyncItems: (String filter) async {
//         print('Filtering cities with: $filter');
//         if (_selectedState == null) {
//           print('No state selected, returning empty cities list');
//           return [];
//         }
//         // Load cities only if not already loaded and state is selected
//         if (!_citiesLoaded && _selectedState != null) {
//           await _loadCities(_selectedState!.id);
//         }
//         return _cities.where((city) => 
//           city.name.toLowerCase().contains(filter.toLowerCase())
//         ).toList();
//       },
//       itemAsString: (item) => item.name,
//       selectedItem: _selectedCity,
//       dropdownDecoratorProps: DropDownDecoratorProps(
//         dropdownSearchDecoration: InputDecoration(
//           hintText: _selectedState == null 
//               ? "Select state first" 
//               : "Select city",
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//       ),
//       enabled: _selectedState != null,
//       onChanged: (LocationOption? value) {
//         print('City selected: ${value?.name}');
//         setState(() {
//           _selectedCity = value;
//         });
//       },
//       validator: (v) {
//         print('City validator called with: ${v?.name}');
//         return v == null ? 'City is required' : null;
//       },
//     );
//   }

//   Widget _buildPersonToMeetDropdown() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text('Person to Meet:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         DropdownSearch<PersonToMeet>(
//           popupProps: PopupProps.menu(
//             showSearchBox: true,
//             searchFieldProps: TextFieldProps(
//               decoration: InputDecoration(
//                 hintText: "Search employee...",
//                 border: const OutlineInputBorder(),
//               ),
//             ),
//             itemBuilder: (context, item, isSelected) => ListTile(
//               title: Text(item.name),
//               subtitle: Text(item.department),
//             ),
//           ),
//           asyncItems: (String filter) async {
//             print('Filtering employees with: $filter');
//             if (!_employeesLoaded && !_loadingEmployees) {
//               await _loadEmployees();
//             }
            
//             return _employees.where((employee) => 
//               employee.name.toLowerCase().contains(filter.toLowerCase()) ||
//               employee.department.toLowerCase().contains(filter.toLowerCase())
//             ).toList();
//           },
//           itemAsString: (item) => item.name,
//           dropdownDecoratorProps: DropDownDecoratorProps(
//             dropdownSearchDecoration: InputDecoration(
//               hintText: "Select person to meet",
//               filled: true,
//               fillColor: Colors.grey.shade200,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             ),
//           ),
//           onChanged: (PersonToMeet? value) {
//             print('Person to meet selected: ${value?.name}');
//             setState(() {
//               _personToMeetController.text = value?.name ?? '';
//             });
//           },
//           validator: (v) => v == null ? 'Person to meet is required' : null,
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }

//   Widget _buildDateField(String label, String hint, TextEditingController ctrl, Function() onTap) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         GestureDetector(
//           onTap: onTap,
//           child: AbsorbPointer(
//             child: TextFormField(
//               controller: ctrl,
//               decoration: InputDecoration(
//                 hintText: hint,
//                 filled: true,
//                 fillColor: Colors.grey.shade200,
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 suffixIcon: const Icon(Icons.calendar_today, size: 20),
//               ),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return '$label is required';
//                 }
//                 return null;
//               },
//             ),
//           ),
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }

//   Widget _buildField(String label, String hint, TextEditingController ctrl,
//       {TextInputType type = TextInputType.text,
//       String? Function(String?)? validator,
//       bool required = true}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         TextFormField(
//           controller: ctrl,
//           keyboardType: type,
//           decoration: InputDecoration(
//             hintText: hint,
//             filled: true,
//             fillColor: Colors.grey.shade200,
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//             ),
//           ),
//           validator: required 
//               ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//               : null,
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }
// }