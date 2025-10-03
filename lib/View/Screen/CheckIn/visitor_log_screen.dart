//api is working and visitor log is also properly working-----------------------------------
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:visitor_management_system/Model/visitor_log_model.dart';
import 'package:visitor_management_system/Services/visitor_log_service.dart';

class VisitorLogScreen extends StatefulWidget {
  final String baseUrl;
  const VisitorLogScreen({super.key, required this.baseUrl});

  @override
  State<VisitorLogScreen> createState() => _VisitorLogScreenState();
}

class _VisitorLogScreenState extends State<VisitorLogScreen> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedFilter;
  late VisitorLogService _service;
  bool _isLoading = true;
  List<VisitorLog> _allVisitors = [];
  List<VisitorLog> _filteredVisitors = [];

  @override
  void initState() {
    super.initState();
    _service = VisitorLogService(baseUrl: widget.baseUrl);
    _loadVisitorLogs();
    _searchController.addListener(_filterVisitors);
  }

  Future<void> _loadVisitorLogs() async {
    setState(() => _isLoading = true);
    
    try {
      final visitors = await _service.fetchVisitorLogs();
      // Filter to only include visitors with both check-in and check-out times
      final completeVisitors = visitors.where((visitor) => visitor.checkOut != null).toList();

      // Sort by check-out time in descending order (most recent first)
      completeVisitors.sort((a, b) => b.checkOut!.compareTo(a.checkOut!));
      
      setState(() {
        _allVisitors = completeVisitors;
        _filteredVisitors = completeVisitors;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _loadVisitorLogs,
          ),
        ),
      );
    }
  }

  void _filterVisitors() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredVisitors = _allVisitors.where((visitor) {
        final matchesName = visitor.name.toLowerCase().contains(query);
        final matchesDate = _matchesDateRange(visitor.checkIn);
        return matchesName && matchesDate;
      }).toList();
    });
  }

  bool _matchesDateRange(DateTime checkIn) {
    if (_selectedFilter == null && _startDate == null && _endDate == null) return true;
    
    final checkInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
    
    if (_startDate != null && _endDate != null) {
      final endDate = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
      return checkInDate.isAfter(_startDate!) && checkInDate.isBefore(endDate);
    }
    
    switch (_selectedFilter) {
      case 'Today':
        final today = DateTime.now();
        return checkInDate.year == today.year &&
            checkInDate.month == today.month &&
            checkInDate.day == today.day;
      case 'Yesterday':
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        return checkInDate.year == yesterday.year &&
            checkInDate.month == yesterday.month &&
            checkInDate.day == yesterday.day;
      case 'This Week':
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return checkInDate.isAfter(startOfWeek) && checkInDate.isBefore(endOfWeek);
      default:
        return true;
    }
  }

  Future<void> _showFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Date'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Today'),
                onTap: () {
                  setState(() {
                    _selectedFilter = 'Today';
                    _startDate = null;
                    _endDate = null;
                  });
                  _filterVisitors();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Yesterday'),
                onTap: () {
                  setState(() {
                    _selectedFilter = 'Yesterday';
                    _startDate = null;
                    _endDate = null;
                  });
                  _filterVisitors();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('This Week'),
                onTap: () {
                  setState(() {
                    _selectedFilter = 'This Week';
                    _startDate = null;
                    _endDate = null;
                  });
                  _filterVisitors();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Custom Range'),
                onTap: () async {
                  final DateTimeRange? picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2025, 1, 1),
                    lastDate: DateTime(2025, 12, 31),
                    initialDateRange: _startDate != null && _endDate != null
                        ? DateTimeRange(start: _startDate!, end: _endDate!)
                        : null,
                  );
                  if (picked != null) {
                    setState(() {
                      _startDate = picked.start;
                      _endDate = picked.end;
                      _selectedFilter = null;
                    });
                    _filterVisitors();
                  }
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedFilter = null;
                _startDate = null;
                _endDate = null;
              });
              _filterVisitors();
              Navigator.pop(context);
            },
            child: const Text('Clear Filter'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  String _calculateDuration(DateTime checkIn, DateTime checkOut) {
    final duration = checkOut.difference(checkIn);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitor Log'),
        backgroundColor: const Color(0xFF006E80),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitorLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by visitor name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showFilterDialog,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredVisitors.isEmpty
                    ? const Center(child: Text('No completed visits found'))
                    : RefreshIndicator(
                        onRefresh: _loadVisitorLogs,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredVisitors.length,
                          itemBuilder: (context, index) {
                            final visitor = _filteredVisitors[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      visitor.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    //Text('Visit #${visitor.visitNo}'),
                                    const SizedBox(height: 12),
                                    _buildDetailRow(
                                      'Check-in Time',
                                      _formatTime(visitor.checkIn),
                                    ),
                                    _buildDetailRow(
                                      'Check-out Time',
                                      _formatTime(visitor.checkOut!),
                                    ),
                                    _buildDetailRow(
                                      'Duration',
                                      _calculateDuration(visitor.checkIn, visitor.checkOut!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}














//api is working and visitor log is also properly working-----------------------------------
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:visitor_management_system/Model/visitor_log_model.dart';
// import 'package:visitor_management_system/Services/visitor_log_service.dart';

// class VisitorLogScreen extends StatefulWidget {
//   final String baseUrl;
//   const VisitorLogScreen({super.key, required this.baseUrl});

//   @override
//   State<VisitorLogScreen> createState() => _VisitorLogScreenState();
// }

// class _VisitorLogScreenState extends State<VisitorLogScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _selectedFilter;
//   late VisitorLogService _service;
//   bool _isLoading = true;
//   List<VisitorLog> _allVisitors = [];
//   List<VisitorLog> _filteredVisitors = [];

//   @override
//   void initState() {
//     super.initState();
//     _service = VisitorLogService(baseUrl: widget.baseUrl);
//     _loadVisitorLogs();
//     _searchController.addListener(_filterVisitors);
//   }

//   Future<void> _loadVisitorLogs() async {
//     setState(() => _isLoading = true);
    
//     try {
//       final visitors = await _service.fetchVisitorLogs();
//       // Filter to only include visitors with both check-in and check-out times
//       final completeVisitors = visitors.where((visitor) => visitor.checkOut != null).toList();
      
//       setState(() {
//         _allVisitors = completeVisitors;
//         _filteredVisitors = completeVisitors;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 5),
//           action: SnackBarAction(
//             label: 'Retry',
//             onPressed: _loadVisitorLogs,
//           ),
//         ),
//       );
//     }
//   }

//   void _filterVisitors() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredVisitors = _allVisitors.where((visitor) {
//         final matchesName = visitor.name.toLowerCase().contains(query);
//         final matchesDate = _matchesDateRange(visitor.checkIn);
//         return matchesName && matchesDate;
//       }).toList();
//     });
//   }

//   bool _matchesDateRange(DateTime checkIn) {
//     if (_selectedFilter == null && _startDate == null && _endDate == null) return true;
    
//     final checkInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
    
//     if (_startDate != null && _endDate != null) {
//       final endDate = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
//       return checkInDate.isAfter(_startDate!) && checkInDate.isBefore(endDate);
//     }
    
//     switch (_selectedFilter) {
//       case 'Today':
//         final today = DateTime.now();
//         return checkInDate.year == today.year &&
//             checkInDate.month == today.month &&
//             checkInDate.day == today.day;
//       case 'Yesterday':
//         final yesterday = DateTime.now().subtract(const Duration(days: 1));
//         return checkInDate.year == yesterday.year &&
//             checkInDate.month == yesterday.month &&
//             checkInDate.day == yesterday.day;
//       case 'This Week':
//         final now = DateTime.now();
//         final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
//         final endOfWeek = startOfWeek.add(const Duration(days: 6));
//         return checkInDate.isAfter(startOfWeek) && checkInDate.isBefore(endOfWeek);
//       default:
//         return true;
//     }
//   }

//   Future<void> _showFilterDialog() async {
//     await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Filter by Date'),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               ListTile(
//                 title: const Text('Today'),
//                 onTap: () {
//                   setState(() {
//                     _selectedFilter = 'Today';
//                     _startDate = null;
//                     _endDate = null;
//                   });
//                   _filterVisitors();
//                   Navigator.pop(context);
//                 },
//               ),
//               ListTile(
//                 title: const Text('Yesterday'),
//                 onTap: () {
//                   setState(() {
//                     _selectedFilter = 'Yesterday';
//                     _startDate = null;
//                     _endDate = null;
//                   });
//                   _filterVisitors();
//                   Navigator.pop(context);
//                 },
//               ),
//               ListTile(
//                 title: const Text('This Week'),
//                 onTap: () {
//                   setState(() {
//                     _selectedFilter = 'This Week';
//                     _startDate = null;
//                     _endDate = null;
//                   });
//                   _filterVisitors();
//                   Navigator.pop(context);
//                 },
//               ),
//               ListTile(
//                 title: const Text('Custom Range'),
//                 onTap: () async {
//                   final DateTimeRange? picked = await showDateRangePicker(
//                     context: context,
//                     firstDate: DateTime(2025, 1, 1),
//                     lastDate: DateTime(2025, 12, 31),
//                     initialDateRange: _startDate != null && _endDate != null
//                         ? DateTimeRange(start: _startDate!, end: _endDate!)
//                         : null,
//                   );
//                   if (picked != null) {
//                     setState(() {
//                       _startDate = picked.start;
//                       _endDate = picked.end;
//                       _selectedFilter = null;
//                     });
//                     _filterVisitors();
//                   }
//                   Navigator.pop(context);
//                 },
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               setState(() {
//                 _selectedFilter = null;
//                 _startDate = null;
//                 _endDate = null;
//               });
//               _filterVisitors();
//               Navigator.pop(context);
//             },
//             child: const Text('Clear Filter'),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatTime(DateTime time) {
//     return DateFormat('hh:mm a').format(time);
//   }

//   String _calculateDuration(DateTime checkIn, DateTime checkOut) {
//     final duration = checkOut.difference(checkIn);
//     final hours = duration.inHours;
//     final minutes = duration.inMinutes.remainder(60);
//     return '${hours}h ${minutes}m';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Visitor Log'),
//         backgroundColor: const Color(0xFF006E80),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadVisitorLogs,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search by visitor name',
//                 prefixIcon: const Icon(Icons.search),
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.filter_list),
//                   onPressed: _showFilterDialog,
//                 ),
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(30),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _filteredVisitors.isEmpty
//                     ? const Center(child: Text('No completed visits found'))
//                     : RefreshIndicator(
//                         onRefresh: _loadVisitorLogs,
//                         child: ListView.builder(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           itemCount: _filteredVisitors.length,
//                           itemBuilder: (context, index) {
//                             final visitor = _filteredVisitors[index];
//                             return Card(
//                               margin: const EdgeInsets.only(bottom: 12),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(16),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       visitor.name,
//                                       style: const TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 16,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 8),
//                                     Text('Visit #${visitor.visitNo}'),
//                                     const SizedBox(height: 12),
//                                     _buildDetailRow(
//                                       'Check-in Time',
//                                       _formatTime(visitor.checkIn),
//                                     ),
//                                     _buildDetailRow(
//                                       'Check-out Time',
//                                       _formatTime(visitor.checkOut!),
//                                     ),
//                                     _buildDetailRow(
//                                       'Duration',
//                                       _calculateDuration(visitor.checkIn, visitor.checkOut!),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Text(
//             '$label: ',
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Text(value),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
// }

