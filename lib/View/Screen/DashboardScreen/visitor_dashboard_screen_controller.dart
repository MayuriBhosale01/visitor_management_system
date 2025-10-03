// import 'package:flutter/material.dart'; ---------------------------------------------21/08/2025-----------------
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/pre_approve_entry_model.dart';
// import 'package:visitor_management_system/Services/pre_approve_entry_service.dart';

// class VisitorDashboardScreenController extends GetxController {
//   final formkey = GlobalKey<FormState>();

//   // Text controllers
//   final name = TextEditingController();
//   final mobile = TextEditingController();
//   final email = TextEditingController();
//   final number_of_persons = TextEditingController();
//   final vehicle_number = TextEditingController();
//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final personToMeet = TextEditingController();
//   final natureOfVisit = TextEditingController();
//   final roomAssigned = TextEditingController();
//   final organization = TextEditingController();

//   // Dropdown controllers
//   final RxList<LocationOption> countries = <LocationOption>[].obs;
//   final RxList<LocationOption> states = <LocationOption>[].obs;
//   final RxList<LocationOption> cities = <LocationOption>[].obs;
  
//   final Rxn<LocationOption> selectedCountry = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedState = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedCity = Rxn<LocationOption>();
  
//   RxString visitType = 'Select Visit Type'.obs;
//   RxBool is_alumni = false.obs;
//   RxnString photoPath = RxnString();
//   final isLoading = false.obs;
//   String countryCode = '+91'; // Default country code

//   @override
//   void onInit() {
//     super.onInit();
//     loadCountries();
//   }

