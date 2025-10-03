//working with Dropdown search and country code-------------------------------------
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dropdown_search/dropdown_search.dart'; // Fixed import
import 'package:country_code_picker/country_code_picker.dart';
import 'package:visitor_management_system/Model/create_visitor_model.dart';
import 'package:visitor_management_system/Services/create_visitor_service.dart';

class CreateVisitorScreen extends StatefulWidget {
  const CreateVisitorScreen({super.key});

  @override
  State<CreateVisitorScreen> createState() => _CreateVisitorScreenState();
}

class _CreateVisitorScreenState extends State<CreateVisitorScreen> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Text controllers
  final name = TextEditingController();
  final email = TextEditingController();
  final mobile = TextEditingController();
  final street1 = TextEditingController();
  final street2 = TextEditingController();
  final idNumber = TextEditingController();
  final newCityController = TextEditingController();
  
  // Dropdown controllers
  final RxList<IdTypeOption> idTypeOptions = <IdTypeOption>[].obs;
  final RxList<LocationOption> countries = <LocationOption>[].obs;
  final RxList<LocationOption> states = <LocationOption>[].obs;
  final RxList<LocationOption> cities = <LocationOption>[].obs;
  
  final Rxn<LocationOption> selectedCountry = Rxn<LocationOption>();
  final Rxn<LocationOption> selectedState = Rxn<LocationOption>();
  final Rxn<LocationOption> selectedCity = Rxn<LocationOption>();
  
  final idType = ''.obs;
  final RxnString photoPath = RxnString();
  final isLoading = false.obs;
  final showNewCityField = false.obs;
  String countryCode = '+91'; // Default country code

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      isLoading.value = true;
      
      // Load ID types
      final idTypes = await CreateVisitorService.getIdTypeOptions();
      idTypeOptions.assignAll(idTypes);
      
      // Load countries
      final countryList = await CreateVisitorService.getCountries();
      countries.assignAll(countryList);
      
    } catch (e) {
      Get.snackbar('Error', 'Failed to load initial data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadStates(int countryId) async {
    try {
      isLoading.value = true;
      final stateList = await CreateVisitorService.getStates(countryId);
      states.assignAll(stateList);
      selectedState.value = null;
      selectedCity.value = null;
      cities.clear();
      showNewCityField.value = false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load states: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCities(int stateId) async {
    try {
      isLoading.value = true;
      final cityList = await CreateVisitorService.getCities(stateId);
      cities.assignAll(cityList);
      selectedCity.value = null;
      showNewCityField.value = false;
    } catch (e) {
      // Get.snackbar('Error', 'Failed to load cities: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            if (photoPath.value != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                onTap: () {
                  photoPath.value = null;
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );

    if (source == null) return;
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) photoPath.value = picked.path;
  }

  void _submitForm() async {
    if (!formKey.currentState!.validate()) return;
    if (photoPath.value == null) {
      Get.snackbar('Error', 'Please add a photo');
      return;
    }

    try {
      isLoading.value = true;
      
      final visitor = CreateVisitorModel(
        name: name.text.trim(),
        mobile: '$countryCode${mobile.text.trim()}', // Combine country code with mobile number
        email: email.text.trim(),
        street1: street1.text.trim(),
        street2: street2.text.trim(),
        country: selectedCountry.value?.name,
        countryId: selectedCountry.value?.id,
        state: selectedState.value?.name,
        stateId: selectedState.value?.id,
        city: showNewCityField.value ? null : selectedCity.value?.name,
        cityId: showNewCityField.value ? null : selectedCity.value?.id,
        newCity: showNewCityField.value ? newCityController.text.trim() : null,
        idType: idType.value,
        aadhaarcard: idType.value == 'aadhaar' ? idNumber.text.trim() : null,
        pancard: idType.value == 'pan' ? idNumber.text.trim() : null,
        voterId: idType.value == 'voter' ? idNumber.text.trim() : null,
        photo: photoPath.value,
      );

      final result = await CreateVisitorService.createVisitor(visitor);
      
      if (!mounted) return;
      
      if (result['status'] == true) {
        // Show green success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Visitor Created Successfully!',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        
        // Navigate back after a short delay
        Future.delayed(Duration(seconds: 2), () {
          Get.back(result: {'success': true, 'message': 'Visitor created successfully'});
        });
      } else {
        Get.snackbar('Error', result['message'] ?? 'Failed to create visitor');
      }
      
    } catch (e) {
      Get.snackbar('Error', 'Failed to create visitor: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Widget buildField(
    String label,
    String hint,
    TextEditingController ctrl, {
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    bool required = true,
    bool isMobileField = false,
  }) {
    if (isMobileField) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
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
                    setState(() {
                      countryCode = code.dialCode ?? '+91';
                    });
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
                  controller: ctrl,
                  keyboardType: type,
                  maxLength: maxLength,
                  inputFormatters: inputFormatters,
                  decoration: InputDecoration(
                    hintText: hint,
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    counterText: '',
                    errorMaxLines: 2,
                  ),
                  validator: required 
                      ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: type,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.grey.shade200,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              counterText: '',
              errorMaxLines: 2,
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

  Widget _buildCountryDropdown() {
    return Obx(() {
      if (isLoading.value && countries.isEmpty) {
        return const CircularProgressIndicator();
      }
      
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
        items: countries,
        itemAsString: (item) => item.name,
        selectedItem: selectedCountry.value,
        dropdownDecoratorProps: DropDownDecoratorProps(
          dropdownSearchDecoration: InputDecoration(
            labelText: "Country",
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
        onChanged: (value) {
          selectedCountry.value = value;
          if (value != null) {
            _loadStates(value.id);
          }
        },
        validator: (v) => v == null ? 'Country is required' : null,
      );
    });
  }

  Widget _buildStateDropdown() {
    return Obx(() {
      if (isLoading.value && states.isEmpty && selectedCountry.value != null) {
        return const CircularProgressIndicator();
      }
      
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
        items: states.where((state) => state.countryId == selectedCountry.value?.id).toList(),
        itemAsString: (item) => item.name,
        selectedItem: selectedState.value,
        dropdownDecoratorProps: DropDownDecoratorProps(
          dropdownSearchDecoration: InputDecoration(
            labelText: "State",
            hintText: selectedCountry.value == null 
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
        enabled: selectedCountry.value != null,
        onChanged: (value) {
          selectedState.value = value;
          selectedCity.value = null;
          if (value != null) {
            _loadCities(value.id);
          } else {
            cities.clear();
          }
        },
        validator: (v) => v == null ? 'State is required' : null,
      );
    });
  }

  Widget _buildCityDropdown() {
    return Obx(() {
      if (isLoading.value && cities.isEmpty && selectedState.value != null) {
        return const CircularProgressIndicator();
      }
      final uniqueCities = <LocationOption>[];
      final seenIds = <int>{};   
      for (final city in cities) {
        if (!seenIds.contains(city.id)) {
          seenIds.add(city.id);
          uniqueCities.add(city);
        }
      }

      return Column(
        children: [
          DropdownButtonFormField<LocationOption>(
            value: selectedCity.value,
            decoration: InputDecoration(
              hintText: 'Select City',
              filled: true,
              fillColor: Colors.grey.shade200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            isExpanded: true,
            items: [
              DropdownMenuItem<LocationOption>(
                value: null,
                child: const Text('Select City'),
              ),
              ...uniqueCities
                  .where((city) => city.stateId == selectedState.value?.id)
                  .map((city) {
                return DropdownMenuItem<LocationOption>(
                  value: city,
                  child: Text(city.name),
                );
              }).toList(),
              DropdownMenuItem<LocationOption>(
                value: LocationOption(id: -1, name: 'Add New City'),
                child: const Text('+ Add New City', style: TextStyle(color: Colors.blue)),
              ),
            ],
            onChanged: (value) {
              if (value?.id == -1) {
                showNewCityField.value = true;
                selectedCity.value = null;
              } else {
                showNewCityField.value = false;
                selectedCity.value = value;
              }
            },
            validator: (v) => (v == null && !showNewCityField.value) ? 'City is required' : null,
          ),
          if (showNewCityField.value) ...[
            const SizedBox(height: 16),
            buildField('New City Name', 'Enter new city name', newCityController),
          ],
        ],
      );
    });
  }

  Widget _buildIdTypeDropdown() {
    return Obx(() => DropdownButtonFormField<String>(
      value: idType.value.isEmpty ? null : idType.value,
      decoration: InputDecoration(
        hintText: 'Select ID Type',
        filled: true,
        fillColor: Colors.grey.shade200,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: idTypeOptions.map((type) {
        return DropdownMenuItem(
          value: type.key,
          child: Text(type.label),
        );
      }).toList(),
      onChanged: (value) => idType.value = value!,
      validator: (v) => v == null || v.isEmpty ? 'ID Type is required' : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Visitor'), centerTitle: true),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Stack(
                  children: [
                    Obx(() => GestureDetector(
                          onTap: _pickPhoto,
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: photoPath.value == null 
                                ? null 
                                : FileImage(File(photoPath.value!)),
                            child: photoPath.value == null 
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.camera_alt, size: 32),
                                      const SizedBox(height: 4),
                                      Text('Add Photo', 
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade700,
                                          )),
                                    ],
                                  )
                                : null,
                          ),
                        )),
                    if (photoPath.value != null)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => photoPath.value = null,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                
                buildField('Name', 'Enter your full name', name,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name is required';
                  }
                  if (value.length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                }),
                
                buildField('Email ID', 'Enter email address', email, 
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
                
                buildField('Mobile No.', 'Enter mobile number', mobile,
                    type: TextInputType.phone,
                    maxLength: 10,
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
                isMobileField: true),
                
                buildField('Street 1', 'Enter address line 1', street1,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Address line 1 is required';
                  }
                  return null;
                }),
                
                buildField('Street 2', 'Enter address line 2 (optional)', street2, required: false),
                
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('ID Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                _buildIdTypeDropdown(),
                const SizedBox(height: 16),
                
                Obx(() => idType.value.isNotEmpty
                    ? buildField('${idTypeOptions.firstWhere((e) => e.key == idType.value).label} Number', 
                        'Enter ${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number', 
                        idNumber,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number is required';
                          }
                          if (idType.value == 'aadhaar') {
                            if (!RegExp(r'^[2-9]{1}[0-9]{3}[0-9]{4}[0-9]{4}$').hasMatch(value)) {
                              return 'Aadhaar must be 12 digits and not start with 0 or 1';
                            }
                          }
                          if (idType.value == 'pan' && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value)) {
                            return 'Enter valid PAN (e.g. ABCDE1234F)';
                          }
                          if (idType.value == 'voter' && value.length < 8) {
                            return 'Voter ID must be at least 8 characters';
                          }
                          return null;
                        })
                    : const SizedBox()),
                
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Country', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                _buildCountryDropdown(),
                const SizedBox(height: 16),
                
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('State', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                _buildStateDropdown(),
                const SizedBox(height: 16),
                
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('City', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                _buildCityDropdown(),
                const SizedBox(height: 16),
                
                const SizedBox(height: 24),
                Obx(() => isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Get.back(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade600,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text('Cancel', 
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text('Submit', 
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}













// //working with Dropdown search and country code-------------------------------------
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:country_code_picker/country_code_picker.dart';
// import 'package:visitor_management_system/Model/create_visitor_model.dart';
// import 'package:visitor_management_system/Services/create_visitor_service.dart';

// class CreateVisitorScreen extends StatefulWidget {
//   const CreateVisitorScreen({super.key});

//   @override
//   State<CreateVisitorScreen> createState() => _CreateVisitorScreenState();
// }

// class _CreateVisitorScreenState extends State<CreateVisitorScreen> {
//   final formKey = GlobalKey<FormState>();
//   final ImagePicker _picker = ImagePicker();

//   // Text controllers
//   final name = TextEditingController();
//   final email = TextEditingController();
//   final mobile = TextEditingController();
//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final idNumber = TextEditingController();
//   final newCityController = TextEditingController();
  
//   // Dropdown controllers
//   final RxList<IdTypeOption> idTypeOptions = <IdTypeOption>[].obs;
//   final RxList<LocationOption> countries = <LocationOption>[].obs;
//   final RxList<LocationOption> states = <LocationOption>[].obs;
//   final RxList<LocationOption> cities = <LocationOption>[].obs;
  
//   final Rxn<LocationOption> selectedCountry = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedState = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedCity = Rxn<LocationOption>();
  
//   final idType = ''.obs;
//   final RxnString photoPath = RxnString();
//   final isLoading = false.obs;
//   final showNewCityField = false.obs;
//   String countryCode = '+91'; // Default country code

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }

//   Future<void> _loadInitialData() async {
//     try {
//       isLoading.value = true;
      
//       // Load ID types
//       final idTypes = await CreateVisitorService.getIdTypeOptions();
//       idTypeOptions.assignAll(idTypes);
      
//       // Load countries
//       final countryList = await CreateVisitorService.getCountries();
//       countries.assignAll(countryList);
      
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load initial data: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _loadStates(int countryId) async {
//     try {
//       isLoading.value = true;
//       final stateList = await CreateVisitorService.getStates(countryId);
//       states.assignAll(stateList);
//       selectedState.value = null;
//       selectedCity.value = null;
//       cities.clear();
//       showNewCityField.value = false;
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load states: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _loadCities(int stateId) async {
//     try {
//       isLoading.value = true;
//       final cityList = await CreateVisitorService.getCities(stateId);
//       cities.assignAll(cityList);
//       selectedCity.value = null;
//       showNewCityField.value = false;
//     } catch (e) {
//     //  Get.snackbar('Error', 'Failed to load cities: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _pickPhoto() async {
//     final source = await showModalBottomSheet<ImageSource>(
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
//             if (photoPath.value != null)
//               ListTile(
//                 leading: const Icon(Icons.delete, color: Colors.red),
//                 title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
//                 onTap: () {
//                   photoPath.value = null;
//                   Navigator.pop(context);
//                 },
//               ),
//           ],
//         ),
//       ),
//     );

//     if (source == null) return;
//     final picked = await _picker.pickImage(source: source, imageQuality: 80);
//     if (picked != null) photoPath.value = picked.path;
//   }

//   void _submitForm() async {
//     if (!formKey.currentState!.validate()) return;
//     if (photoPath.value == null) {
//       Get.snackbar('Error', 'Please add a photo');
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       final visitor = CreateVisitorModel(
//         name: name.text.trim(),
//         mobile: '$countryCode${mobile.text.trim()}', // Combine country code with mobile number
//         email: email.text.trim(),
//         street1: street1.text.trim(),
//         street2: street2.text.trim(),
//         country: selectedCountry.value?.name,
//         countryId: selectedCountry.value?.id,
//         state: selectedState.value?.name,
//         stateId: selectedState.value?.id,
//         city: showNewCityField.value ? null : selectedCity.value?.name,
//         cityId: showNewCityField.value ? null : selectedCity.value?.id,
//         newCity: showNewCityField.value ? newCityController.text.trim() : null,
//         idType: idType.value,
//         aadhaarcard: idType.value == 'aadhaar' ? idNumber.text.trim() : null,
//         pancard: idType.value == 'pan' ? idNumber.text.trim() : null,
//         voterId: idType.value == 'voter' ? idNumber.text.trim() : null,
//         photo: photoPath.value,
//       );

//       final result = await CreateVisitorService.createVisitor(visitor);
      
//       if (!mounted) return;
      
//       if (result['status'] == true) {
//         Get.back(result: {'success': true, 'message': 'Visitor created successfully'});
//         Get.snackbar('Success', 'Visitor created successfully');
//       } else {
//         Get.snackbar('Error', result['message'] ?? 'Failed to create visitor');
//       }
      
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to create visitor: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Widget buildField(
//     String label,
//     String hint,
//     TextEditingController ctrl, {
//     TextInputType type = TextInputType.text,
//     String? Function(String?)? validator,
//     int? maxLength,
//     List<TextInputFormatter>? inputFormatters,
//     bool required = true,
//     bool isMobileField = false,
//   }) {
//     if (isMobileField) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//           ),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade200,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: CountryCodePicker(
//                   onChanged: (code) {
//                     setState(() {
//                       countryCode = code.dialCode ?? '+91';
//                     });
//                   },
//                   initialSelection: 'IN',
//                   favorite: ['+91', 'IN'],
//                   showCountryOnly: false,
//                   showOnlyCountryWhenClosed: false,
//                   alignLeft: false,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: TextFormField(
//                   controller: ctrl,
//                   keyboardType: type,
//                   maxLength: maxLength,
//                   inputFormatters: inputFormatters,
//                   decoration: InputDecoration(
//                     hintText: hint,
//                     filled: true,
//                     fillColor: Colors.grey.shade200,
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide.none,
//                     ),
//                     counterText: '',
//                     errorMaxLines: 2,
//                   ),
//                   validator: required 
//                       ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//                       : null,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//         ],
//       );
//     } else {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//           ),
//           const SizedBox(height: 6),
//           TextFormField(
//             controller: ctrl,
//             keyboardType: type,
//             maxLength: maxLength,
//             inputFormatters: inputFormatters,
//             decoration: InputDecoration(
//               hintText: hint,
//               filled: true,
//               fillColor: Colors.grey.shade200,
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               counterText: '',
//               errorMaxLines: 2,
//             ),
//             validator: required 
//                 ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//                 : null,
//           ),
//           const SizedBox(height: 16),
//         ],
//       );
//     }
//   }

//   Widget _buildCountryDropdown() {
//     return Obx(() {
//       if (isLoading.value && countries.isEmpty) {
//         return const CircularProgressIndicator();
//       }
      
//       return DropdownSearch<LocationOption>(
//         popupProps: PopupProps.menu(
//           showSearchBox: true,
//           searchFieldProps: TextFieldProps(
//             decoration: InputDecoration(
//               hintText: "Search country...",
//               border: const OutlineInputBorder(),
//             ),
//           ),
//           itemBuilder: (context, item, isSelected) => ListTile(
//             title: Text(item.name),
//           ),
//         ),
//         items: countries,
//         itemAsString: (item) => item.name,
//         selectedItem: selectedCountry.value,
//         dropdownDecoratorProps: DropDownDecoratorProps(
//           dropdownSearchDecoration: InputDecoration(
//             labelText: "Country",
//             hintText: "Select country",
//             filled: true,
//             fillColor: Colors.grey.shade200,
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//           ),
//         ),
//         onChanged: (value) {
//           selectedCountry.value = value;
//           if (value != null) {
//             _loadStates(value.id);
//           }
//         },
//         validator: (v) => v == null ? 'Country is required' : null,
//       );
//     });
//   }

//   Widget _buildStateDropdown() {
//     return Obx(() {
//       if (isLoading.value && states.isEmpty && selectedCountry.value != null) {
//         return const CircularProgressIndicator();
//       }
      
//       return DropdownSearch<LocationOption>(
//         popupProps: PopupProps.menu(
//           showSearchBox: true,
//           searchFieldProps: TextFieldProps(
//             decoration: InputDecoration(
//               hintText: "Search state...",
//               border: const OutlineInputBorder(),
//             ),
//           ),
//           itemBuilder: (context, item, isSelected) => ListTile(
//             title: Text(item.name),
//           ),
//         ),
//         items: states.where((state) => state.countryId == selectedCountry.value?.id).toList(),
//         itemAsString: (item) => item.name,
//         selectedItem: selectedState.value,
//         dropdownDecoratorProps: DropDownDecoratorProps(
//           dropdownSearchDecoration: InputDecoration(
//             labelText: "State",
//             hintText: selectedCountry.value == null 
//                 ? "Select country first" 
//                 : "Select state",
//             filled: true,
//             fillColor: Colors.grey.shade200,
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//           ),
//         ),
//         enabled: selectedCountry.value != null,
//         onChanged: (value) {
//           selectedState.value = value;
//           selectedCity.value = null;
//           if (value != null) {
//             _loadCities(value.id);
//           } else {
//             cities.clear();
//           }
//         },
//         validator: (v) => v == null ? 'State is required' : null,
//       );
//     });
//   }

//   Widget _buildCityDropdown() {
//     return Obx(() {
//       if (isLoading.value && cities.isEmpty && selectedState.value != null) {
//         return const CircularProgressIndicator();
//       }
//       final uniqueCities = <LocationOption>[];
//       final seenIds = <int>{};   
//       for (final city in cities) {
//         if (!seenIds.contains(city.id)) {
//           seenIds.add(city.id);
//           uniqueCities.add(city);
//         }
//       }

//       return Column(
//         children: [
//           DropdownButtonFormField<LocationOption>(
//             value: selectedCity.value,
//             decoration: InputDecoration(
//               hintText: 'Select City',
//               filled: true,
//               fillColor: Colors.grey.shade200,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             ),
//             isExpanded: true,
//             items: [
//               DropdownMenuItem<LocationOption>(
//                 value: null,
//                 child: const Text('Select City'),
//               ),
//               ...uniqueCities
//                   .where((city) => city.stateId == selectedState.value?.id)
//                   .map((city) {
//                 return DropdownMenuItem<LocationOption>(
//                   value: city,
//                   child: Text(city.name),
//                 );
//               }).toList(),
//               DropdownMenuItem<LocationOption>(
//                 value: LocationOption(id: -1, name: 'Add New City'),
//                 child: const Text('+ Add New City', style: TextStyle(color: Colors.blue)),
//               ),
//             ],
//             onChanged: (value) {
//               if (value?.id == -1) {
//                 showNewCityField.value = true;
//                 selectedCity.value = null;
//               } else {
//                 showNewCityField.value = false;
//                 selectedCity.value = value;
//               }
//             },
//             validator: (v) => (v == null && !showNewCityField.value) ? 'City is required' : null,
//           ),
//           if (showNewCityField.value) ...[
//             const SizedBox(height: 16),
//             buildField('New City Name', 'Enter new city name', newCityController),
//           ],
//         ],
//       );
//     });
//   }

//   Widget _buildIdTypeDropdown() {
//     return Obx(() => DropdownButtonFormField<String>(
//       value: idType.value.isEmpty ? null : idType.value,
//       decoration: InputDecoration(
//         hintText: 'Select ID Type',
//         filled: true,
//         fillColor: Colors.grey.shade200,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//       ),
//       items: idTypeOptions.map((type) {
//         return DropdownMenuItem(
//           value: type.key,
//           child: Text(type.label),
//         );
//       }).toList(),
//       onChanged: (value) => idType.value = value!,
//       validator: (v) => v == null || v.isEmpty ? 'ID Type is required' : null,
//     ));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Visitor'), centerTitle: true),
//       body: SafeArea(
//         child: Form(
//           key: formKey,
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Stack(
//                   children: [
//                     Obx(() => GestureDetector(
//                           onTap: _pickPhoto,
//                           child: CircleAvatar(
//                             radius: 50,
//                             backgroundImage: photoPath.value == null 
//                                 ? null 
//                                 : FileImage(File(photoPath.value!)),
//                             child: photoPath.value == null 
//                                 ? Column(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       const Icon(Icons.camera_alt, size: 32),
//                                       const SizedBox(height: 4),
//                                       Text('Add Photo', 
//                                           style: TextStyle(
//                                             fontSize: 12,
//                                             color: Colors.grey.shade700,
//                                           )),
//                                     ],
//                                   )
//                                 : null,
//                           ),
//                         )),
//                     if (photoPath.value != null)
//                       Positioned(
//                         right: 0,
//                         bottom: 0,
//                         child: GestureDetector(
//                           onTap: () => photoPath.value = null,
//                           child: Container(
//                             padding: const EdgeInsets.all(4),
//                             decoration: const BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(Icons.close, color: Colors.white, size: 16),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
                
//                 buildField('Name', 'Enter your full name', name,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Name is required';
//                   }
//                   if (value.length < 3) {
//                     return 'Name must be at least 3 characters';
//                   }
//                   return null;
//                 }),
                
//                 buildField('Email ID', 'Enter email address', email, 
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
                
//                 buildField('Mobile No.', 'Enter mobile number', mobile,
//                     type: TextInputType.phone,
//                     maxLength: 10,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Mobile number is required';
//                   }
//                   if (value.length != 10) {
//                     return 'Mobile number must be 10 digits';
//                   }
//                   if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
//                     return 'Enter only digits (0-9)';
//                   }
//                   return null;
//                 },
//                 isMobileField: true),
                
//                 buildField('Street 1', 'Enter address line 1', street1,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Address line 1 is required';
//                   }
//                   return null;
//                 }),
                
//                 buildField('Street 2', 'Enter address line 2 (optional)', street2, required: false),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('ID Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildIdTypeDropdown(),
//                 const SizedBox(height: 16),
                
//                 Obx(() => idType.value.isNotEmpty
//                     ? buildField('${idTypeOptions.firstWhere((e) => e.key == idType.value).label} Number', 
//                         'Enter ${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number', 
//                         idNumber,
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return '${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number is required';
//                           }
//                           if (idType.value == 'aadhaar') {
//                             if (!RegExp(r'^[2-9]{1}[0-9]{3}[0-9]{4}[0-9]{4}$').hasMatch(value)) {
//                               return 'Aadhaar must be 12 digits and not start with 0 or 1';
//                             }
//                           }
//                           if (idType.value == 'pan' && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value)) {
//                             return 'Enter valid PAN (e.g. ABCDE1234F)';
//                           }
//                           if (idType.value == 'voter' && value.length < 8) {
//                             return 'Voter ID must be at least 8 characters';
//                           }
//                           return null;
//                         })
//                     : const SizedBox()),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('Country', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildCountryDropdown(),
//                 const SizedBox(height: 16),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('State', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildStateDropdown(),
//                 const SizedBox(height: 16),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('City', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildCityDropdown(),
//                 const SizedBox(height: 16),
                
//                 const SizedBox(height: 24),
//                 Obx(() => isLoading.value
//                     ? const Center(child: CircularProgressIndicator())
//                     : Row(
//                         children: [
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () => Get.back(),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.grey.shade600,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20)),
//                               ),
//                               child: const Text('Cancel', 
//                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: _submitForm,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.black,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20)),
//                               ),
//                               child: const Text('Submit', 
//                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                             ),
//                           ),
//                         ],
//                       ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }











// //working code with country code
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:visitor_management_system/Model/create_visitor_model.dart';
// import 'package:visitor_management_system/Services/create_visitor_service.dart';
// import 'package:country_code_picker/country_code_picker.dart';

// class CreateVisitorScreen extends StatefulWidget {
//   const CreateVisitorScreen({super.key});

//   @override
//   State<CreateVisitorScreen> createState() => _CreateVisitorScreenState();
// }

// class _CreateVisitorScreenState extends State<CreateVisitorScreen> {
//   final formKey = GlobalKey<FormState>();
//   final ImagePicker _picker = ImagePicker();

//   // Text controllers
//   final name = TextEditingController();
//   final email = TextEditingController();
//   final mobile = TextEditingController();
//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final idNumber = TextEditingController();
//   final newCityController = TextEditingController();
  
//   // Dropdown controllers
//   final RxList<IdTypeOption> idTypeOptions = <IdTypeOption>[].obs;
//   final RxList<LocationOption> countries = <LocationOption>[].obs;
//   final RxList<LocationOption> states = <LocationOption>[].obs;
//   final RxList<LocationOption> cities = <LocationOption>[].obs;
  
//   final Rxn<LocationOption> selectedCountry = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedState = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedCity = Rxn<LocationOption>();
  
//   final idType = ''.obs;
//   final RxnString photoPath = RxnString();
//   final isLoading = false.obs;
//   final showNewCityField = false.obs;
//   String countryCode = '+1'; // Default country code

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }

//   Future<void> _loadInitialData() async {
//     try {
//       isLoading.value = true;
      
//       // Load ID types
//       final idTypes = await CreateVisitorService.getIdTypeOptions();
//       idTypeOptions.assignAll(idTypes);
      
//       // Load countries
//       final countryList = await CreateVisitorService.getCountries();
//       countries.assignAll(countryList);
      
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load initial data: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _loadStates(int countryId) async {
//     try {
//       isLoading.value = true;
//       final stateList = await CreateVisitorService.getStates(countryId);
//       states.assignAll(stateList);
//       selectedState.value = null;
//       selectedCity.value = null;
//       cities.clear();
//       showNewCityField.value = false;
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load states: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _loadCities(int stateId) async {
//     try {
//       isLoading.value = true;
//       final cityList = await CreateVisitorService.getCities(stateId);
//       cities.assignAll(cityList);
//       selectedCity.value = null;
//       showNewCityField.value = false;
//     } catch (e) {
//      // Get.snackbar('');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> _pickPhoto() async {
//     final source = await showModalBottomSheet<ImageSource>(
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
//             if (photoPath.value != null)
//               ListTile(
//                 leading: const Icon(Icons.delete, color: Colors.red),
//                 title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
//                 onTap: () {
//                   photoPath.value = null;
//                   Navigator.pop(context);
//                 },
//               ),
//           ],
//         ),
//       ),
//     );

//     if (source == null) return;
//     final picked = await _picker.pickImage(source: source, imageQuality: 80);
//     if (picked != null) photoPath.value = picked.path;
//   }

//   void _submitForm() async {
//     if (!formKey.currentState!.validate()) return;
//     if (photoPath.value == null) {
//       Get.snackbar('Error', 'Please add a photo');
//       return;
//     }

//     try {
//       isLoading.value = true;
      
//       final visitor = CreateVisitorModel(
//         name: name.text.trim(),
//         mobile: '$countryCode${mobile.text.trim()}', // Combine country code with mobile number
//         email: email.text.trim(),
//         street1: street1.text.trim(),
//         street2: street2.text.trim(),
//         country: selectedCountry.value?.name,
//         countryId: selectedCountry.value?.id,
//         state: selectedState.value?.name,
//         stateId: selectedState.value?.id,
//         city: showNewCityField.value ? null : selectedCity.value?.name,
//         cityId: showNewCityField.value ? null : selectedCity.value?.id,
//         newCity: showNewCityField.value ? newCityController.text.trim() : null,
//         idType: idType.value,
//         aadhaarcard: idType.value == 'aadhaar' ? idNumber.text.trim() : null,
//         pancard: idType.value == 'pan' ? idNumber.text.trim() : null,
//         voterId: idType.value == 'voter' ? idNumber.text.trim() : null,
//         photo: photoPath.value,
//       );

//       final result = await CreateVisitorService.createVisitor(visitor);
      
//       if (!mounted) return;
      
//       if (result['status'] == true) {
//         Get.back(result: {'success': true, 'message': 'Visitor created successfully'});
//         Get.snackbar('Success', 'Visitor created successfully');
//       } else {
//         Get.snackbar('Error', result['message'] ?? 'Failed to create visitor');
//       }
      
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to create visitor: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Widget buildField(
//     String label,
//     String hint,
//     TextEditingController ctrl, {
//     TextInputType type = TextInputType.text,
//     String? Function(String?)? validator,
//     int? maxLength,
//     List<TextInputFormatter>? inputFormatters,
//     bool required = true,
//     bool isMobileField = false,
//   }) {
//     if (isMobileField) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//           ),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade200,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: CountryCodePicker(
//                   onChanged: (code) {
//                     setState(() {
//                       countryCode = code.dialCode ?? '+1';
//                     });
//                   },
//                   initialSelection: 'US',
//                   favorite: ['+1', 'US'],
//                   showCountryOnly: false,
//                   showOnlyCountryWhenClosed: false,
//                   alignLeft: false,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: TextFormField(
//                   controller: ctrl,
//                   keyboardType: type,
//                   maxLength: maxLength,
//                   inputFormatters: inputFormatters,
//                   decoration: InputDecoration(
//                     hintText: hint,
//                     filled: true,
//                     fillColor: Colors.grey.shade200,
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide.none,
//                     ),
//                     counterText: '',
//                     errorMaxLines: 2,
//                   ),
//                   validator: required 
//                       ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//                       : null,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//         ],
//       );
//     } else {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//           ),
//           const SizedBox(height: 6),
//           TextFormField(
//             controller: ctrl,
//             keyboardType: type,
//             maxLength: maxLength,
//             inputFormatters: inputFormatters,
//             decoration: InputDecoration(
//               hintText: hint,
//               filled: true,
//               fillColor: Colors.grey.shade200,
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               counterText: '',
//               errorMaxLines: 2,
//             ),
//             validator: required 
//                 ? validator ?? (v) => v == null || v.isEmpty ? '$label is required' : null
//                 : null,
//           ),
//           const SizedBox(height: 16),
//         ],
//       );
//     }
//   }

//   Widget _buildCountryDropdown() {
//     return Obx(() {
//       if (isLoading.value && countries.isEmpty) {
//         return const CircularProgressIndicator();
//       }
      
//       return DropdownButtonFormField<LocationOption>(
//         value: selectedCountry.value,
//         decoration: InputDecoration(
//           hintText: 'Select Country',
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//         isExpanded: true,
//         items: countries.map((country) {
//           return DropdownMenuItem(
//             value: country,
//             child: Text(
//               country.name,
//               overflow: TextOverflow.ellipsis,
//             ),
//           );
//         }).toList(),
//         onChanged: (value) {
//           selectedCountry.value = value;
//           if (value != null) {
//             _loadStates(value.id);
//           }
//         },
//         validator: (v) => v == null ? 'Country is required' : null,
//       );
//     });
//   }

//   Widget _buildStateDropdown() {
//     return Obx(() {
//       if (isLoading.value && states.isEmpty && selectedCountry.value != null) {
//         return const CircularProgressIndicator();
//       }
      
//       return DropdownButtonFormField<LocationOption>(
//         value: selectedState.value,
//         decoration: InputDecoration(
//           hintText: 'Select State',
//           filled: true,
//           fillColor: Colors.grey.shade200,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         ),
//         isExpanded: true,
//         items: states
//             .where((state) => state.countryId == selectedCountry.value?.id)
//             .map((state) {
//           return DropdownMenuItem(
//             value: state,
//             child: Text(
//               state.name,
//               overflow: TextOverflow.ellipsis,
//             ),
//           );
//         }).toList(),
//         onChanged: (value) {
//           selectedState.value = value;
//           selectedCity.value = null;
//           if (value != null) {
//             _loadCities(value.id);
//           } else {
//             cities.clear();
//           }
//         },
//         validator: (v) => v == null ? 'State is required' : null,
//       );
//     });
//   }

//   Widget _buildCityDropdown() {
//     return Obx(() {
//       if (isLoading.value && cities.isEmpty && selectedState.value != null) {
//         return const CircularProgressIndicator();
//       }
//       final uniqueCities = <LocationOption>[];
//       final seenIds = <int>{};   
//       for (final city in cities) {
//         if (!seenIds.contains(city.id)) {
//           seenIds.add(city.id);
//           uniqueCities.add(city);
//         }
//       }

//       return Column(
//         children: [
//           DropdownButtonFormField<LocationOption>(
//             value: selectedCity.value,
//             decoration: InputDecoration(
//               hintText: 'Select City',
//               filled: true,
//               fillColor: Colors.grey.shade200,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             ),
//             isExpanded: true,
//             items: [
//               DropdownMenuItem<LocationOption>(
//                 value: null,
//                 child: const Text('Select City'),
//               ),
//               ...uniqueCities
//                   .where((city) => city.stateId == selectedState.value?.id)
//                   .map((city) {
//                 return DropdownMenuItem<LocationOption>(
//                   value: city,
//                   child: Text(city.name),
//                 );
//               }).toList(),
//               DropdownMenuItem<LocationOption>(
//                 value: LocationOption(id: -1, name: 'Add New City'),
//                 child: const Text('+ Add New City', style: TextStyle(color: Colors.blue)),
//               ),
//             ],
//             onChanged: (value) {
//               if (value?.id == -1) {
//                 showNewCityField.value = true;
//                 selectedCity.value = null;
//               } else {
//                 showNewCityField.value = false;
//                 selectedCity.value = value;
//               }
//             },
//             validator: (v) => (v == null && !showNewCityField.value) ? 'City is required' : null,
//           ),
//           if (showNewCityField.value) ...[
//             const SizedBox(height: 16),
//             buildField('New City Name', 'Enter new city name', newCityController),
//           ],
//         ],
//       );
//     });
//   }

//   Widget _buildIdTypeDropdown() {
//     return Obx(() => DropdownButtonFormField<String>(
//       value: idType.value.isEmpty ? null : idType.value,
//       decoration: InputDecoration(
//         hintText: 'Select ID Type',
//         filled: true,
//         fillColor: Colors.grey.shade200,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//       ),
//       items: idTypeOptions.map((type) {
//         return DropdownMenuItem(
//           value: type.key,
//           child: Text(type.label),
//         );
//       }).toList(),
//       onChanged: (value) => idType.value = value!,
//       validator: (v) => v == null || v.isEmpty ? 'ID Type is required' : null,
//     ));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Visitor'), centerTitle: true),
//       body: SafeArea(
//         child: Form(
//           key: formKey,
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Stack(
//                   children: [
//                     Obx(() => GestureDetector(
//                           onTap: _pickPhoto,
//                           child: CircleAvatar(
//                             radius: 50,
//                             backgroundImage: photoPath.value == null 
//                                 ? null 
//                                 : FileImage(File(photoPath.value!)),
//                             child: photoPath.value == null 
//                                 ? Column(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       const Icon(Icons.camera_alt, size: 32),
//                                       const SizedBox(height: 4),
//                                       Text('Add Photo', 
//                                           style: TextStyle(
//                                             fontSize: 12,
//                                             color: Colors.grey.shade700,
//                                           )),
//                                     ],
//                                   )
//                                 : null,
//                           ),
//                         )),
//                     if (photoPath.value != null)
//                       Positioned(
//                         right: 0,
//                         bottom: 0,
//                         child: GestureDetector(
//                           onTap: () => photoPath.value = null,
//                           child: Container(
//                             padding: const EdgeInsets.all(4),
//                             decoration: const BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(Icons.close, color: Colors.white, size: 16),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
                
//                 buildField('Name', 'Enter your full name', name,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Name is required';
//                   }
//                   if (value.length < 3) {
//                     return 'Name must be at least 3 characters';
//                   }
//                   return null;
//                 }),
                
//                 buildField('Email ID', 'Enter email address', email, 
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
                
//                 buildField('Mobile No.', 'Enter mobile number', mobile,
//                     type: TextInputType.phone,
//                     maxLength: 10,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Mobile number is required';
//                   }
//                   if (value.length != 10) {
//                     return 'Mobile number must be 10 digits';
//                   }
//                   if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
//                     return 'Enter only digits (0-9)';
//                   }
//                   return null;
//                 },
//                 isMobileField: true), // Added country code picker to this field
                
//                 buildField('Street 1', 'Enter address line 1', street1,
//                     validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Address line 1 is required';
//                   }
//                   return null;
//                 }),
                
//                 buildField('Street 2', 'Enter address line 2 (optional)', street2, required: false),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('ID Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildIdTypeDropdown(),
//                 const SizedBox(height: 16),
                
//                 Obx(() => idType.value.isNotEmpty
//                     ? buildField('${idTypeOptions.firstWhere((e) => e.key == idType.value).label} Number', 
//                         'Enter ${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number', 
//                         idNumber,
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return '${idTypeOptions.firstWhere((e) => e.key == idType.value).label} number is required';
//                           }
//                           if (idType.value == 'aadhaar') {
//                             if (!RegExp(r'^[2-9]{1}[0-9]{3}[0-9]{4}[0-9]{4}$').hasMatch(value)) {
//                               return 'Aadhaar must be 12 digits and not start with 0 or 1';
//                             }
//                           }
//                           if (idType.value == 'pan' && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value)) {
//                             return 'Enter valid PAN (e.g. ABCDE1234F)';
//                           }
//                           if (idType.value == 'voter' && value.length < 8) {
//                             return 'Voter ID must be at least 8 characters';
//                           }
//                           return null;
//                         })
//                     : const SizedBox()),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('Country', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildCountryDropdown(),
//                 const SizedBox(height: 16),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('State', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildStateDropdown(),
//                 const SizedBox(height: 16),
                
//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text('City', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                 ),
//                 const SizedBox(height: 6),
//                 _buildCityDropdown(),
//                 const SizedBox(height: 16),
                
//                 const SizedBox(height: 24),
//                 Obx(() => isLoading.value
//                     ? const Center(child: CircularProgressIndicator())
//                     : Row(
//                         children: [
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () => Get.back(),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.grey.shade600,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20)),
//                               ),
//                               child: const Text('Cancel', 
//                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: _submitForm,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.black,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20)),
//                               ),
//                               child: const Text('Submit', 
//                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                             ),
//                           ),
//                         ],
//                       ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
