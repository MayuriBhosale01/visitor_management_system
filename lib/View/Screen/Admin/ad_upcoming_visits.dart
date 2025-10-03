import 'package:flutter/material.dart';
import 'package:visitor_management_system/Model/ad_upcoming_visits_model.dart';
import 'package:visitor_management_system/Services/ad_upcoming_visits_service.dart';

class AdUpcomingVisitsScreen extends StatefulWidget {
  const AdUpcomingVisitsScreen({super.key});

  @override
  State<AdUpcomingVisitsScreen> createState() => _AdUpcomingVisitsScreenState();
}

class _AdUpcomingVisitsScreenState extends State<AdUpcomingVisitsScreen> {
  final UpcomingVisitsService _visitsService = UpcomingVisitsService();
  List<UpcomingVisit> _upcomingVisits = [];
  List<UpcomingVisit> _filteredVisits = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUpcomingVisits();
  }

  Future<void> _loadUpcomingVisits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final visits = await _visitsService.getCurrentDateApprovedVisits();
      setState(() {
        _upcomingVisits = visits;
        _filteredVisits = visits;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshVisits() async {
    await _loadUpcomingVisits();
  }

  bool _isCurrentDate(String dateString) {
    try {
      if (dateString.isEmpty) return false;
      final visitDate = DateTime.parse(dateString);
      final now = DateTime.now();
      return visitDate.year == now.year &&
          visitDate.month == now.month &&
          visitDate.day == now.day;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today\'s Upcoming Visits'),
        backgroundColor: const Color(0xFF006E80),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshVisits,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Failed to load visits',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshVisits,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_filteredVisits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No approved visits for today',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshVisits,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredVisits.length,
        itemBuilder: (context, index) {
          final visit = _filteredVisits[index];
          return _buildVisitCard(visit, index);
        },
      ),
    );
  }

  Widget _buildVisitCard(UpcomingVisit visit, int index) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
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
                Text(
                  visit.visitorName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(visit.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    visit.status.toUpperCase(),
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
            Text(
              visit.email.isNotEmpty ? visit.email : visit.mobile,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.description, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    visit.natureOfWork.isNotEmpty ? visit.natureOfWork : 'Business Meeting',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  _formatDate(visit.intime),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  _formatTime(visit.intime),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'Host: ${visit.personToVisit}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            if (visit.vehicleNo.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.directions_car, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Vehicle: ${visit.vehicleNo}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _viewDetails(visit),
                  child: const Text('VIEW DETAILS'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String dateString) {
    try {
      if (dateString.isEmpty) return 'N/A';
      final dateTime = DateTime.parse(dateString);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(String dateString) {
    try {
      if (dateString.isEmpty) return 'N/A';
      final dateTime = DateTime.parse(dateString);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  void _viewDetails(UpcomingVisit visit) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Visit Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Visitor', visit.visitorName),
                _buildDetailRow('Mobile', visit.mobile),
                _buildDetailRow('Email', visit.email),
                _buildDetailRow('Purpose', visit.natureOfWork),
                _buildDetailRow('Date', _formatDate(visit.intime)),
                _buildDetailRow('Time', _formatTime(visit.intime)),
                _buildDetailRow('Host', visit.personToVisit),
                _buildDetailRow('Status', visit.status),
                if (visit.vehicleNo.isNotEmpty) _buildDetailRow('Vehicle No', visit.vehicleNo),
                if (visit.noOfPerson > 1) _buildDetailRow('No. of Persons', visit.noOfPerson.toString()),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value.isEmpty ? 'N/A' : value),
          ),
        ],
      ),
    );
  }
}






















// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Model/ad_upcoming_visits_model.dart';
// import 'package:visitor_management_system/Services/ad_upcoming_visits_service.dart';

// class AdUpcomingVisitsScreen extends StatefulWidget {
//   const AdUpcomingVisitsScreen({super.key});

//   @override
//   State<AdUpcomingVisitsScreen> createState() => _AdUpcomingVisitsScreenState();
// }

// class _AdUpcomingVisitsScreenState extends State<AdUpcomingVisitsScreen> {
//   final UpcomingVisitsService _visitsService = UpcomingVisitsService();
//   List<UpcomingVisit> _upcomingVisits = [];
//   bool _isLoading = true;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _loadUpcomingVisits();
//   }

