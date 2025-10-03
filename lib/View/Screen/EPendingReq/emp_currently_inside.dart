import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visitor_management_system/Model/currently_inside_model.dart';
import 'package:visitor_management_system/Services/currently_inside_service.dart';

class CurrentlyInsideScreen extends StatefulWidget {
  const CurrentlyInsideScreen({super.key});

  @override
  State<CurrentlyInsideScreen> createState() => _CurrentlyInsideScreenState();
}

class _CurrentlyInsideScreenState extends State<CurrentlyInsideScreen> {
  final CurrentlyInsideService _service = CurrentlyInsideService();
  late Future<List<CurrentlyInsideVisitor>> _currentlyInsideVisitorsFuture;
  final RxBool _isRefreshing = false.obs;

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  void _loadVisitors() {
    setState(() {
      _currentlyInsideVisitorsFuture = _service.fetchCurrentlyInsideVisitors();
    });
  }

  Future<void> _refreshVisitors() async {
    _isRefreshing.value = true;
    try {
      _loadVisitors();
      await _currentlyInsideVisitorsFuture;
    } finally {
      _isRefreshing.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currently Inside Visitors'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          Obx(() => _isRefreshing.value
              ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _refreshVisitors,
                )),
        ],
      ),
      body: FutureBuilder<List<CurrentlyInsideVisitor>>(
        future: _currentlyInsideVisitorsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshVisitors,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No Visitors Currently Inside',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'All visitors have checked out or no visitors are currently inside',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshVisitors,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            );
          } else {
            return RefreshIndicator(
              onRefresh: _refreshVisitors,
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  return _CurrentlyInsideVisitorCard(visitor: snapshot.data![index]);
                },
              ),
            );
          }
        },
      ),
    );
  }
}

class _CurrentlyInsideVisitorCard extends StatelessWidget {
  final CurrentlyInsideVisitor visitor;

  const _CurrentlyInsideVisitorCard({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Visit No and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    visitor.visitNo.isNotEmpty ? 'Visit #${visitor.visitNo}' : 'No Visit ID',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                _buildStatusChip(visitor.status),
              ],
            ),
            const SizedBox(height: 12),
            
            // Visitor Information
            _buildInfoRow('👤', 'Visitor:', visitor.visitorName),
            _buildInfoRow('📞', 'Mobile:', visitor.mobile),
            _buildInfoRow('⏰', 'Check-in Time:', _formatDateTime(visitor.intime)),
            _buildInfoRow('🎯', 'Purpose:', visitor.purpose),
            
            if (visitor.personToVisit != null && visitor.personToVisit!.isNotEmpty)
              _buildInfoRow('👥', 'Meeting With:', visitor.personToVisit!),
            
            if (visitor.roomName != null && visitor.roomName!.isNotEmpty)
              _buildInfoRow('🏢', 'Room:', visitor.roomName!),
            
            if (visitor.vehicleNo != null && visitor.vehicleNo!.isNotEmpty)
              _buildInfoRow('🚗', 'Vehicle:', visitor.vehicleNo!),
            
            if (visitor.noOfPerson != null && visitor.noOfPerson! > 1)
              _buildInfoRow('👥', 'No. of Persons:', visitor.noOfPerson.toString()),
            
            // Status indicator
            const SizedBox(height: 8),
            _buildCheckInStatus(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    Color textColor;
    
    switch (status.toLowerCase()) {
      case 'approved':
        chipColor = Colors.green.withOpacity(0.2);
        textColor = Colors.green;
        break;
      case 'pending':
        chipColor = Colors.orange.withOpacity(0.2);
        textColor = Colors.orange;
        break;
      case 'rejected':
        chipColor = Colors.red.withOpacity(0.2);
        textColor = Colors.red;
        break;
      case 'checked in':
      case 'markin':
        chipColor = Colors.blue.withOpacity(0.2);
        textColor = Colors.blue;
        break;
      default:
        chipColor = Colors.grey.withOpacity(0.2);
        textColor = Colors.grey;
    }

    return Chip(
      label: Text(status.isNotEmpty ? status.toUpperCase() : 'UNKNOWN', 
                style: TextStyle(fontSize: 12, color: textColor)),
      backgroundColor: chipColor,
      labelStyle: TextStyle(
        fontWeight: FontWeight.bold
      ),
    );
  }

