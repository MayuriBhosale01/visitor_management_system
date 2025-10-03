import 'package:flutter/material.dart';
import 'package:visitor_management_system/Model/markout_visitor_model.dart';
import 'package:visitor_management_system/Services/markout_visitor_service.dart';

class MarkoutVisitorScreen extends StatefulWidget {
  const MarkoutVisitorScreen({super.key});

  @override
  State<MarkoutVisitorScreen> createState() => _MarkoutVisitorScreenState();
}

class _MarkoutVisitorScreenState extends State<MarkoutVisitorScreen> {
  final MarkoutVisitorService _service = MarkoutVisitorService();
  bool _isLoading = false;
  List<MarkoutVisitor> _allVisitors = [];
  List<MarkoutVisitor> _displayedVisitors = [];

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    print('[DEBUG] Loading visitors for markout...');
    setState(() => _isLoading = true);
    try {
      final response = await _service.fetchMarkoutVisitors();
      print('[DEBUG] Received ${response.entries.length} visitors for markout');
      
      setState(() {
        _allVisitors = response.entries;
        _displayedVisitors = List.from(_allVisitors);
        _isLoading = false;
      });
      print('[DEBUG] Markout visitors loaded successfully');
    } catch (e) {
      print('[ERROR] Error loading markout visitors: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading visitors: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _updateVisitorStatus(int visitorId, String? outTime, String? newStatus) {
    print('[DEBUG] Updating visitor $visitorId with outTime: $outTime, status: $newStatus');
    setState(() {
      _allVisitors = _allVisitors.map((visitor) {
        if (visitor.id == visitorId) {
          return _createUpdatedVisitor(visitor, outTime, newStatus);
        }
        return visitor;
      }).toList();

      _displayedVisitors = _displayedVisitors.map((visitor) {
        if (visitor.id == visitorId) {
          return _createUpdatedVisitor(visitor, outTime, newStatus);
        }
        return visitor;
      }).toList();
    });
  }

  MarkoutVisitor _createUpdatedVisitor(
    MarkoutVisitor visitor, 
    String? outTime,
    String? newStatus,
  ) {
    return MarkoutVisitor(
      id: visitor.id,
      visitNo: visitor.visitNo,
      visitorName: visitor.visitorName,
      mobile: visitor.mobile,
      email: visitor.email,
      visitorPassNo: visitor.visitorPassNo,
      inTime: visitor.inTime,
      outTime: outTime ?? visitor.outTime,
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
        title: const Text('Mark Out Visitors'),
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
              ? const Center(child: Text('No visitors available for mark out'))
              : RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _displayedVisitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _displayedVisitors[index];
                      final isMarkedIn = visitor.status.toLowerCase() == 'in'; // Changed from 'mark_in' to 'in'
                      
                      return GestureDetector(
                        onTap: () => _showVisitorActionsPopup(context, visitor),
                        child: _buildVisitorCard(visitor, isMarkedIn),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildVisitorCard(MarkoutVisitor visitor, bool isMarkedIn) {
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
              Icons.logout,
              color: isMarkedIn ? Colors.blue : Colors.grey,
              size: 30,
            ),
          ],
        ),
      ),
    );
  }

  void _showVisitorActionsPopup(BuildContext context, MarkoutVisitor visitor) {
    final isMarkedIn = visitor.status.toLowerCase() == 'in'; // Changed from 'mark_in' to 'in'
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(visitor.visitorName),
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
              backgroundColor: Colors.red[400],
            ),
            onPressed: isMarkedIn && !_isLoading
                ? () => _markVisitorOut(visitor)
                : null,
            child: const Text(
              'Mark Out',
              style: TextStyle(color: Colors.white),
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

  Future<void> _markVisitorOut(MarkoutVisitor visitor) async {
    if (_isLoading) return;
    print('[DEBUG] Marking visitor ${visitor.id} out...');
    
    setState(() => _isLoading = true);
    try {
      final result = await _service.markVisitorOut(visitor.id);
      
      if (result['success'] == true) {
        _updateVisitorStatus(
          visitor.id, 
          result['outtime']?.toString() ?? DateTime.now().toString(),
          'out', // Changed from 'mark_out' to 'out'
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Visitor marked out successfully'),
            duration: const Duration(seconds: 2),
          ),
        );
        
        // Refresh the list after marking out
        _loadVisitors();
      }
    } catch (e) {
      print('[ERROR] Error marking visitor out: $e');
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

  Color _getStatusColor(bool isMarkedIn) {
    if (isMarkedIn) return Colors.green[100]!;
    return Colors.grey[300]!;
  }

  Color _getStatusTextColor(bool isMarkedIn) {
    if (isMarkedIn) return Colors.green[800]!;
    return Colors.grey[800]!;
  }

  String _getStatusText(bool isMarkedIn) {
    if (isMarkedIn) return 'Checked In';
    return 'Not Available';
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











// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Model/markout_visitor_model.dart';
// import 'package:visitor_management_system/Services/markout_visitor_service.dart';

// class MarkoutVisitorScreen extends StatefulWidget {
//   const MarkoutVisitorScreen({super.key});

//   @override
//   State<MarkoutVisitorScreen> createState() => _MarkoutVisitorScreenState();
// }

// class _MarkoutVisitorScreenState extends State<MarkoutVisitorScreen> {
//   final MarkoutVisitorService _service = MarkoutVisitorService();
//   bool _isLoading = false;
//   List<MarkoutVisitor> _allVisitors = [];
//   List<MarkoutVisitor> _displayedVisitors = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   Future<void> _loadVisitors() async {
//     print('[DEBUG] Loading visitors for markout...');
//     setState(() => _isLoading = true);
//     try {
//       final response = await _service.fetchMarkoutVisitors();
//       print('[DEBUG] Received ${response.entries.length} visitors for markout');
      
//       setState(() {
//         _allVisitors = response.entries;
//         _displayedVisitors = List.from(_allVisitors);
//         _isLoading = false;
//       });
//       print('[DEBUG] Markout visitors loaded successfully');
//     } catch (e) {
//       print('[ERROR] Error loading markout visitors: $e');
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error loading visitors: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _updateVisitorStatus(int visitorId, String? outTime, String? newStatus) {
//     print('[DEBUG] Updating visitor $visitorId with outTime: $outTime, status: $newStatus');
//     setState(() {
//       _allVisitors = _allVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, outTime, newStatus);
//         }
//         return visitor;
//       }).toList();

//       _displayedVisitors = _displayedVisitors.map((visitor) {
//         if (visitor.id == visitorId) {
//           return _createUpdatedVisitor(visitor, outTime, newStatus);
//         }
//         return visitor;
//       }).toList();
//     });
//   }

//   MarkoutVisitor _createUpdatedVisitor(
//     MarkoutVisitor visitor, 
//     String? outTime,
//     String? newStatus,
//   ) {
//     return MarkoutVisitor(
//       id: visitor.id,
//       visitNo: visitor.visitNo,
//       visitorName: visitor.visitorName,
//       mobile: visitor.mobile,
//       email: visitor.email,
//       visitorPassNo: visitor.visitorPassNo,
//       inTime: visitor.inTime,
//       outTime: outTime ?? visitor.outTime,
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
//         title: const Text('Mark Out Visitors'),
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
//               ? const Center(child: Text('No visitors available for mark out'))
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

//   Widget _buildVisitorCard(MarkoutVisitor visitor, bool isMarkedIn) {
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
//               Icons.logout,
//               color: isMarkedIn ? Colors.blue : Colors.grey,
//               size: 30,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showVisitorActionsPopup(BuildContext context, MarkoutVisitor visitor) {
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
//               backgroundColor: Colors.red[400],
//             ),
//             onPressed: isMarkedIn && !_isLoading
//                 ? () => _markVisitorOut(visitor)
//                 : null,
//             child: const Text(
//               'Mark Out',
//               style: TextStyle(color: Colors.white),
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

//   Future<void> _markVisitorOut(MarkoutVisitor visitor) async {
//     if (_isLoading) return;
//     print('[DEBUG] Marking visitor ${visitor.id} out...');
    
//     setState(() => _isLoading = true);
//     try {
//       final result = await _service.markVisitorOut(visitor.id);
      
//       if (result['success'] == true) {
//         _updateVisitorStatus(
//           visitor.id, 
//           result['outtime']?.toString() ?? DateTime.now().toString(),
//           'mark_out',
//         );
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'Visitor marked out successfully'),
//             duration: const Duration(seconds: 2),
//           ),
//         );
        
//         // Refresh the list after marking out
//         _loadVisitors();
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor out: $e');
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
//     return Colors.grey[300]!;
//   }

//   Color _getStatusTextColor(bool isMarkedIn) {
//     if (isMarkedIn) return Colors.green[800]!;
//     return Colors.grey[800]!;
//   }

//   String _getStatusText(bool isMarkedIn) {
//     if (isMarkedIn) return 'Checked In';
//     return 'Not Available';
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