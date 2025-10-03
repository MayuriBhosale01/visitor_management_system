// // // // //Here the list api and details api and Approve/Reject api is working, QR Code working and data fetching properly----------------------------------
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visitor_management_system/Model/emp_visitors_request_model.dart';
import 'package:visitor_management_system/Services/emp_visitors_request_service.dart';

class EmpVisitorsRequestScreen extends StatefulWidget {
  const EmpVisitorsRequestScreen({super.key});

  @override
  State<EmpVisitorsRequestScreen> createState() => _EmpVisitorsRequestScreenState();
}

class _EmpVisitorsRequestScreenState extends State<EmpVisitorsRequestScreen> {
  final EmpVisitorsRequestService _service = EmpVisitorsRequestService();
  late Future<List<PreApprovedEntry>> _preApprovedEntriesFuture;
  final Color primaryColor = const Color(0xFF006E80);
  final _isLoadingDetails = false.obs;
  final _isProcessing = false.obs;
  final _isGeneratingQR = false.obs;

  @override
  void initState() {
    super.initState();
    debugPrint('EmpVisitorsRequestScreen initialized');
    _refreshData();
  }

  void _refreshData() {
    debugPrint('Refreshing pre-approved entries data...');
    setState(() {
      _preApprovedEntriesFuture = _fetchPreApprovedEntries();
      _preApprovedEntriesFuture.then((entries) {
        debugPrint('Fetched ${entries.length} pre-approved entries');
        entries.forEach((entry) {
          debugPrint('Entry ID: ${entry.id}, Name: ${entry.visitorName}, Status: ${entry.status}');
        });
      }).catchError((error) {
        debugPrint('Error fetching pre-approved entries: $error');
      });
    });
  }

  Future<List<PreApprovedEntry>> _fetchPreApprovedEntries() async {
    try {
      final entriesData = await _service.fetchPreApprovedEntries();
      
      print('Raw entries data: $entriesData');
      
      if (entriesData.isEmpty) {
        print('No entries found in response');
        return [];
      }
      
      return entriesData.map((entry) {
        try {
          return PreApprovedEntry.fromJson(entry);
        } catch (e) {
          print('Error parsing entry $entry: $e');
          return PreApprovedEntry(
            id: _parseInt(entry['id']),
            visitNo: _parseString(entry['visit_no']),
            visitorName: _parseString(entry['visitor_name'] ?? entry['visitor_id']),
            mobile: _parseString(entry['mobile']),
            email: _parseString(entry['email']),
            purpose: _parseString(entry['nature_of_work']),
            status: _parseString(entry['status']),
            fromDate: _parseString(entry['from_date']),
            toDate: _parseString(entry['to_date']),
            noOfPerson: entry['no_of_person'] ?? 0,
            vehicleNo: _parseString(entry['vehicle_no']),
            personToVisitName: _parseString(entry['person_to_visit_name']),
            visitType: _parseString(entry['visit_type']),
            city: _parseString(entry['city']),
            country: _parseString(entry['country']),
            state: _parseString(entry['state']),
          );
        }
      }).toList();
    } catch (e) {
      print('Error in _fetchPreApprovedEntries: $e');
      throw Exception('Failed to fetch pre-approved entries: $e');
    }
  }