//   Future<void> loadCountries() async {
//     try {
//       isLoading.value = true;
//       final countryList = await PreApproveEntryService.getCountries();
//       countries.assignAll(countryList);   
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load countries: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> loadStates(int countryId) async {
//     try {
//       isLoading.value = true;
//       final stateList = await PreApproveEntryService.getStates(countryId);
//       states.assignAll(stateList);
//       selectedState.value = null;
//       selectedCity.value = null;
//       cities.clear();
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load states: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> loadCities(int stateId) async {
//     try {
//       isLoading.value = true;
//       final cityList = await PreApproveEntryService.getCities(stateId);
//       cities.assignAll(cityList);
//       selectedCity.value = null;
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load cities: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   @override
//   void onClose() {
//     name.dispose();
//     mobile.dispose();
//     email.dispose();
//     number_of_persons.dispose();
//     vehicle_number.dispose();
//     street1.dispose();
//     street2.dispose();
//     personToMeet.dispose();
//     natureOfVisit.dispose();
//     roomAssigned.dispose();
//     organization.dispose();
//     super.onClose();
//   }
// }



















// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class VisitorDashboardScreenController extends GetxController {
//   final formkey = GlobalKey<FormState>();

//   final name = TextEditingController();
//   final mobile = TextEditingController();
//   final email = TextEditingController();

//   final number_of_persons = TextEditingController();
//   final vehicle_number = TextEditingController();

//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final city_id = TextEditingController();
//   final state_id = TextEditingController();
//   final country_id = TextEditingController();
//   final idNumber = TextEditingController();
//   final organization = TextEditingController();

//   final personToMeet = TextEditingController();
//   final natureOfVisit = TextEditingController();
//   final roomAssigned = TextEditingController();
//   final visitorPassNumber = TextEditingController(); // for auto-filled pass

//   RxnString photoPath = RxnString();
//   RxString idType = 'Select ID Type'.obs;
//   RxString visitType = 'Select Visit Type'.obs;   //new added
//   RxBool is_alumni = false.obs;

//   @override
//   void onClose() {
//     for (final c in [
//       name,
//       mobile,
//       email,
//       number_of_persons,
//       vehicle_number,
//       street1,
//       street2,
//       city_id,
//       state_id,
//       country_id,
//       idNumber,
//       organization,
//       personToMeet,
//       natureOfVisit,
//       roomAssigned,
//       visitorPassNumber,
//     ]) {
//       c.dispose();
//     }
//     super.onClose();
//   }
// }









// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/pre_approve_entry_model.dart';
// import 'package:visitor_management_system/Services/pre_approve_entry_service.dart';

// class VisitorDashboardScreenController extends GetxController {
//   final formkey = GlobalKey<FormState>();

//   // Text controllers
//   final name = TextEditingController();
//   final mobile = TextEditingController();
//   final email = TextEditingController();
//   final number_of_persons = TextEditingController();
//   final vehicle_number = TextEditingController();
//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final personToMeet = TextEditingController();
//   final natureOfVisit = TextEditingController();
//   final roomAssigned = TextEditingController();
//   final organization = TextEditingController();

//   // Dropdown controllers
//   final RxList<LocationOption> countries = <LocationOption>[].obs;
//   final RxList<LocationOption> states = <LocationOption>[].obs;
//   final RxList<LocationOption> cities = <LocationOption>[].obs;
  
//   final Rxn<LocationOption> selectedCountry = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedState = Rxn<LocationOption>();
//   final Rxn<LocationOption> selectedCity = Rxn<LocationOption>();
  
//   final RxString visitType = 'Select Visit Type'.obs;
//   final RxnString photoPath = RxnString();
//   final isLoading = false.obs;
//   final RxBool is_alumni = false.obs;
//   String countryCode = '+91'; // Default country code

//   @override
//   void onInit() {
//     super.onInit();
//     loadCountries();
//   }

//   Future<void> loadCountries() async {
//     try {
//       isLoading.value = true;
//       final countryList = await PreApproveEntryService.getCountries();
//       countries.assignAll(countryList);
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load countries: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> loadStates(int countryId) async {
//     try {
//       isLoading.value = true;
//       final stateList = await PreApproveEntryService.getStates(countryId);
//       states.assignAll(stateList);
//       selectedState.value = null;
//       selectedCity.value = null;
//       cities.clear();
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load states: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> loadCities(int stateId) async {
//     try {
//       isLoading.value = true;
//       final cityList = await PreApproveEntryService.getCities(stateId);
//       cities.assignAll(cityList);
//       selectedCity.value = null;
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load cities: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   @override
//   void onClose() {
//     name.dispose();
//     mobile.dispose();
//     email.dispose();
//     number_of_persons.dispose();
//     vehicle_number.dispose();
//     street1.dispose();
//     street2.dispose();
//     personToMeet.dispose();
//     natureOfVisit.dispose();
//     roomAssigned.dispose();
//     organization.dispose();
//     super.onClose();
//   }
// }











// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class VisitorEntryScreenController extends GetxController {
//   final formkey = GlobalKey<FormState>();

//   final name = TextEditingController();
//   final mobile = TextEditingController();
//   final email = TextEditingController();

//   final number_of_persons = TextEditingController();
//   final vehicle_number = TextEditingController();

//   final street1 = TextEditingController();
//   final street2 = TextEditingController();
//   final city_id = TextEditingController();
//   final state_id = TextEditingController();
//   final country_id = TextEditingController();
//   final idNumber = TextEditingController();
//   final organization = TextEditingController();

//   final personToMeet = TextEditingController();
//   final natureOfVisit = TextEditingController();
//   final roomAssigned = TextEditingController();
//   final visitorPassNumber = TextEditingController(); // for auto-filled pass

//   RxnString photoPath = RxnString();
//   RxString idType = 'Select ID Type'.obs;

//   RxBool is_alumni = false.obs;

//   @override
//   void onClose() {
//     for (final c in [
//       name,
//       mobile,
//       email,
//       number_of_persons,
//       vehicle_number,
//       street1,
//       street2,
//       city_id,
//       state_id,
//       country_id,
//       idNumber,
//       organization,
//       personToMeet,
//       natureOfVisit,
//       roomAssigned,
//       visitorPassNumber,
//     ]) {
//       c.dispose();
//     }
//     super.onClose();
//   }
// }

