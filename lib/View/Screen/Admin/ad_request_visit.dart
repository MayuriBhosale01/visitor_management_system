import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:visitor_management_system/Model/ad_request_visit_model.dart';
import 'package:visitor_management_system/Services/ad_request_visit_service.dart';

class AdRequestVisitScreen extends StatefulWidget {
  const AdRequestVisitScreen({super.key});

  @override
  State<AdRequestVisitScreen> createState() => _AdRequestVisitScreenState();
}

class _AdRequestVisitScreenState extends State<AdRequestVisitScreen> {
  final AdRequestVisitService _service = AdRequestVisitService();
  final TextEditingController _searchController = TextEditingController();
  
  List<VisitRequest> _allWaitingApprovalRequests = [];
  List<VisitRequest> _filteredRequests = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  String _searchQuery = '';
  String _selectedFilter = 'All'; // 'All', 'Regular', 'Pre-Approved'

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadVisitorRequests();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _applyFilters();
    });
  }

  Future<void> _loadVisitorRequests() async {
    if (!_isRefreshing) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final response = await _service.getVisitorRequests();
      final waitingApprovalEntries = _service.getWaitingApprovalEntries(response);
      
      setState(() {
        _allWaitingApprovalRequests = waitingApprovalEntries;
        _applyFilters();
        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading visitor requests: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _applyFilters() {
    List<VisitRequest> filtered = _allWaitingApprovalRequests;

    // Apply type filter
    if (_selectedFilter == 'Regular') {
      filtered = filtered.where((request) => !request.isPreApproved).toList();
    } else if (_selectedFilter == 'Pre-Approved') {
      filtered = filtered.where((request) => request.isPreApproved).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final lowercaseQuery = _searchQuery.toLowerCase();
      filtered = filtered.where((request) {
        return request.visitorName.toLowerCase().contains(lowercaseQuery) ||
               request.visitNo.toLowerCase().contains(lowercaseQuery) ||
               request.mobile.toLowerCase().contains(lowercaseQuery) ||
               request.email.toLowerCase().contains(lowercaseQuery) ||
               request.personToVisit.toLowerCase().contains(lowercaseQuery) ||
               (request.vehicleNo != null && request.vehicleNo!.toLowerCase().contains(lowercaseQuery));
      }).toList();
    }

    setState(() {
      _filteredRequests = filtered;
    });
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search by name, visit no, mobile, email...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    );
  }

  Widget _buildFilterChips() {
    const filters = ['All', 'Regular', 'Pre-Approved'];
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(filter),
              selected: _selectedFilter == filter,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                  _applyFilters();
                });
              },
              selectedColor: const Color(0xFF006E80),
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: _selectedFilter == filter ? Colors.white : Colors.black,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVisitorCard(VisitRequest request) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: request.isPreApproved ? Colors.blue[100] : Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    request.isPreApproved ? Icons.assignment_turned_in : Icons.person,
                    color: request.isPreApproved ? Colors.blue : Colors.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.visitorName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        'Visit #: ${request.visitNo}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    request.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(request.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(color: Colors.grey[300]),
            const SizedBox(height: 8),
            Text('Mobile: ${request.mobile}'),
            if (request.email.isNotEmpty && request.email != 'N/A') 
              Text('Email: ${request.email}'),
            Text('Host: ${request.personToVisit}'),
            
            if (request.isPreApproved)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (request.fromDate != null)
                    Text('From: ${DateFormat('MMM dd, yyyy').format(request.fromDate!)}'),
                  if (request.toDate != null)
                    Text('To: ${DateFormat('MMM dd, yyyy').format(request.toDate!)}'),
                ],
              )
            else if (request.inTime != null)
              Text('Date: ${DateFormat('MMM dd, yyyy').format(request.inTime!)}'),
            
            if (request.vehicleNo != null && request.vehicleNo!.isNotEmpty)
              Text('Vehicle: ${request.vehicleNo}'),
            
            if (request.noOfPerson > 1)
              Text('No. of Persons: ${request.noOfPerson}'),
            
            // Show type badge
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: request.isPreApproved ? Colors.blue[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: request.isPreApproved ? Colors.blue : Colors.green),
              ),
              child: Text(
                request.isPreApproved ? 'Pre-Approved' : 'Regular Visit',
                style: TextStyle(
                  color: request.isPreApproved ? Colors.blue[800] : Colors.green[800],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitorList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allWaitingApprovalRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No waiting approval requests',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'All visitor requests are currently approved',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (_filteredRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No matching requests found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filter',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _isRefreshing = true;
          _searchController.clear();
          _selectedFilter = 'All';
        });
        await _loadVisitorRequests();
      },
      child: ListView.builder(
        itemCount: _filteredRequests.length,
        itemBuilder: (context, index) {
          final request = _filteredRequests[index];
          return _buildVisitorCard(request);
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'waiting approval':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitor Requests'),
        backgroundColor: const Color(0xFF006E80),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isRefreshing = true;
                _searchController.clear();
                _selectedFilter = 'All';
              });
              _loadVisitorRequests();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildFilterChips(),
            const SizedBox(height: 16),
            Text(
              'Total: ${_filteredRequests.length} requests',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            if (_selectedFilter != 'All' || _searchQuery.isNotEmpty)
              Text(
                'Filtered from ${_allWaitingApprovalRequests.length} total requests',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: _buildVisitorList(),
            ),
          ],
        ),
      ),
    );
  }
}















// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:visitor_management_system/Model/ad_request_visit_model.dart';
// import 'package:visitor_management_system/Services/ad_request_visit_service.dart';

// class AdRequestVisitScreen extends StatefulWidget {
//   const AdRequestVisitScreen({super.key});

//   @override
//   State<AdRequestVisitScreen> createState() => _AdRequestVisitScreenState();
// }

// class _AdRequestVisitScreenState extends State<AdRequestVisitScreen> {
//   final AdRequestVisitService _service = AdRequestVisitService();
  
//   List<VisitRequest> _waitingApprovalRequests = [];
//   bool _isLoading = false;
//   bool _isRefreshing = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitorRequests();
//   }

//   Future<void> _loadVisitorRequests() async {
//     if (!_isRefreshing) {
//       setState(() {
//         _isLoading = true;
//       });
//     }

//     try {
//       final response = await _service.getVisitorRequests();
//       final waitingApprovalEntries = _service.getWaitingApprovalEntries(response);
      
//       setState(() {
//         _waitingApprovalRequests = waitingApprovalEntries;
//         _isLoading = false;
//         _isRefreshing = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _isRefreshing = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error loading visitor requests: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Widget _buildVisitorCard(VisitRequest request) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: request.isPreApproved ? Colors.blue[100] : Colors.green[100],
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     request.isPreApproved ? Icons.assignment_turned_in : Icons.person,
//                     color: request.isPreApproved ? Colors.blue : Colors.green,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         request.visitorName,
//                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                       ),
//                       Text(
//                         'Visit #: ${request.visitNo}',
//                         style: TextStyle(color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Chip(
//                   label: Text(
//                     request.status,
//                     style: const TextStyle(color: Colors.white, fontSize: 12),
//                   ),
//                   backgroundColor: _getStatusColor(request.status),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Divider(color: Colors.grey[300]),
//             const SizedBox(height: 8),
//             Text('Mobile: ${request.mobile}'),
//             if (request.email.isNotEmpty && request.email != 'N/A') 
//               Text('Email: ${request.email}'),
//             Text('Host: ${request.personToVisit}'),
            
//             if (request.isPreApproved)
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (request.fromDate != null)
//                     Text('From: ${DateFormat('MMM dd, yyyy').format(request.fromDate!)}'),
//                   if (request.toDate != null)
//                     Text('To: ${DateFormat('MMM dd, yyyy').format(request.toDate!)}'),
//                 ],
//               )
//             else if (request.inTime != null)
//               Text('Date: ${DateFormat('MMM dd, yyyy').format(request.inTime!)}'),
            
//             if (request.vehicleNo != null && request.vehicleNo!.isNotEmpty)
//               Text('Vehicle: ${request.vehicleNo}'),
            
//             if (request.noOfPerson > 1)
//               Text('No. of Persons: ${request.noOfPerson}'),
            
//             // Show type badge
//             Container(
//               margin: const EdgeInsets.only(top: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: request.isPreApproved ? Colors.blue[50] : Colors.green[50],
//                 borderRadius: BorderRadius.circular(4),
//                 border: Border.all(color: request.isPreApproved ? Colors.blue : Colors.green),
//               ),
//               child: Text(
//                 request.isPreApproved ? 'Pre-Approved' : 'Regular Visit',
//                 style: TextStyle(
//                   color: request.isPreApproved ? Colors.blue[800] : Colors.green[800],
//                   fontSize: 12,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVisitorList() {
//     if (_isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (_waitingApprovalRequests.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.people_outline, size: 64, color: Colors.grey),
//             const SizedBox(height: 16),
//             const Text(
//               'No waiting approval requests',
//               style: TextStyle(fontSize: 16, color: Colors.grey),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'All visitor requests are currently approved',
//               style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: () async {
//         setState(() {
//           _isRefreshing = true;
//         });
//         await _loadVisitorRequests();
//       },
//       child: ListView.builder(
//         itemCount: _waitingApprovalRequests.length,
//         itemBuilder: (context, index) {
//           final request = _waitingApprovalRequests[index];
//           return _buildVisitorCard(request);
//         },
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'waiting approval':
//         return Colors.orange;
//       case 'approved':
//         return Colors.green;
//       case 'rejected':
//         return Colors.red;
//       case 'completed':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Visitor Requests'),
//         backgroundColor: const Color(0xFF006E80),
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () {
//               setState(() {
//                 _isRefreshing = true;
//               });
//               _loadVisitorRequests();
//             },
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // const Text(
//             //   'Visitor Requests (Waiting Approval)',
//             //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             // ),
//             const SizedBox(height: 10),
//             Text(
//               'Total: ${_waitingApprovalRequests.length} requests',
//               style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//             ),
//             const SizedBox(height: 16),
//             Expanded(
//               child: _buildVisitorList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