  String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-Approved Entries'),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: FutureBuilder<List<PreApprovedEntry>>(
        future: _preApprovedEntriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyWidget();
          }
          
          return RefreshIndicator(
            onRefresh: () async => _refreshData(),
            child: Obx(() => Stack(
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final entry = snapshot.data![index];
                    return GestureDetector(
                      onTap: () => _showEntryDetails(entry.id),
                      child: _buildEntryCard(entry),
                    );
                  },
                ),
                if (_isLoadingDetails.value || _isProcessing.value || _isGeneratingQR.value)
                  const Center(child: CircularProgressIndicator()),
              ],
            )),
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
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
            onPressed: _refreshData,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No pre-approved entries found',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(PreApprovedEntry entry) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    entry.visitorName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(entry.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.phone, 'Mobile: ${entry.mobile}'),
            if (entry.email.isNotEmpty)
              _buildInfoRow(Icons.email, 'Email: ${entry.email}'),
            if (entry.purpose.isNotEmpty)
              _buildInfoRow(Icons.work, 'Purpose: ${entry.purpose}'),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'waiting_approval':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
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

  Future<void> _showEntryDetails(int entryId) async {
    _isLoadingDetails.value = true;
    
    final result = await _service.fetchRequestDetails(entryId);
    
    if (!mounted) return;
    
    _isLoadingDetails.value = false;

    if (result['success'] == true) {
      _showDetailsDialog(result['data'], entryId);
    } else {
      _showErrorSnackbar(result['message'] ?? 'Failed to load details');
    }
  }

  void _showDetailsDialog(Map<String, dynamic> entryData, int entryId) {
    final currentStatus = entryData['status']?.toString() ?? '';
    final isApproved = currentStatus.toLowerCase() == 'approved';
    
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
                      entryData['visitor_name'] ?? 'Entry Details',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(currentStatus),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      currentStatus.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              _buildDetailRows(entryData),
              const SizedBox(height: 20),
              // Show buttons only if status is waiting_approval
              if (currentStatus.toLowerCase() == 'waiting_approval')
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () => _approveEntry(entryId),
                      child: const Text('Approve'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () => _rejectEntry(entryId),
                      child: const Text('Reject'),
                    ),
                  ],
                ),
              // Show QR share button only if status is approved
              if (isApproved)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () => _shareQRCode(entryId),
                      icon: const Icon(Icons.qr_code, color: Colors.white),
                      label: const Text('Share QR Code', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRows(Map<String, dynamic> data) {
    final fields = [
      {'key': 'visitor_name', 'label': 'Name'},
      {'key': 'mobile', 'label': 'Mobile'},
      {'key': 'email', 'label': 'Email'},
      {'key': 'no_of_person', 'label': 'No. of Persons'},
      {'key': 'city', 'label': 'City'},
      {'key': 'nature_of_work', 'label': 'Purpose'},
      {'key': 'person_to_visit_name', 'label': 'Person to Visit'},
      {'key': 'from_date', 'label': 'From Date'},
      {'key': 'to_date', 'label': 'To Date'},
      {'key': 'vehicle_no', 'label': 'Vehicle No'},
      {'key': 'visit_type', 'label': 'Visit Type'},
    ];

    return Column(
      children: fields.map((field) {
        final value = data[field['key']]?.toString() ?? 'N/A';
        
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

  Future<void> _approveEntry(int entryId) async {
    _isProcessing.value = true;
    
    try {
      final result = await _service.approvePreApprovedEntry(entryId);
      
      if (result['success'] == true) {
        _showSuccessSnackbar(result['message'] ?? 'Entry approved successfully');
        
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        
        _refreshData();
      } else {
        _showErrorSnackbar(result['message'] ?? 'Failed to approve entry');
      }
    } catch (e) {
      _showErrorSnackbar('Failed to approve entry: ${e.toString()}');
    } finally {
      _isProcessing.value = false;
    }
  }

  Future<void> _rejectEntry(int entryId) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Reason'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'Enter reason for rejection',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                Navigator.pop(context, reasonController.text.trim());
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a reason for rejection'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (reason == null) return;

    _isProcessing.value = true;
    
    try {
      final result = await _service.rejectPreApprovedEntry(entryId, reason);
      
      if (result['success'] == true) {
        _showSuccessSnackbar(result['message'] ?? 'Entry rejected successfully');
        
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        
        _refreshData();
      } else {
        _showErrorSnackbar(result['message'] ?? 'Failed to reject entry');
      }
    } catch (e) {
      _showErrorSnackbar('Failed to reject entry: ${e.toString()}');
    } finally {
      _isProcessing.value = false;
    }
  }

  Future<void> _shareQRCode(int entryId) async {
    _isGeneratingQR.value = true;
    
    try {
      print('Starting QR code sharing process for entry ID: $entryId');
      
      final result = await _service.shareQRCode(entryId);
      
      if (result['success'] == true) {
        print('QR code shared successfully');
        _showSuccessSnackbar(result['message'] ?? 'QR code shared successfully via WhatsApp');
        
        // Close the dialog after successful sharing
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      } else {
        print('Failed to share QR code: ${result['message']}');
        _showErrorSnackbar(result['message'] ?? 'Failed to share QR code');
      }
    } catch (e) {
      print('Error sharing QR code: $e');
      _showErrorSnackbar('Failed to share QR code: ${e.toString()}');
    } finally {
      _isGeneratingQR.value = false;
    }
  }
}



