import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';
import 'package:visitor_management_system/Services/emp_pending_approval_service.dart';

class EmpPendingApprovalScreen extends StatefulWidget {
  const EmpPendingApprovalScreen({super.key});

  @override
  State<EmpPendingApprovalScreen> createState() => _EmpPendingApprovalScreenState();
}

class _EmpPendingApprovalScreenState extends State<EmpPendingApprovalScreen> {
  final EmpPendingApprovalService _service = EmpPendingApprovalService();
  late Future<List<VisitorEntry>> _pendingApprovalsFuture;
  final Color primaryColor = const Color(0xFF006E80);
  final _isLoadingDetails = false.obs;
  final _isProcessing = false.obs;
  final _isPrinting = false.obs;

  @override
  void initState() {
    super.initState();
    debugPrint('EmpPendingApprovalScreen initialized');
    _refreshData();
  }

  void _refreshData() {
    debugPrint('Refreshing pending approvals data...');
    setState(() {
      _pendingApprovalsFuture = _service.fetchPendingApprovals();
      _pendingApprovalsFuture.then((entries) {
        debugPrint('Fetched ${entries.length} pending approvals');
        entries.forEach((entry) {
          debugPrint('Entry ID: ${entry.visitorEntryId}, Name: ${entry.visitorName}, Status: ${entry.status}');
        });
      }).catchError((error) {
        debugPrint('Error fetching pending approvals: $error');
      });
    });
  }

  void _showErrorSnackbar(String message) {
    debugPrint('Showing error snackbar: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    debugPrint('Showing success snackbar: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building EmpPendingApprovalScreen UI');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Approvals'),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              debugPrint('Manual refresh triggered');
              _refreshData();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<VisitorEntry>>(
        future: _pendingApprovalsFuture,
        builder: (context, snapshot) {
          debugPrint('FutureBuilder state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            debugPrint('Showing loading indicator');
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            debugPrint('Error in FutureBuilder: ${snapshot.error}');
            return _buildErrorWidget(snapshot.error.toString());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            debugPrint('No pending approvals data available');
            return _buildEmptyWidget();
          }
          
          return RefreshIndicator(
            onRefresh: () async {
              debugPrint('Pull-to-refresh triggered');
              _refreshData();
            },
            child: Obx(() => Stack(
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final entry = snapshot.data![index];
                    debugPrint('Building card for entry ${entry.visitorEntryId} at index $index');
                    return GestureDetector(
                      onTap: () {
                        debugPrint('Tapped on entry ${entry.visitorEntryId}');
                        _showVisitorDetails(entry.visitorEntryId);
                      },
                      child: _buildVisitorCard(entry),
                    );
                  },
                ),
                if (_isLoadingDetails.value || _isProcessing.value || _isPrinting.value)
                  const Center(child: CircularProgressIndicator()),
              ],
            )),
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    debugPrint('Building error widget with message: $error');
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Error loading data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              debugPrint('Error widget retry button pressed');
              _refreshData();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    debugPrint('Building empty state widget');
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No pending approvals found',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorCard(VisitorEntry entry) {
    debugPrint('Building card widget for visitor: ${entry.visitorName} (ID: ${entry.visitorEntryId})');
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.visitorName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.phone, 'Mobile: ${entry.mobile}'),
            if (entry.email.isNotEmpty)
              _buildInfoRow(Icons.email, 'Email: ${entry.email}'),
            if (entry.natureOfWork.isNotEmpty)
              _buildInfoRow(Icons.work, 'Purpose: ${entry.natureOfWork}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Future<void> _showVisitorDetails(int visitorEntryId) async {
    debugPrint('Showing details for visitor entry ID: $visitorEntryId');
    _isLoadingDetails.value = true;
    
    final result = await _service.fetchVisitorDetails(visitorEntryId);
    debugPrint('Visitor details response: ${result.toString()}');
    
    if (!mounted) {
      debugPrint('Widget not mounted, aborting details display');
      return;
    }
    
    _isLoadingDetails.value = false;

    if (result['success'] == true) {
      debugPrint('Successfully fetched visitor details, showing dialog');
      _showDetailsDialog(result['data'], visitorEntryId);
    } else {
      debugPrint('Failed to fetch visitor details: ${result['message']}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to load details'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDetailsDialog(Map<String, dynamic> entryData, int visitorEntryId) {
    debugPrint('Building details dialog with data: ${entryData.toString()}');
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      entryData['visitor_name'] ?? 'Visitor Details',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      // IconButton(
                      //   icon: const Icon(Icons.print),
                      //   onPressed: () {
                      //     debugPrint('Print button pressed for visitor $visitorEntryId');
                      //     _printVisitorPass(visitorEntryId);
                      //   },
                      // ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          debugPrint('Details dialog closed');
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(),
              if (entryData['photo']?.isNotEmpty ?? false)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      '${AppConstants.baseUrl}${entryData['photo']}',
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint('Error loading visitor photo: $error');
                        return const Icon(Icons.person, size: 150);
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              _buildSimplifiedDetailRows(entryData),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      debugPrint('Reject button pressed for visitor $visitorEntryId');
                      _processApproval(visitorEntryId, false);
                    },
                    child: const Text('Reject'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      debugPrint('Approve button pressed for visitor $visitorEntryId');
                      _processApproval(visitorEntryId, true);
                    },
                    child: const Text('Approve'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimplifiedDetailRows(Map<String, dynamic> data) {
    debugPrint('Building simplified details rows with data keys: ${data.keys.join(', ')}');
    
    final fields = [
      {'key': 'visitor_name', 'label': 'Name'},
      {'key': 'mobile', 'label': 'Mobile'},
      {'key': 'email', 'label': 'Email'},
      {'key': 'no_of_person', 'label': 'No. of Persons'},
      {'key': 'city', 'label': 'City'},
      {'key': 'nature_of_work', 'label': 'Purpose'},
    ];

    return Column(
      children: fields.map((field) {
        final value = data[field['key']]?.toString() ?? 'N/A';
        debugPrint('Detail row: ${field['label']} = $value');
        
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  '${field['label']}:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value.isEmpty ? 'N/A' : value,
                  softWrap: true,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _processApproval(int visitorEntryId, bool isApproved) async {
    debugPrint('[_processApproval] Starting ${isApproved ? 'approval' : 'rejection'} process for visitor $visitorEntryId');
    _isProcessing.value = true;
    
    try {
      final Map<String, dynamic> result;
      
      if (isApproved) {
        debugPrint('[_processApproval] Calling approve API...');
        result = await _service.approveVisitor(visitorEntryId);
      } else {
        debugPrint('[_processApproval] Calling reject API...');
        result = await _service.rejectVisitor(visitorEntryId);
      }

      debugPrint('[_processApproval] API response: $result');

      if (result['success'] == true) {
        debugPrint('[_processApproval] Operation successful, showing success message');
        _showSuccessSnackbar(result['message'] ?? 'Operation completed successfully');
        
        // Close the details dialog if open
        if (Navigator.canPop(context)) {
          debugPrint('[_processApproval] Closing details dialog');
          Navigator.pop(context);
        }
        
        // Refresh the data
        debugPrint('[_processApproval] Refreshing data...');
        _refreshData();
      } else {
        debugPrint('[_processApproval] Operation failed: ${result['message']}');
        
        // Show specific error messages based on status
        final status = result['status'] ?? 'FAILED';
        final message = result['message'] ?? 'Operation failed';
        
        if (status == 'FAILED') {
          _showErrorSnackbar(message);
        } else if (status == 'ERROR') {
          _showErrorSnackbar('Error: $message');
        } else {
          _showErrorSnackbar(message);
        }
      }
    } catch (e) {
      debugPrint('[_processApproval] Exception occurred: $e');
      debugPrint('[_processApproval] Stack trace: ${e is Error ? e.stackTrace : ''}');
      _showErrorSnackbar('An unexpected error occurred: ${e.toString()}');
    } finally {
      _isProcessing.value = false;
      debugPrint('[_processApproval] Processing complete');
    }
  }
  
  Future<void> _printVisitorPass(int visitorEntryId) async {
  debugPrint('Starting print process for visitor $visitorEntryId');
  _isPrinting.value = true;
  
  try {
    final result = await _service.printVisitorPass(visitorEntryId);
    
    if (!mounted) return;
    
    if (result['success'] == true) {
      final String pdfBase64 = result['pdfBase64'];
      final String visitNo = result['visitNo'] ?? 'visitor_pass';
      
      // Decode base64 and save to file
      final bytes = base64.decode(pdfBase64);
      
      // Get temporary directory
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$visitNo.pdf');
      
      // Write to file
      await file.writeAsBytes(bytes);
      
      debugPrint('PDF saved to: ${file.path}');
      
      // Share the file
      await Share.shareXFiles([XFile(file.path)], text: 'Visitor Pass: $visitNo');
      
      _showSuccessSnackbar('Visitor pass printed successfully');
    } else {
      debugPrint('Print failed: ${result['message']}');
      _showErrorSnackbar(result['message'] ?? 'Failed to print visitor pass');
    }
  } catch (e) {
    debugPrint('Error in _printVisitorPass: $e');
    _showErrorSnackbar('Error printing visitor pass: ${e.toString()}');
  } finally {
    _isPrinting.value = false;
  }
}
}













// // All data properly fetching whenever data is Created,working approve/reject button added (23/08/2025)
//   import 'package:flutter/material.dart';
//   import 'package:get/get.dart';
//   import 'package:visitor_management_system/Controller/app_constants.dart';
//   import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';
//   import 'package:visitor_management_system/Services/emp_pending_approval_service.dart';

//   class EmpPendingApprovalScreen extends StatefulWidget {
//     const EmpPendingApprovalScreen({super.key});

//     @override
//     State<EmpPendingApprovalScreen> createState() => _EmpPendingApprovalScreenState();
//   }

//   class _EmpPendingApprovalScreenState extends State<EmpPendingApprovalScreen> {
//     final EmpPendingApprovalService _service = EmpPendingApprovalService();
//     late Future<List<VisitorEntry>> _pendingApprovalsFuture;
//     final Color primaryColor = const Color(0xFF006E80);
//     final _isLoadingDetails = false.obs;
//     final _isProcessing = false.obs;

//     @override
//     void initState() {
//       super.initState();
//       debugPrint('EmpPendingApprovalScreen initialized');
//       _refreshData();
//     }

//     void _refreshData() {
//       debugPrint('Refreshing pending approvals data...');
//       setState(() {
//         _pendingApprovalsFuture = _service.fetchPendingApprovals();
//         _pendingApprovalsFuture.then((entries) {
//           debugPrint('Fetched ${entries.length} pending approvals');
//           entries.forEach((entry) {
//             debugPrint('Entry ID: ${entry.visitorEntryId}, Name: ${entry.visitorName}, Status: ${entry.status}');
//           });
//         }).catchError((error) {
//           debugPrint('Error fetching pending approvals: $error');
//         });
//       });
//     }

//     void _showErrorSnackbar(String message) {
//       debugPrint('Showing error snackbar: $message');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }

//     void _showSuccessSnackbar(String message) {
//       debugPrint('Showing success snackbar: $message');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.green,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }

//     @override
//     Widget build(BuildContext context) {
//       debugPrint('Building EmpPendingApprovalScreen UI');
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Pending Approvals'),
//           centerTitle: true,
//           backgroundColor: primaryColor,
//           elevation: 0,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: () {
//                 debugPrint('Manual refresh triggered');
//                 _refreshData();
//               },
//             ),
//           ],
//         ),
//         body: FutureBuilder<List<VisitorEntry>>(
//           future: _pendingApprovalsFuture,
//           builder: (context, snapshot) {
//             debugPrint('FutureBuilder state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
            
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               debugPrint('Showing loading indicator');
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               debugPrint('Error in FutureBuilder: ${snapshot.error}');
//               return _buildErrorWidget(snapshot.error.toString());
//             } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//               debugPrint('No pending approvals data available');
//               return _buildEmptyWidget();
//             }
            
//             return RefreshIndicator(
//               onRefresh: () async {
//                 debugPrint('Pull-to-refresh triggered');
//                 _refreshData();
//               },
//               child: Obx(() => Stack(
//                 children: [
//                   ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: snapshot.data!.length,
//                     itemBuilder: (context, index) {
//                       final entry = snapshot.data![index];
//                       debugPrint('Building card for entry ${entry.visitorEntryId} at index $index');
//                       return GestureDetector(
//                         onTap: () {
//                           debugPrint('Tapped on entry ${entry.visitorEntryId}');
//                           _showVisitorDetails(entry.visitorEntryId);
//                         },
//                         child: _buildVisitorCard(entry),
//                       );
//                     },
//                   ),
//                   if (_isLoadingDetails.value || _isProcessing.value)
//                     const Center(child: CircularProgressIndicator()),
//                 ],
//               )),
//             );
//           },
//         ),
//       );
//     }

//     Widget _buildErrorWidget(String error) {
//       debugPrint('Building error widget with message: $error');
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red, size: 48),
//             const SizedBox(height: 16),
//             const Text(
//               'Error loading data',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 error,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.grey),
//               ),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 debugPrint('Error widget retry button pressed');
//                 _refreshData();
//               },
//               child: const Text('Try Again'),
//             ),
//           ],
//         ),
//       );
//     }

//     Widget _buildEmptyWidget() {
//       debugPrint('Building empty state widget');
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.assignment_turned_in, size: 48, color: Colors.grey),
//             SizedBox(height: 16),
//             Text(
//               'No pending approvals found',
//               style: TextStyle(fontSize: 16, color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }

//     Widget _buildVisitorCard(VisitorEntry entry) {
//       debugPrint('Building card widget for visitor: ${entry.visitorName} (ID: ${entry.visitorEntryId})');
//       return Card(
//         margin: const EdgeInsets.only(bottom: 16),
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 entry.visitorName,
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               _buildInfoRow(Icons.phone, 'Mobile: ${entry.mobile}'),
//               if (entry.email.isNotEmpty)
//                 _buildInfoRow(Icons.email, 'Email: ${entry.email}'),
//               if (entry.natureOfWork.isNotEmpty)
//                 _buildInfoRow(Icons.work, 'Purpose: ${entry.natureOfWork}'),
//             ],
//           ),
//         ),
//       );
//     }

//     Widget _buildInfoRow(IconData icon, String text) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         child: Row(
//           children: [
//             Icon(icon, size: 16, color: Colors.grey),
//             const SizedBox(width: 8),
//             Expanded(child: Text(text)),
//           ],
//         ),
//       );
//     }

//     Future<void> _showVisitorDetails(int visitorEntryId) async {
//       debugPrint('Showing details for visitor entry ID: $visitorEntryId');
//       _isLoadingDetails.value = true;
      
//       final result = await _service.fetchVisitorDetails(visitorEntryId);
//       debugPrint('Visitor details response: ${result.toString()}');
      
//       if (!mounted) {
//         debugPrint('Widget not mounted, aborting details display');
//         return;
//       }
      
//       _isLoadingDetails.value = false;

//       if (result['success'] == true) {
//         debugPrint('Successfully fetched visitor details, showing dialog');
//         _showDetailsDialog(result['data'], visitorEntryId);
//       } else {
//         debugPrint('Failed to fetch visitor details: ${result['message']}');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'Failed to load details'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }

//     void _showDetailsDialog(Map<String, dynamic> entryData, int visitorEntryId) {
//       debugPrint('Building details dialog with data: ${entryData.toString()}');
      
//       showDialog(
//         context: context,
//         builder: (context) => Dialog(
//           insetPadding: const EdgeInsets.all(16),
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       entryData['visitor_name'] ?? 'Visitor Details',
//                       style: const TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.close),
//                       onPressed: () {
//                         debugPrint('Details dialog closed');
//                         Navigator.pop(context);
//                       },
//                     ),
//                   ],
//                 ),
//                 const Divider(),
//                 if (entryData['photo']?.isNotEmpty ?? false)
//                   Center(
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         '${AppConstants.baseUrl}${entryData['photo']}',
//                         height: 150,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) {
//                           debugPrint('Error loading visitor photo: $error');
//                           return const Icon(Icons.person, size: 150);
//                         },
//                       ),
//                     ),
//                   ),
//                 const SizedBox(height: 16),
//                 _buildSimplifiedDetailRows(entryData),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.orange,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                       onPressed: () {
//                         debugPrint('Reject button pressed for visitor $visitorEntryId');
//                         _processApproval(visitorEntryId, false);
//                       },
//                       child: const Text('Reject'),
//                     ),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                       onPressed: () {
//                         debugPrint('Approve button pressed for visitor $visitorEntryId');
//                         _processApproval(visitorEntryId, true);
//                       },
//                       child: const Text('Approve'),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }

//     Widget _buildSimplifiedDetailRows(Map<String, dynamic> data) {
//       debugPrint('Building simplified details rows with data keys: ${data.keys.join(', ')}');
      
//       final fields = [
//         {'key': 'visitor_name', 'label': 'Name'},
//         {'key': 'mobile', 'label': 'Mobile'},
//         {'key': 'email', 'label': 'Email'},
//         {'key': 'no_of_person', 'label': 'No. of Persons'},
//         {'key': 'city', 'label': 'City'},
//         {'key': 'nature_of_work', 'label': 'Purpose'},
//       ];

//       return Column(
//         children: fields.map((field) {
//           final value = data[field['key']]?.toString() ?? 'N/A';
//           debugPrint('Detail row: ${field['label']} = $value');
          
//           return Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(
//                   width: 120,
//                   child: Text(
//                     '${field['label']}:',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     value.isEmpty ? 'N/A' : value,
//                     softWrap: true,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//       );
//     }
  
//   Future<void> _processApproval(int visitorEntryId, bool isApproved) async {
//   debugPrint('[_processApproval] Starting ${isApproved ? 'approval' : 'rejection'} process for visitor $visitorEntryId');
//   _isProcessing.value = true;
  
//   try {
//     final Map<String, dynamic> result;
    
//     if (isApproved) {
//       debugPrint('[_processApproval] Calling approve API...');
//       result = await _service.approveVisitor(visitorEntryId);
//     } else {
//       debugPrint('[_processApproval] Calling reject API...');
//       result = await _service.rejectVisitor(visitorEntryId);
//     }

//     debugPrint('[_processApproval] API response: $result');

//     if (result['success'] == true) {
//       debugPrint('[_processApproval] Operation successful, showing success message');
//       _showSuccessSnackbar(result['message'] ?? 'Operation completed successfully');
      
//       // Close the details dialog if open
//       if (Navigator.canPop(context)) {
//         debugPrint('[_processApproval] Closing details dialog');
//         Navigator.pop(context);
//       }
      
//       // Refresh the data
//       debugPrint('[_processApproval] Refreshing data...');
//       _refreshData();
//     } else {
//       debugPrint('[_processApproval] Operation failed: ${result['message']}');
      
//       // Show specific error messages based on status
//       final status = result['status'] ?? 'FAILED';
//       final message = result['message'] ?? 'Operation failed';
      
//       if (status == 'FAILED') {
//         _showErrorSnackbar(message);
//       } else if (status == 'ERROR') {
//         _showErrorSnackbar('Error: $message');
//       } else {
//         _showErrorSnackbar(message);
//       }
//     }
//   } catch (e) {
//     debugPrint('[_processApproval] Exception occurred: $e');
//     debugPrint('[_processApproval] Stack trace: ${e is Error ? e.stackTrace : ''}');
//     _showErrorSnackbar('An unexpected error occurred: ${e.toString()}');
//   } finally {
//     _isProcessing.value = false;
//     debugPrint('[_processApproval] Processing complete');
//   }
//  }
// }


















//     // // All data properly fetching whenever data is Created,working approve/reject button added
//   import 'package:flutter/material.dart';
//   import 'package:get/get.dart';
//   import 'package:visitor_management_system/Controller/app_constants.dart';
//   import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';
//   import 'package:visitor_management_system/Services/emp_pending_approval_service.dart';

//   class EmpPendingApprovalScreen extends StatefulWidget {
//     const EmpPendingApprovalScreen({super.key});

//     @override
//     State<EmpPendingApprovalScreen> createState() => _EmpPendingApprovalScreenState();
//   }

//   class _EmpPendingApprovalScreenState extends State<EmpPendingApprovalScreen> {
//     final EmpPendingApprovalService _service = EmpPendingApprovalService();
//     late Future<List<VisitorEntry>> _pendingApprovalsFuture;
//     final Color primaryColor = const Color(0xFF006E80);
//     final _isLoadingDetails = false.obs;
//     final _isProcessing = false.obs;

//     @override
//     void initState() {
//       super.initState();
//       debugPrint('EmpPendingApprovalScreen initialized');
//       _refreshData();
//     }

//     void _refreshData() {
//       debugPrint('Refreshing pending approvals data...');
//       setState(() {
//         _pendingApprovalsFuture = _service.fetchPendingApprovals();
//         _pendingApprovalsFuture.then((entries) {
//           debugPrint('Fetched ${entries.length} pending approvals');
//           entries.forEach((entry) {
//             debugPrint('Entry ID: ${entry.visitorEntryId}, Name: ${entry.visitorName}, Status: ${entry.status}');
//           });
//         }).catchError((error) {
//           debugPrint('Error fetching pending approvals: $error');
//         });
//       });
//     }

//     void _showErrorSnackbar(String message) {
//       debugPrint('Showing error snackbar: $message');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }

//     void _showSuccessSnackbar(String message) {
//       debugPrint('Showing success snackbar: $message');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.green,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }

//     @override
//     Widget build(BuildContext context) {
//       debugPrint('Building EmpPendingApprovalScreen UI');
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Pending Approvals'),
//           centerTitle: true,
//           backgroundColor: primaryColor,
//           elevation: 0,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: () {
//                 debugPrint('Manual refresh triggered');
//                 _refreshData();
//               },
//             ),
//           ],
//         ),
//         body: FutureBuilder<List<VisitorEntry>>(
//           future: _pendingApprovalsFuture,
//           builder: (context, snapshot) {
//             debugPrint('FutureBuilder state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
            
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               debugPrint('Showing loading indicator');
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               debugPrint('Error in FutureBuilder: ${snapshot.error}');
//               return _buildErrorWidget(snapshot.error.toString());
//             } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//               debugPrint('No pending approvals data available');
//               return _buildEmptyWidget();
//             }
            
//             return RefreshIndicator(
//               onRefresh: () async {
//                 debugPrint('Pull-to-refresh triggered');
//                 _refreshData();
//               },
//               child: Obx(() => Stack(
//                 children: [
//                   ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: snapshot.data!.length,
//                     itemBuilder: (context, index) {
//                       final entry = snapshot.data![index];
//                       debugPrint('Building card for entry ${entry.visitorEntryId} at index $index');
//                       return GestureDetector(
//                         onTap: () {
//                           debugPrint('Tapped on entry ${entry.visitorEntryId}');
//                           _showVisitorDetails(entry.visitorEntryId);
//                         },
//                         child: _buildVisitorCard(entry),
//                       );
//                     },
//                   ),
//                   if (_isLoadingDetails.value || _isProcessing.value)
//                     const Center(child: CircularProgressIndicator()),
//                 ],
//               )),
//             );
//           },
//         ),
//       );
//     }

//     Widget _buildErrorWidget(String error) {
//       debugPrint('Building error widget with message: $error');
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red, size: 48),
//             const SizedBox(height: 16),
//             const Text(
//               'Error loading data',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 error,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.grey),
//               ),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 debugPrint('Error widget retry button pressed');
//                 _refreshData();
//               },
//               child: const Text('Try Again'),
//             ),
//           ],
//         ),
//       );
//     }

//     Widget _buildEmptyWidget() {
//       debugPrint('Building empty state widget');
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.assignment_turned_in, size: 48, color: Colors.grey),
//             SizedBox(height: 16),
//             Text(
//               'No pending approvals found',
//               style: TextStyle(fontSize: 16, color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }

//     Widget _buildVisitorCard(VisitorEntry entry) {
//       debugPrint('Building card widget for visitor: ${entry.visitorName} (ID: ${entry.visitorEntryId})');
//       return Card(
//         margin: const EdgeInsets.only(bottom: 16),
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 entry.visitorName,
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               _buildInfoRow(Icons.phone, 'Mobile: ${entry.mobile}'),
//               if (entry.email.isNotEmpty)
//                 _buildInfoRow(Icons.email, 'Email: ${entry.email}'),
//               if (entry.natureOfWork.isNotEmpty)
//                 _buildInfoRow(Icons.work, 'Purpose: ${entry.natureOfWork}'),
//             ],
//           ),
//         ),
//       );
//     }

//     Widget _buildInfoRow(IconData icon, String text) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         child: Row(
//           children: [
//             Icon(icon, size: 16, color: Colors.grey),
//             const SizedBox(width: 8),
//             Expanded(child: Text(text)),
//           ],
//         ),
//       );
//     }

//     Future<void> _showVisitorDetails(int visitorEntryId) async {
//       debugPrint('Showing details for visitor entry ID: $visitorEntryId');
//       _isLoadingDetails.value = true;
      
//       final result = await _service.fetchVisitorDetails(visitorEntryId);
//       debugPrint('Visitor details response: ${result.toString()}');
      
//       if (!mounted) {
//         debugPrint('Widget not mounted, aborting details display');
//         return;
//       }
      
//       _isLoadingDetails.value = false;

//       if (result['success'] == true) {
//         debugPrint('Successfully fetched visitor details, showing dialog');
//         _showDetailsDialog(result['data'], visitorEntryId);
//       } else {
//         debugPrint('Failed to fetch visitor details: ${result['message']}');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'Failed to load details'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }

//     void _showDetailsDialog(Map<String, dynamic> entryData, int visitorEntryId) {
//       debugPrint('Building details dialog with data: ${entryData.toString()}');
      
//       showDialog(
//         context: context,
//         builder: (context) => Dialog(
//           insetPadding: const EdgeInsets.all(16),
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       entryData['visitor_name'] ?? 'Visitor Details',
//                       style: const TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.close),
//                       onPressed: () {
//                         debugPrint('Details dialog closed');
//                         Navigator.pop(context);
//                       },
//                     ),
//                   ],
//                 ),
//                 const Divider(),
//                 if (entryData['photo']?.isNotEmpty ?? false)
//                   Center(
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         '${AppConstants.baseUrl}${entryData['photo']}',
//                         height: 150,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) {
//                           debugPrint('Error loading visitor photo: $error');
//                           return const Icon(Icons.person, size: 150);
//                         },
//                       ),
//                     ),
//                   ),
//                 const SizedBox(height: 16),
//                 _buildSimplifiedDetailRows(entryData),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.orange,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                       onPressed: () {
//                         debugPrint('Reject button pressed for visitor $visitorEntryId');
//                         _processApproval(visitorEntryId, false);
//                       },
//                       child: const Text('Reject'),
//                     ),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                       onPressed: () {
//                         debugPrint('Approve button pressed for visitor $visitorEntryId');
//                         _processApproval(visitorEntryId, true);
//                       },
//                       child: const Text('Approve'),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }

//     Widget _buildSimplifiedDetailRows(Map<String, dynamic> data) {
//       debugPrint('Building simplified details rows with data keys: ${data.keys.join(', ')}');
      
//       final fields = [
//         {'key': 'visitor_name', 'label': 'Name'},
//         {'key': 'mobile', 'label': 'Mobile'},
//         {'key': 'email', 'label': 'Email'},
//         {'key': 'no_of_person', 'label': 'No. of Persons'},
//         {'key': 'city', 'label': 'City'},
//         {'key': 'nature_of_work', 'label': 'Purpose'},
//       ];

//       return Column(
//         children: fields.map((field) {
//           final value = data[field['key']]?.toString() ?? 'N/A';
//           debugPrint('Detail row: ${field['label']} = $value');
          
//           return Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(
//                   width: 120,
//                   child: Text(
//                     '${field['label']}:',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     value.isEmpty ? 'N/A' : value,
//                     softWrap: true,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//       );
//     }
  
//   Future<void> _processApproval(int visitorEntryId, bool isApproved) async {
//   debugPrint('[_processApproval] Starting ${isApproved ? 'approval' : 'rejection'} process for visitor $visitorEntryId');
//   _isProcessing.value = true;
  
//   try {
//     final Map<String, dynamic> result;
    
//     if (isApproved) {
//       debugPrint('[_processApproval] Calling approve API...');
//       result = await _service.approveVisitor(visitorEntryId);
//     } else {
//       debugPrint('[_processApproval] Calling reject API...');
//       result = await _service.rejectVisitor(visitorEntryId);
//     }

//     debugPrint('[_processApproval] API response: $result');

//     if (result['success'] == true) {
//       debugPrint('[_processApproval] Operation successful, showing success message');
//       _showSuccessSnackbar(result['message'] ?? 'Operation completed successfully');
      
//       // Close the details dialog if open
//       if (Navigator.canPop(context)) {
//         debugPrint('[_processApproval] Closing details dialog');
//         Navigator.pop(context);
//       }
      
//       // Refresh the data
//       debugPrint('[_processApproval] Refreshing data...');
//       _refreshData();
//     } else {
//       debugPrint('[_processApproval] Operation failed: ${result['message']}');
      
//       // Show specific error messages based on status
//       final status = result['status'] ?? 'FAILED';
//       final message = result['message'] ?? 'Operation failed';
      
//       if (status == 'FAILED') {
//         _showErrorSnackbar(message);
//       } else if (status == 'ERROR') {
//         _showErrorSnackbar('Error: $message');
//       } else {
//         _showErrorSnackbar(message);
//       }
//     }
//   } catch (e) {
//     debugPrint('[_processApproval] Exception occurred: $e');
//     debugPrint('[_processApproval] Stack trace: ${e is Error ? e.stackTrace : ''}');
//     _showErrorSnackbar('An unexpected error occurred: ${e.toString()}');
//   } finally {
//     _isProcessing.value = false;
//     debugPrint('[_processApproval] Processing complete');
//   }
//  }
