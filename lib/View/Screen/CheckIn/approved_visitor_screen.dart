import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:visitor_management_system/Model/approved_visitor_model.dart';
import 'package:visitor_management_system/Services/approved_visitor_service.dart';

class ApprovedVisitorScreen extends StatefulWidget {
  const ApprovedVisitorScreen({super.key});

  @override
  State<ApprovedVisitorScreen> createState() => _ApprovedVisitorScreenState();
}

class _ApprovedVisitorScreenState extends State<ApprovedVisitorScreen> {
  final ApprovedVisitorService _service = ApprovedVisitorService();
  bool _isLoading = false;
  List<ApprovedVisitor> _allVisitors = [];
  List<ApprovedVisitor> _displayedVisitors = [];

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    print('[DEBUG] Loading visitors...');
    setState(() => _isLoading = true);
    try {
      final response = await _service.fetchApprovedVisitors();
      print('[DEBUG] Received ${response.entries.length} visitors');
      
      setState(() {
        _allVisitors = response.entries;
        _displayedVisitors = List.from(_allVisitors);
        _isLoading = false;
      });
      print('[DEBUG] Visitors loaded successfully');
    } catch (e) {
      print('[ERROR] Error loading visitors: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading visitors: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _updateVisitorStatus(int visitorId, String? inTime, String? newStatus) {
    print('[DEBUG] Updating visitor $visitorId with inTime: $inTime, status: $newStatus');
    setState(() {
      _allVisitors = _allVisitors.map((visitor) {
        if (visitor.id == visitorId) {
          return _createUpdatedVisitor(visitor, inTime, newStatus);
        }
        return visitor;
      }).toList();

      _displayedVisitors = _displayedVisitors.map((visitor) {
        if (visitor.id == visitorId) {
          return _createUpdatedVisitor(visitor, inTime, newStatus);
        }
        return visitor;
      }).toList();
    });
  }

  ApprovedVisitor _createUpdatedVisitor(
    ApprovedVisitor visitor, 
    String? inTime,
    String? newStatus,
  ) {
    return ApprovedVisitor(
      id: visitor.id,
      visitNo: visitor.visitNo,
      visitorName: visitor.visitorName,
      mobile: visitor.mobile,
      email: visitor.email,
      visitorPassNo: visitor.visitorPassNo,
      inTime: inTime ?? visitor.inTime,
      outTime: visitor.outTime,
      personToVisit: visitor.personToVisit,
      roomName: visitor.roomName,
      status: newStatus ?? visitor.status,
      noOfPerson: visitor.noOfPerson,
      vehicleNo: visitor.vehicleNo,
      photoUrl: visitor.photoUrl,
    );
  }

  String _getProperPhotoUrl(String photoUrl) {
    if (photoUrl.startsWith('/web/image')) {
      return 'http://143.110.185.182:8070$photoUrl';
    }
    return photoUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approved Visitors'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitors,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _displayedVisitors.isEmpty
              ? const Center(child: Text('No approved visitors found'))
              : RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _displayedVisitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _displayedVisitors[index];
                      final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
                      
                      return GestureDetector(
                        onTap: () => _showVisitorActionsPopup(context, visitor),
                        child: _buildVisitorCard(visitor, isMarkedIn),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildVisitorCard(ApprovedVisitor visitor, bool isMarkedIn) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                shape: BoxShape.circle,
                image: visitor.photoUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(_getProperPhotoUrl(visitor.photoUrl)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: visitor.photoUrl.isEmpty
                  ? const Icon(Icons.person, size: 30)
                  : null,
            ),
            const SizedBox(width: 12),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visitor.visitorName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Visit #${visitor.visitNo}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Meeting: ${visitor.personToVisit} (${visitor.roomName})',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(isMarkedIn),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(isMarkedIn),
                      style: TextStyle(
                        color: _getStatusTextColor(isMarkedIn),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
                    _buildTimeText('In: ${visitor.inTime}'),
                ],
              ),
            ),
            
            Icon(
              isMarkedIn ? Icons.login : Icons.how_to_reg,
              color: isMarkedIn ? Colors.blue : Colors.orange,
              size: 30,
            ),
          ],
        ),
      ),
    );
  }

  void _showVisitorActionsPopup(BuildContext context, ApprovedVisitor visitor) {
    final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(visitor.visitorName),
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: () => _printVisitorPass(visitor),
            )
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Visit #${visitor.visitNo}'),
            Text('Mobile: ${visitor.mobile}'),
            Text('Meeting: ${visitor.personToVisit} (${visitor.roomName})'),
            const SizedBox(height: 10),
            Text('Status: ${_getStatusText(isMarkedIn)}'),
            if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
              _buildTimeText('In: ${visitor.inTime}'),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isMarkedIn
                  ? Colors.green
                  : const Color(0xFF006E80),
            ),
            onPressed: !isMarkedIn && !_isLoading
                ? () => _markVisitorIn(visitor)
                : null,
            child: Text(
              isMarkedIn ? 'Already Marked In' : 'Mark In',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _markVisitorIn(ApprovedVisitor visitor) async {
    if (_isLoading) return;
    print('[DEBUG] Marking visitor ${visitor.id} in...');
    
    setState(() => _isLoading = true);
    try {
      final result = await _service.markVisitorIn(visitor.id);
      
      if (result['success'] == true) {
        _updateVisitorStatus(
          visitor.id, 
          result['intime']?.toString() ?? DateTime.now().toString(),
          'mark_in',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Visitor marked in successfully'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('[ERROR] Error marking visitor in: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  Future<void> _printVisitorPass(ApprovedVisitor visitor) async {
    if (_isLoading) return;
    print('[DEBUG] Printing visitor pass for ${visitor.id}...');
    
    setState(() => _isLoading = true);
    try {
      final result = await _service.printVisitorPass(visitor.id);
      
      if (result['success'] == true && result.containsKey('pdfData')) {
        // Save PDF to temporary file and open it
        final bytes = result['pdfData'] as List<int>;
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/visitor_pass_${visitor.visitNo}.pdf');
        await file.writeAsBytes(bytes);
        
        // Open the PDF file
        await OpenFile.open(file.path);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visitor pass printed successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to print visitor pass'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('[ERROR] Error printing visitor pass: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(bool isMarkedIn) {
    if (isMarkedIn) return Colors.green[100]!;
    return Colors.blue[100]!;
  }

  Color _getStatusTextColor(bool isMarkedIn) {
    if (isMarkedIn) return Colors.green[800]!;
    return Colors.blue[800]!;
  }

  String _getStatusText(bool isMarkedIn) {
    if (isMarkedIn) return 'Checked In';
    return 'Approved';
  }

  Widget _buildTimeText(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 12,
      ),
    );
  }
} 



















// // // //api is working with approved visitors, markin data is storing in the backend----without print api-------------------
// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Model/approved_visitor_model.dart';
// import 'package:visitor_management_system/Services/approved_visitor_service.dart';

// class ApprovedVisitorScreen extends StatefulWidget {
//   const ApprovedVisitorScreen({super.key});

//   @override
//   State<ApprovedVisitorScreen> createState() => _ApprovedVisitorScreenState();
// }

// class _ApprovedVisitorScreenState extends State<ApprovedVisitorScreen> {
//   final ApprovedVisitorService _service = ApprovedVisitorService();
//   bool _isLoading = false;
//   List<ApprovedVisitor> _allVisitors = [];
//   List<ApprovedVisitor> _displayedVisitors = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   Future<void> _loadVisitors() async {
//     print('[DEBUG] Loading visitors...');
//     setState(() => _isLoading = true);
//     try {
//       final response = await _service.fetchApprovedVisitors();
//       print('[DEBUG] Received ${response.entries.length} visitors');
      
//       setState(() {
//         _allVisitors = response.entries;
//         _displayedVisitors = List.from(_allVisitors);
//         _isLoading = false;
//       });
//       print('[DEBUG] Visitors loaded successfully');
//     } catch (e) {
//       print('[ERROR] Error loading visitors: $e');
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error loading visitors: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _updateVisitorStatus(int visitorId, String? inTime, String? newStatus) {
//     print('[DEBUG] Updating visitor $visitorId with inTime: $inTime, status: $newStatus');
//     setState(() {
//       _allVisitors = _allVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, inTime, newStatus);
//         }
//         return visitor;
//       }).toList();

//       _displayedVisitors = _displayedVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, inTime, newStatus);
//         }
//         return visitor;
//       }).toList();
//     });
//   }

//   ApprovedVisitor _createUpdatedVisitor(
//     ApprovedVisitor visitor, 
//     String? inTime,
//     String? newStatus,
//   ) {
//     return ApprovedVisitor(
//       id: visitor.id,
//       visitNo: visitor.visitNo,
//       visitorName: visitor.visitorName,
//       mobile: visitor.mobile,
//       email: visitor.email,
//       visitorPassNo: visitor.visitorPassNo,
//       inTime: inTime ?? visitor.inTime,
//       outTime: visitor.outTime,
//       personToVisit: visitor.personToVisit,
//       roomName: visitor.roomName,
//       status: newStatus ?? visitor.status,
//       noOfPerson: visitor.noOfPerson,
//       vehicleNo: visitor.vehicleNo,
//       photoUrl: visitor.photoUrl,
//     );
//   }

//   String _getProperPhotoUrl(String photoUrl) {
//     if (photoUrl.startsWith('/web/image')) {
//       return 'http://143.110.185.182:8070$photoUrl';
//     }
//     return photoUrl;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Approved Visitors'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadVisitors,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _displayedVisitors.isEmpty
//               ? const Center(child: Text('No approved visitors found'))
//               : RefreshIndicator(
//                   onRefresh: _loadVisitors,
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _displayedVisitors.length,
//                     itemBuilder: (context, index) {
//                       final visitor = _displayedVisitors[index];
//                       final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
                      
//                       return GestureDetector(
//                         onTap: () => _showVisitorActionsPopup(context, visitor),
//                         child: _buildVisitorCard(visitor, isMarkedIn),
//                       );
//                     },
//                   ),
//                 ),
//     );
//   }

//   Widget _buildVisitorCard(ApprovedVisitor visitor, bool isMarkedIn) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           children: [
//             Container(
//               width: 50,
//               height: 50,
//               decoration: BoxDecoration(
//                 color: Colors.blue[100],
//                 shape: BoxShape.circle,
//                 image: visitor.photoUrl.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(_getProperPhotoUrl(visitor.photoUrl)),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: visitor.photoUrl.isEmpty
//                   ? const Icon(Icons.person, size: 30)
//                   : null,
//             ),
//             const SizedBox(width: 12),
            
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     visitor.visitorName,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   Text(
//                     'Visit #${visitor.visitNo}',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: 14,
//                     ),
//                   ),
//                   Text(
//                     'Meeting: ${visitor.personToVisit} (${visitor.roomName})',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(isMarkedIn),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       _getStatusText(isMarkedIn),
//                       style: TextStyle(
//                         color: _getStatusTextColor(isMarkedIn),
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                   if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
//                     _buildTimeText('In: ${visitor.inTime}'),
//                 ],
//               ),
//             ),
            
//             Icon(
//               isMarkedIn ? Icons.login : Icons.how_to_reg,
//               color: isMarkedIn ? Colors.blue : Colors.orange,
//               size: 30,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showVisitorActionsPopup(BuildContext context, ApprovedVisitor visitor) {
//     final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
    
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(visitor.visitorName),
//             IconButton(
//               icon: const Icon(Icons.print),
//               onPressed: () {
//               // Add your API call for printing here
//               print('[DEBUG] Print button pressed for ${visitor.visitorName}');
//               // You can call your print API function here
//               // _printVisitorPass(visitor);
//             },
//             )
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Visit #${visitor.visitNo}'),
//             Text('Mobile: ${visitor.mobile}'),
//             Text('Meeting: ${visitor.personToVisit} (${visitor.roomName})'),
//             const SizedBox(height: 10),
//             Text('Status: ${_getStatusText(isMarkedIn)}'),
//             if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
//               _buildTimeText('In: ${visitor.inTime}'),
//           ],
//         ),
//         actions: [
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: isMarkedIn
//                   ? Colors.green
//                   : const Color(0xFF006E80),
//             ),
//             onPressed: !isMarkedIn && !_isLoading
//                 ? () => _markVisitorIn(visitor)
//                 : null,
//             child: Text(
//               isMarkedIn ? 'Already Marked In' : 'Mark In',
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
          
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _markVisitorIn(ApprovedVisitor visitor) async {
//     if (_isLoading) return;
//     print('[DEBUG] Marking visitor ${visitor.id} in...');
    
//     setState(() => _isLoading = true);
//     try {
//       final result = await _service.markVisitorIn(visitor.id);
      
//       if (result['success'] == true) {
//         _updateVisitorStatus(
//           visitor.id, 
//           result['intime']?.toString() ?? DateTime.now().toString(),
//           'mark_in',
//         );
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'Visitor marked in successfully'),
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor in: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString()}'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 2),
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//       Navigator.pop(context);
//     }
//   }

//   Color _getStatusColor(bool isMarkedIn) {
//     if (isMarkedIn) return Colors.green[100]!;
//     return Colors.blue[100]!;
//   }

//   Color _getStatusTextColor(bool isMarkedIn) {
//     if (isMarkedIn) return Colors.green[800]!;
//     return Colors.blue[800]!;
//   }

//   String _getStatusText(bool isMarkedIn) {
//     if (isMarkedIn) return 'Checked In';
//     return 'Approved';
//   }

//   Widget _buildTimeText(String text) {
//     return Text(
//       text,
//       style: TextStyle(
//         color: Colors.grey[600],
//         fontSize: 12,
//       ),
//     );
//   }
// }














// // // //api is working with approved visitors, markin data is storing in the backend-----------------------
// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Model/approved_visitor_model.dart';
// import 'package:visitor_management_system/Services/approved_visitor_service.dart';

// class ApprovedVisitorScreen extends StatefulWidget {
//   const ApprovedVisitorScreen({super.key});

//   @override
//   State<ApprovedVisitorScreen> createState() => _ApprovedVisitorScreenState();
// }

// class _ApprovedVisitorScreenState extends State<ApprovedVisitorScreen> {
//   final ApprovedVisitorService _service = ApprovedVisitorService();
//   bool _isLoading = false;
//   List<ApprovedVisitor> _allVisitors = [];
//   List<ApprovedVisitor> _displayedVisitors = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   Future<void> _loadVisitors() async {
//     print('[DEBUG] Loading visitors...');
//     setState(() => _isLoading = true);
//     try {
//       final response = await _service.fetchApprovedVisitors();
//       print('[DEBUG] Received ${response.entries.length} visitors');
      
//       setState(() {
//         _allVisitors = response.entries;
//         _displayedVisitors = List.from(_allVisitors);
//         _isLoading = false;
//       });
//       print('[DEBUG] Visitors loaded successfully');
//     } catch (e) {
//       print('[ERROR] Error loading visitors: $e');
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error loading visitors: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _updateVisitorStatus(int visitorId, String? inTime, String? newStatus) {
//     print('[DEBUG] Updating visitor $visitorId with inTime: $inTime, status: $newStatus');
//     setState(() {
//       _allVisitors = _allVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, inTime, newStatus);
//         }
//         return visitor;
//       }).toList();

//       _displayedVisitors = _displayedVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, inTime, newStatus);
//         }
//         return visitor;
//       }).toList();
//     });
//   }

//   ApprovedVisitor _createUpdatedVisitor(
//     ApprovedVisitor visitor, 
//     String? inTime,
//     String? newStatus,
//   ) {
//     return ApprovedVisitor(
//       id: visitor.id,
//       visitNo: visitor.visitNo,
//       visitorName: visitor.visitorName,
//       mobile: visitor.mobile,
//       email: visitor.email,
//       visitorPassNo: visitor.visitorPassNo,
//       inTime: inTime ?? visitor.inTime,
//       outTime: visitor.outTime,
//       personToVisit: visitor.personToVisit,
//       roomName: visitor.roomName,
//       status: newStatus ?? visitor.status,
//       noOfPerson: visitor.noOfPerson,
//       vehicleNo: visitor.vehicleNo,
//       photoUrl: visitor.photoUrl,
//     );
//   }

//   String _getProperPhotoUrl(String photoUrl) {
//     if (photoUrl.startsWith('/web/image')) {
//       return 'http://143.110.185.182:8070$photoUrl';
//     }
//     return photoUrl;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Approved Visitors'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadVisitors,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _displayedVisitors.isEmpty
//               ? const Center(child: Text('No approved visitors found'))
//               : RefreshIndicator(
//                   onRefresh: _loadVisitors,
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _displayedVisitors.length,
//                     itemBuilder: (context, index) {
//                       final visitor = _displayedVisitors[index];
//                       final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
                      
//                       return GestureDetector(
//                         onTap: () => _showVisitorActionsPopup(context, visitor),
//                         child: _buildVisitorCard(visitor, isMarkedIn),
//                       );
//                     },
//                   ),
//                 ),
//     );
//   }

//   Widget _buildVisitorCard(ApprovedVisitor visitor, bool isMarkedIn) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           children: [
//             Container(
//               width: 50,
//               height: 50,
//               decoration: BoxDecoration(
//                 color: Colors.blue[100],
//                 shape: BoxShape.circle,
//                 image: visitor.photoUrl.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(_getProperPhotoUrl(visitor.photoUrl)),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: visitor.photoUrl.isEmpty
//                   ? const Icon(Icons.person, size: 30)
//                   : null,
//             ),
//             const SizedBox(width: 12),
            
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     visitor.visitorName,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   Text(
//                     'Visit #${visitor.visitNo}',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: 14,
//                     ),
//                   ),
//                   Text(
//                     'Meeting: ${visitor.personToVisit} (${visitor.roomName})',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(isMarkedIn),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       _getStatusText(isMarkedIn),
//                       style: TextStyle(
//                         color: _getStatusTextColor(isMarkedIn),
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                   if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
//                     _buildTimeText('In: ${visitor.inTime}'),
//                 ],
//               ),
//             ),
            
//             Icon(
//               isMarkedIn ? Icons.login : Icons.how_to_reg,
//               color: isMarkedIn ? Colors.blue : Colors.orange,
//               size: 30,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showVisitorActionsPopup(BuildContext context, ApprovedVisitor visitor) {
//     final isMarkedIn = visitor.status?.toLowerCase() == 'mark_in';
    
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(visitor.visitorName),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Visit #${visitor.visitNo}'),
//             Text('Mobile: ${visitor.mobile}'),
//             Text('Meeting: ${visitor.personToVisit} (${visitor.roomName})'),
//             const SizedBox(height: 10),
//             Text('Status: ${_getStatusText(isMarkedIn)}'),
//             if (visitor.inTime != null && visitor.inTime!.isNotEmpty) 
//               _buildTimeText('In: ${visitor.inTime}'),
//           ],
//         ),
//         actions: [
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: isMarkedIn
//                   ? Colors.green
//                   : const Color(0xFF006E80),
//             ),
//             onPressed: !isMarkedIn && !_isLoading
//                 ? () => _markVisitorIn(visitor)
//                 : null,
//             child: Text(
//               isMarkedIn ? 'Already Marked In' : 'Mark In',
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
          
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _markVisitorIn(ApprovedVisitor visitor) async {
//     if (_isLoading) return;
//     print('[DEBUG] Marking visitor ${visitor.id} in...');
    
//     setState(() => _isLoading = true);
//     try {
//       final result = await _service.markVisitorIn(visitor.id);
      
//       if (result['success'] == true) {
//         _updateVisitorStatus(
//           visitor.id, 
//           result['intime']?.toString() ?? DateTime.now().toString(),
//           'mark_in',
//         );
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'Visitor marked in successfully'),
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor in: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString()}'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 2),
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//       Navigator.pop(context);
//     }
//   }

//   Color _getStatusColor(bool isMarkedIn) {
//     if (isMarkedIn) return Colors.green[100]!;
//     return Colors.blue[100]!;
//   }

//   Color _getStatusTextColor(bool isMarkedIn) {
//     if (isMarkedIn) return Colors.green[800]!;
//     return Colors.blue[800]!;
//   }

//   String _getStatusText(bool isMarkedIn) {
//     if (isMarkedIn) return 'Checked In';
//     return 'Approved';
//   }

//   Widget _buildTimeText(String text) {
//     return Text(
//       text,
//       style: TextStyle(
//         color: Colors.grey[600],
//         fontSize: 12,
//       ),
//     );
//   }
// }