//   Future<void> _loadUpcomingVisits() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final visits = await _visitsService.getAllUpcomingVisits();
//       setState(() {
//         _upcomingVisits = visits;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _refreshVisits() async {
//     await _loadUpcomingVisits();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Upcoming Visits'),
//         backgroundColor: const Color(0xFF006E80),
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _refreshVisits,
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   // Widget _buildBody() {
//   //   if (_isLoading) {
//   //     return const Center(
//   //       child: CircularProgressIndicator(),
//   //     );
//   //   }

//   //   if (_errorMessage != null) {
//   //     return Center(
//   //       child: Column(
//   //         mainAxisAlignment: MainAxisAlignment.center,
//   //         children: [
//   //           Text(
//   //             'Error: $_errorMessage',
//   //             style: const TextStyle(color: Colors.red, fontSize: 16),
//   //             textAlign: TextAlign.center,
//   //           ),
//   //           const SizedBox(height: 16),
//   //           ElevatedButton(
//   //             onPressed: _refreshVisits,
//   //             child: const Text('Retry'),
//   //           ),
//   //         ],
//   //       ),
//   //     );
//   //   }

//   //   if (_upcomingVisits.isEmpty) {
//   //     return const Center(
//   //       child: Text(
//   //         'No upcoming visits',
//   //         style: TextStyle(fontSize: 18, color: Colors.grey),
//   //       ),
//   //     );
//   //   }

//   //   return RefreshIndicator(
//   //     onRefresh: _refreshVisits,
//   //     child: ListView.builder(
//   //       padding: const EdgeInsets.all(16),
//   //       itemCount: _upcomingVisits.length,
//   //       itemBuilder: (context, index) {
//   //         final visit = _upcomingVisits[index];
//   //         return _buildVisitCard(visit, index);
//   //       },
//   //     ),
//   //   );
//   // }
//   // Update in ad_upcoming_visits.dart
// Widget _buildBody() {
//   if (_isLoading) {
//     return const Center(
//       child: CircularProgressIndicator(),
//     );
//   }

//   if (_errorMessage != null) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.error_outline, color: Colors.red, size: 64),
//           const SizedBox(height: 16),
//           const Text(
//             'Failed to load visits',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 32),
//             child: Text(
//               _errorMessage!,
//               style: const TextStyle(color: Colors.red, fontSize: 14),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton(
//             onPressed: _refreshVisits,
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   if (_upcomingVisits.isEmpty) {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.event_note, size: 64, color: Colors.grey),
//           SizedBox(height: 16),
//           Text(
//             'No upcoming visits',
//             style: TextStyle(fontSize: 18, color: Colors.grey),
//           ),
//         ],
//       ),
//     );
//   }

//   return RefreshIndicator(
//     onRefresh: _refreshVisits,
//     child: ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: _upcomingVisits.length,
//       itemBuilder: (context, index) {
//         final visit = _upcomingVisits[index];
//         return _buildVisitCard(visit, index);
//       },
//     ),
//   );
// }

//   Widget _buildVisitCard(UpcomingVisit visit, int index) {
//     return Card(
//       elevation: 3,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visit.visitorName,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: _getStatusColor(visit.status),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     visit.status.toUpperCase(),
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               visit.email.isNotEmpty ? visit.email : visit.mobile,
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Colors.grey[700],
//               ),
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Icon(Icons.description, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     visit.natureOfWork.isNotEmpty ? visit.natureOfWork : 'Business Meeting',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   _formatDate(visit.intime),
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Icon(Icons.access_time, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   _formatTime(visit.intime),
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(Icons.person, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Host: ${visit.personToVisit}',
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             if (visit.vehicleNo.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.directions_car, size: 18, color: Colors.grey[600]),
//                   const SizedBox(width: 8),
//                   Text(
//                     'Vehicle: ${visit.vehicleNo}',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 if (visit.status.toLowerCase() == 'pending')
//                   TextButton(
//                     onPressed: () => _showActionDialog(context, visit, 'Approve'),
//                     child: const Text(
//                       'APPROVE',
//                       style: TextStyle(color: Colors.green),
//                     ),
//                   ),
//                 if (visit.status.toLowerCase() == 'pending')
//                   TextButton(
//                     onPressed: () => _showActionDialog(context, visit, 'Reject'),
//                     child: const Text(
//                       'REJECT',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                 TextButton(
//                   onPressed: () => _viewDetails(visit),
//                   child: const Text('VIEW DETAILS'),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'confirmed':
//         return Colors.green;
//       case 'pending':
//         return Colors.orange;
//       case 'rejected':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   String _formatDate(String dateString) {
//     try {
//       if (dateString.isEmpty) return 'N/A';
//       final dateTime = DateTime.parse(dateString);
//       return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return dateString;
//     }
//   }

//   String _formatTime(String dateString) {
//     try {
//       if (dateString.isEmpty) return 'N/A';
//       final dateTime = DateTime.parse(dateString);
//       return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return dateString;
//     }
//   }

//   void _showActionDialog(BuildContext context, UpcomingVisit visit, String action) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('$action Visit'),
//           content: Text('Are you sure you want to $action the visit from ${visit.visitorName}?'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('CANCEL'),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _handleVisitAction(visit, action);
//               },
//               child: Text(
//                 action.toUpperCase(),
//                 style: TextStyle(
//                   color: action == 'Approve' ? Colors.green : Colors.red,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _handleVisitAction(UpcomingVisit visit, String action) async {
//     final isPreapproved = visit.visitNo.startsWith('PA'); // Assuming preapproved visits have PA prefix
    
//     final success = await _visitsService.updateVisitStatus(
//       visitId: visit.id!,
//       isPreapproved: isPreapproved,
//       status: action.toLowerCase(),
//     );

//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Visit ${action.toLowerCase()}ed successfully'),
//           backgroundColor: action == 'Approve' ? Colors.green : Colors.red,
//         ),
//       );
//       // Refresh the list
//       _refreshVisits();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to ${action.toLowerCase()} visit'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _viewDetails(UpcomingVisit visit) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Visit Details'),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _buildDetailRow('Visitor', visit.visitorName),
//                 _buildDetailRow('Mobile', visit.mobile),
//                 _buildDetailRow('Email', visit.email),
//                 _buildDetailRow('Purpose', visit.natureOfWork),
//                 _buildDetailRow('Date', _formatDate(visit.intime)),
//                 _buildDetailRow('Time', _formatTime(visit.intime)),
//                 _buildDetailRow('Host', visit.personToVisit),
//                 _buildDetailRow('Status', visit.status),
//                 if (visit.vehicleNo.isNotEmpty) _buildDetailRow('Vehicle No', visit.vehicleNo),
//                 if (visit.noOfPerson > 1) _buildDetailRow('No. of Persons', visit.noOfPerson.toString()),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('CLOSE'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             '$label: ',
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(value.isEmpty ? 'N/A' : value),
//           ),
//         ],
//       ),
//     );
//   }
// }



















// import 'package:flutter/material.dart';

// class AdUpcomingVisitsScreen extends StatefulWidget {
//   const AdUpcomingVisitsScreen({super.key});

//   @override
//   State<AdUpcomingVisitsScreen> createState() => _AdUpcomingVisitsScreenState();
// }

// class _AdUpcomingVisitsScreenState extends State<AdUpcomingVisitsScreen> {
//   final List<Map<String, dynamic>> _upcomingVisits = [
//     {
//       'visitorName': 'John Smith',
//       'company': 'ABC Corporation',
//       'purpose': 'Business Meeting',
//       'date': '2023-12-15',
//       'time': '10:00 AM',
//       'host': 'Jane Doe',
//       'status': 'Confirmed',
//     },
//     {
//       'visitorName': 'Sarah Johnson',
//       'company': 'XYZ Ltd',
//       'purpose': 'Interview',
//       'date': '2023-12-16',
//       'time': '2:30 PM',
//       'host': 'Mike Wilson',
//       'status': 'Pending',
//     },
//     {
//       'visitorName': 'Robert Brown',
//       'company': 'Tech Solutions Inc.',
//       'purpose': 'Product Demo',
//       'date': '2023-12-17',
//       'time': '11:15 AM',
//       'host': 'Jane Doe',
//       'status': 'Confirmed',
//     },
//     {
//       'visitorName': 'Emily Davis',
//       'company': 'Global Enterprises',
//       'purpose': 'Contract Signing',
//       'date': '2023-12-18',
//       'time': '3:45 PM',
//       'host': 'Mike Wilson',
//       'status': 'Confirmed',
//     },
//     {
//       'visitorName': 'Michael Taylor',
//       'company': 'Innovate Co.',
//       'purpose': 'Partnership Discussion',
//       'date': '2023-12-19',
//       'time': '9:30 AM',
//       'host': 'Jane Doe',
//       'status': 'Pending',
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Upcoming Visits'),
//         backgroundColor: const Color(0xFF006E80),
//         foregroundColor: Colors.white,
//       ),
//       body: _upcomingVisits.isEmpty
//           ? const Center(
//               child: Text(
//                 'No upcoming visits',
//                 style: TextStyle(fontSize: 18, color: Colors.grey),
//               ),
//             )
//           : ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: _upcomingVisits.length,
//               itemBuilder: (context, index) {
//                 final visit = _upcomingVisits[index];
//                 return _buildVisitCard(visit, index);
//               },
//             ),
//     );
//   }

//   Widget _buildVisitCard(Map<String, dynamic> visit, int index) {
//     return Card(
//       elevation: 3,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visit['visitorName'],
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: _getStatusColor(visit['status']),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     visit['status'],
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               visit['company'],
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Colors.grey[700],
//               ),
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Icon(Icons.description, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     visit['purpose'],
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   visit['date'],
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Icon(Icons.access_time, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   visit['time'],
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(Icons.person, size: 18, color: Colors.grey[600]),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Host: ${visit['host']}',
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 if (visit['status'] == 'Pending')
//                   TextButton(
//                     onPressed: () => _showActionDialog(context, visit, 'Approve'),
//                     child: const Text(
//                       'APPROVE',
//                       style: TextStyle(color: Colors.green),
//                     ),
//                   ),
//                 if (visit['status'] == 'Pending')
//                   TextButton(
//                     onPressed: () => _showActionDialog(context, visit, 'Reject'),
//                     child: const Text(
//                       'REJECT',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                 TextButton(
//                   onPressed: () => _viewDetails(visit),
//                   child: const Text('VIEW DETAILS'),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'Confirmed':
//         return Colors.green;
//       case 'Pending':
//         return Colors.orange;
//       case 'Rejected':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   void _showActionDialog(BuildContext context, Map<String, dynamic> visit, String action) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('$action Visit'),
//           content: Text('Are you sure you want to $action the visit from ${visit['visitorName']}?'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('CANCEL'),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _handleVisitAction(visit, action);
//               },
//               child: Text(
//                 action.toUpperCase(),
//                 style: TextStyle(
//                   color: action == 'Approve' ? Colors.green : Colors.red,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _handleVisitAction(Map<String, dynamic> visit, String action) {
//     setState(() {
//       final index = _upcomingVisits.indexWhere((v) => v['visitorName'] == visit['visitorName']);
//       if (index != -1) {
//         _upcomingVisits[index]['status'] = action == 'Approve' ? 'Confirmed' : 'Rejected';
//       }
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Visit ${action.toLowerCase()}ed successfully'),
//         backgroundColor: action == 'Approve' ? Colors.green : Colors.red,
//       ),
//     );
//   }

//   void _viewDetails(Map<String, dynamic> visit) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Visit Details'),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _buildDetailRow('Visitor', visit['visitorName']),
//                 _buildDetailRow('Company', visit['company']),
//                 _buildDetailRow('Purpose', visit['purpose']),
//                 _buildDetailRow('Date', visit['date']),
//                 _buildDetailRow('Time', visit['time']),
//                 _buildDetailRow('Host', visit['host']),
//                 _buildDetailRow('Status', visit['status']),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('CLOSE'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             '$label: ',
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(value),
//           ),
//         ],
//       ),
//     );
//   }
// }