  Widget _buildCheckInStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: Colors.green[600], size: 16),
          const SizedBox(width: 8),
          const Text(
            'Checked In',
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String emoji, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: [
                  TextSpan(
                    text: '$label ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value.isNotEmpty ? value : 'Not provided'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String dateTime) {
    if (dateTime.isEmpty) return 'Not provided';
    
    try {
      final parsedDate = DateTime.parse(dateTime);
      return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }
}















// //01/09/2025---------------------------------------------------------------------------
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Services/currently_inside_service.dart';

// class CurrentlyInsideScreen extends StatefulWidget {
//   const CurrentlyInsideScreen({super.key});

//   @override
//   State<CurrentlyInsideScreen> createState() => _CurrentlyInsideScreenState();
// }

// class _CurrentlyInsideScreenState extends State<CurrentlyInsideScreen> {
//   final CurrentlyInsideService _service = CurrentlyInsideService();
//   late Future<List<CurrentlyInsideVisitor>> _currentlyInsideVisitorsFuture;
//   final RxBool _isRefreshing = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   void _loadVisitors() {
//     setState(() {
//       _currentlyInsideVisitorsFuture = _service.fetchCurrentlyInsideVisitors();
//     });
//   }

//   Future<void> _refreshVisitors() async {
//     _isRefreshing.value = true;
//     try {
//       _loadVisitors();
//       await _currentlyInsideVisitorsFuture;
//     } finally {
//       _isRefreshing.value = false;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Currently Inside Visitors'),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//         actions: [
//           Obx(() => _isRefreshing.value
//               ? const Padding(
//                   padding: EdgeInsets.all(8.0),
//                   child: SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//               : IconButton(
//                   icon: const Icon(Icons.refresh),
//                   onPressed: _refreshVisitors,
//                 )),
//         ],
//       ),
//       body: FutureBuilder<List<CurrentlyInsideVisitor>>(
//         future: _currentlyInsideVisitorsFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error_outline, size: 64, color: Colors.red),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Error: ${snapshot.error}',
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: _refreshVisitors,
//                     child: const Text('Retry'),
//                   ),
//                 ],
//               ),
//             );
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.people_outline, size: 64, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'No Ongoing Meetings',
//                     style: TextStyle(fontSize: 18, color: Colors.grey),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     'All visitors have checked out or no meetings are currently ongoing',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: _refreshVisitors,
//                     child: const Text('Refresh'),
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             return RefreshIndicator(
//               onRefresh: _refreshVisitors,
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(16.0),
//                 itemCount: snapshot.data!.length,
//                 itemBuilder: (context, index) {
//                   return _CurrentlyInsideVisitorCard(visitor: snapshot.data![index]);
//                 },
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }
// }

// class _CurrentlyInsideVisitorCard extends StatelessWidget {
//   final CurrentlyInsideVisitor visitor;

//   const _CurrentlyInsideVisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header with Visit No and Status
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     visitor.visitorName.isNotEmpty ? visitor.visitorName : 'No Visit ID',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.blue,
//                     ),
//                   ),
//                 ),
//                 _buildStatusChip(visitor.status),
//               ],
//             ),
//             const SizedBox(height: 12),
            
//             // Visitor Information
//             _buildInfoRow('👤', 'Visitor:', visitor.visitorName),
//             _buildInfoRow('📞', 'Mobile:', visitor.mobile),
//             _buildInfoRow('⏰', 'Entry Time:', _formatDateTime(visitor.intime)),
//             _buildInfoRow('🎯', 'Purpose:', visitor.purpose),
            
//             if (visitor.personToVisit != null && visitor.personToVisit!.isNotEmpty)
//               _buildInfoRow('👥', 'Meeting With:', visitor.personToVisit!),
            
//             if (visitor.roomName != null && visitor.roomName!.isNotEmpty)
//               _buildInfoRow('🏢', 'Room:', visitor.roomName!),
            
//             if (visitor.vehicleNo != null && visitor.vehicleNo!.isNotEmpty)
//               _buildInfoRow('🚗', 'Vehicle:', visitor.vehicleNo!),
            
//             if (visitor.noOfPerson != null && visitor.noOfPerson! > 1)
//               _buildInfoRow('👥', 'No. of Persons:', visitor.noOfPerson.toString()),
            
//             // Meeting Status
//             const SizedBox(height: 8),
//             _buildMeetingStatus(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusChip(String status) {
//     return Chip(
//       label: Text(status.isNotEmpty ? status.toUpperCase() : 'UNKNOWN', 
//                 style: const TextStyle(fontSize: 12)),
//       backgroundColor: status.toLowerCase() == 'approved' 
//           ? Colors.green.withOpacity(0.2) 
//           : Colors.orange.withOpacity(0.2),
//       labelStyle: TextStyle(
//         color: status.toLowerCase() == 'approved' ? Colors.green : Colors.orange,
//         fontWeight: FontWeight.bold
//       ),
//     );
//   }

//   Widget _buildMeetingStatus() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.blue.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.circle, color: Colors.green[400], size: 12),
//           const SizedBox(width: 8),
//           const Text(
//             'Meeting Ongoing',
//             style: TextStyle(
//               color: Colors.blue,
//               fontWeight: FontWeight.bold,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(String emoji, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(emoji, style: const TextStyle(fontSize: 16)),
//           const SizedBox(width: 8),
//           Expanded(
//             child: RichText(
//               text: TextSpan(
//                 style: const TextStyle(
//                   fontSize: 14,
//                   color: Colors.black87,
//                 ),
//                 children: [
//                   TextSpan(
//                     text: '$label ',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   TextSpan(text: value.isNotEmpty ? value : 'Not provided'),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDateTime(String dateTime) {
//     if (dateTime.isEmpty) return 'Not provided';
    
//     try {
//       final parsedDate = DateTime.parse(dateTime);
//       return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return dateTime;
//     }
//   }
// }















// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Services/currently_inside_service.dart';

// class CurrentlyInsideScreen extends StatefulWidget {
//   const CurrentlyInsideScreen({super.key});

//   @override
//   State<CurrentlyInsideScreen> createState() => _CurrentlyInsideScreenState();
// }

// class _CurrentlyInsideScreenState extends State<CurrentlyInsideScreen> {
//   final CurrentlyInsideService _service = CurrentlyInsideService();
//   late Future<List<CurrentlyInsideVisitor>> _currentlyInsideVisitorsFuture;
//   final RxBool _isRefreshing = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   void _loadVisitors() {
//     _currentlyInsideVisitorsFuture = _service.fetchCurrentlyInsideVisitors();
//   }

//   Future<void> _refreshVisitors() async {
//     _isRefreshing.value = true;
//     try {
//       setState(() {
//         _loadVisitors();
//       });
//       await _currentlyInsideVisitorsFuture;
//     } finally {
//       _isRefreshing.value = false;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Currently Inside Visitors'),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _refreshVisitors,
//           ),
//         ],
//       ),
//       body: FutureBuilder<List<CurrentlyInsideVisitor>>(
//         future: _currentlyInsideVisitorsFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error_outline, size: 64, color: Colors.red),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Error: ${snapshot.error}',
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: _refreshVisitors,
//                     child: const Text('Retry'),
//                   ),
//                 ],
//               ),
//             );
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.people_outline, size: 64, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'No Ongoing Meetings',
//                     style: TextStyle(fontSize: 18, color: Colors.grey),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     'All visitors have checked out or no meetings are currently ongoing',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             return RefreshIndicator(
//               onRefresh: _refreshVisitors,
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(16.0),
//                 itemCount: snapshot.data!.length,
//                 itemBuilder: (context, index) {
//                   return _CurrentlyInsideVisitorCard(visitor: snapshot.data![index]);
//                 },
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }
// }

// class _CurrentlyInsideVisitorCard extends StatelessWidget {
//   final CurrentlyInsideVisitor visitor;

//   const _CurrentlyInsideVisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header with Visit No and Status
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     visitor.visitNo,
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.blue,
//                     ),
//                   ),
//                 ),
//                 _buildStatusChip(),
//               ],
//             ),
//             const SizedBox(height: 12),
            
//             // Visitor Information
//             _buildInfoRow('👤', 'Visitor:', visitor.visitorName),
//             _buildInfoRow('📞', 'Mobile:', visitor.mobile),
//             _buildInfoRow('⏰', 'Entry Time:', _formatDateTime(visitor.intime)),
//             _buildInfoRow('🎯', 'Purpose:', visitor.purpose),
            
//             if (visitor.personToVisit != null && visitor.personToVisit!.isNotEmpty)
//               _buildInfoRow('👥', 'Meeting With:', visitor.personToVisit!),
            
//             if (visitor.roomName != null && visitor.roomName!.isNotEmpty)
//               _buildInfoRow('🏢', 'Room:', visitor.roomName!),
            
//             if (visitor.vehicleNo != null && visitor.vehicleNo!.isNotEmpty)
//               _buildInfoRow('🚗', 'Vehicle:', visitor.vehicleNo!),
            
//             if (visitor.noOfPerson != null && visitor.noOfPerson! > 1)
//               _buildInfoRow('👥', 'No. of Persons:', visitor.noOfPerson.toString()),
            
//             // Meeting Status
//             const SizedBox(height: 8),
//             _buildMeetingStatus(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusChip() {
//     return Chip(
//       label: const Text('APPROVED', style: TextStyle(fontSize: 12)),
//       backgroundColor: Colors.green.withOpacity(0.2),
//       labelStyle: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
//     );
//   }

//   Widget _buildMeetingStatus() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.blue.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.circle, color: Colors.green[400], size: 12),
//           const SizedBox(width: 8),
//           const Text(
//             'Meeting Ongoing',
//             style: TextStyle(
//               color: Colors.blue,
//               fontWeight: FontWeight.bold,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(String emoji, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(emoji, style: const TextStyle(fontSize: 16)),
//           const SizedBox(width: 8),
//           Expanded(
//             child: RichText(
//               text: TextSpan(
//                 style: const TextStyle(
//                   fontSize: 14,
//                   color: Colors.black87,
//                 ),
//                 children: [
//                   TextSpan(
//                     text: '$label ',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   TextSpan(text: value),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDateTime(String dateTime) {
//     try {
//       final parsedDate = DateTime.parse(dateTime);
//       return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return dateTime;
//     }
//   }
// }









//working with without data------------------------------------------------------------------
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Services/currently_inside_service.dart';

// class CurrentlyInsideScreen extends StatefulWidget {
//   const CurrentlyInsideScreen({super.key});

//   @override
//   State<CurrentlyInsideScreen> createState() => _CurrentlyInsideScreenState();
// }

// class _CurrentlyInsideScreenState extends State<CurrentlyInsideScreen> {
//   final CurrentlyInsideService _service = CurrentlyInsideService(
//     baseUrl: 'http://143.110.185.182:8070', // Replace with your actual base URL
//   );
//   late Future<List<CurrentlyInsideVisitor>> _currentlyInsideVisitorsFuture;

//   @override
//   void initState() {
//     super.initState();
//     _currentlyInsideVisitorsFuture = _service.fetchCurrentlyInsideVisitors();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Currently Inside Visitors'),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: FutureBuilder<List<CurrentlyInsideVisitor>>(
//           future: _currentlyInsideVisitorsFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return Center(child: Text('Error: ${snapshot.error}'));
//             } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//               return const Center(child: Text('No visitors currently inside'));
//             } else {
//               return ListView.builder(
//                 itemCount: snapshot.data!.length,
//                 itemBuilder: (context, index) {
//                   return _CurrentlyInsideVisitorCard(visitor: snapshot.data![index]);
//                 },
//               );
//             }
//           },
//         ),
//       ),
//     );
//   }
// }

// class _CurrentlyInsideVisitorCard extends StatelessWidget {
//   final CurrentlyInsideVisitor visitor;

//   const _CurrentlyInsideVisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visitor.visitNo,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Chip(
//                   label: const Text('Inside'),
//                   backgroundColor: Colors.blue.withOpacity(0.2),
//                   labelStyle: const TextStyle(color: Colors.blue),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text('Name: ${visitor.visitorName}'),
//             Text('Mobile: ${visitor.mobile}'),
//             Text('Entry Time: ${visitor.intime}'),
//             Text('Purpose: ${visitor.purpose}'),
//             if (visitor.personToVisit != null && visitor.personToVisit!.isNotEmpty)
//               Text('Meeting: ${visitor.personToVisit}'),
//             if (visitor.roomName != null && visitor.roomName!.isNotEmpty)
//               Text('Room: ${visitor.roomName}'),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }












// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Services/currently_inside_service.dart';

// class CurrentlyInsideScreen extends StatefulWidget {
//   const CurrentlyInsideScreen({super.key});

//   @override
//   State<CurrentlyInsideScreen> createState() => _CurrentlyInsideScreenState();
// }

// class _CurrentlyInsideScreenState extends State<CurrentlyInsideScreen> {
//   final CurrentlyInsideService _service = CurrentlyInsideService(
//     baseUrl: 'http://143.110.185.182:8070', // Replace with your actual base URL
//   );
//   late Future<List<CurrentlyInsideVisitor>> _currentlyInsideVisitorsFuture;

//   @override
//   void initState() {
//     super.initState();
//     _currentlyInsideVisitorsFuture = _service.fetchCurrentlyInsideVisitors();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Currently Inside Visitors'),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: FutureBuilder<List<CurrentlyInsideVisitor>>(
//           future: _currentlyInsideVisitorsFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return Center(child: Text('Error: ${snapshot.error}'));
//             } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//               return const Center(child: Text('No visitors currently inside'));
//             } else {
//               // Filter visitors with status "mark_in"
//               final approvedVisitors = snapshot.data!
//                   .where((visitor) => visitor.status.toLowerCase() == 'mark_in')
//                   .toList();
              
//               if (approvedVisitors.isEmpty) {
//                 return const Center(child: Text('No approved visitors currently inside'));
//               }

//               return ListView.builder(
//                 itemCount: approvedVisitors.length,
//                 itemBuilder: (context, index) {
//                   return _CurrentlyInsideVisitorCard(visitor: approvedVisitors[index]);
//                 },
//               );
//             }
//           },
//         ),
//       ),
//     );
//   }
// }

// class _CurrentlyInsideVisitorCard extends StatelessWidget {
//   final CurrentlyInsideVisitor visitor;

//   const _CurrentlyInsideVisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visitor.visitNo,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Chip(
//                   label: const Text('Inside'),
//                   backgroundColor: Colors.blue.withOpacity(0.2),
//                   labelStyle: const TextStyle(color: Colors.blue),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text('Name: ${visitor.visitorName}'),
//             Text('Mobile: ${visitor.mobile}'),
//             Text('Entry Time: ${visitor.intime}'),
//             Text('Purpose: ${visitor.purpose}'),
//             if (visitor.personToVisit != null && visitor.personToVisit!.isNotEmpty)
//               Text('Meeting: ${visitor.personToVisit}'),
//             if (visitor.roomName != null && visitor.roomName!.isNotEmpty)
//               Text('Room: ${visitor.roomName}'),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }