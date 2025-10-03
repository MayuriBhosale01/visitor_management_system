//corrected and API working with all the details--------------------------------
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:visitor_management_system/Model/emp_visitors_today_model.dart';
import 'package:visitor_management_system/Services/emp_visitors_today_service.dart';

class EmpVisitorsTodayScreen extends StatefulWidget {
  const EmpVisitorsTodayScreen({super.key});

  @override
  State<EmpVisitorsTodayScreen> createState() => _EmpVisitorsTodayScreenState();
}

class _EmpVisitorsTodayScreenState extends State<EmpVisitorsTodayScreen> {
  final TodayVisitorService _todayVisitorService = TodayVisitorService();
  List<TodayVisitor> allTodayVisitors = [];
  List<TodayVisitor> filteredTodayVisitors = [];
  String searchQuery = '';
  String selectedFilter = 'Today';
  DateTime? startDate;
  DateTime? endDate;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadVisitorEntries();
  }

  Future<void> _loadVisitorEntries() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final TodayVisitorResponse response = await _todayVisitorService.getVisitorEntries();

    if (response.success) {
      setState(() {
        allTodayVisitors = response.entries;
        filteredTodayVisitors = _filterTodayVisitorsByDate(allTodayVisitors, selectedFilter);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
        errorMessage = response.message ?? 'Failed to load visitors';
      });
    }
  }

  List<TodayVisitor> _filterTodayVisitorsByDate(List<TodayVisitor> visitors, String filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    switch (filter) {
      case 'Today':
        return visitors.where((visitor) {
          final checkInDate = DateTime(
            visitor.intime.year,
            visitor.intime.month,
            visitor.intime.day,
          );
          return checkInDate.isAtSameMomentAs(today);
        }).toList();
      case 'Yesterday':
        return visitors.where((visitor) {
          final checkInDate = DateTime(
            visitor.intime.year,
            visitor.intime.month,
            visitor.intime.day,
          );
          return checkInDate.isAtSameMomentAs(yesterday);
        }).toList();
      case 'Range':
        if (startDate == null || endDate == null) {
          return visitors;
        }
        final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
        final end = DateTime(endDate!.year, endDate!.month, endDate!.day).add(const Duration(days: 1));
        
        return visitors.where((visitor) {
          final checkInDate = DateTime(
            visitor.intime.year,
            visitor.intime.month,
            visitor.intime.day,
          );
          return checkInDate.isAfter(start.subtract(const Duration(days: 1))) && 
                 checkInDate.isBefore(end);
        }).toList();
      default:
        return visitors;
    }
  }

  void _applySearchFilter() {
    List<TodayVisitor> dateFiltered = _filterTodayVisitorsByDate(allTodayVisitors, selectedFilter);
    
    if (searchQuery.isEmpty) {
      setState(() {
        filteredTodayVisitors = dateFiltered;
      });
      return;
    }

    setState(() {
      filteredTodayVisitors = dateFiltered.where((visitor) {
        return visitor.visitorName.toLowerCase().contains(searchQuery.toLowerCase()) ||
               visitor.personToVisit.toLowerCase().contains(searchQuery.toLowerCase()) ||
               visitor.visitNo.toLowerCase().contains(searchQuery.toLowerCase()) ||
               visitor.natureOfWork.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      currentDate: DateTime.now(),
      saveText: 'Apply',
    );
    
    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
        selectedFilter = 'Range';
        _applySearchFilter();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Visitors"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildFilterChip('Today'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Yesterday'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Range'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Date range display (if range is selected)
            if (selectedFilter == 'Range' && startDate != null && endDate != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '${DateFormat('MMM d, y').format(startDate!)} - ${DateFormat('MMM d, y').format(endDate!)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ),
            
            // Header with date and count
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedFilter == 'Today' 
                    ? DateFormat('EEEE, MMMM d').format(DateTime.now())
                    : selectedFilter == 'Yesterday'
                      ? DateFormat('EEEE, MMMM d').format(DateTime.now().subtract(const Duration(days: 1)))
                      : 'Selected Range',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                Chip(
                  backgroundColor: const Color(0xFF006E80).withOpacity(0.1),
                  label: Text(
                    '${filteredTodayVisitors.length} Visitors',
                    style: const TextStyle(
                      color: Color(0xFF006E80),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Search bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search visitors...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
                _applySearchFilter();
              },
            ),
            const SizedBox(height: 20),
            
            // Loading and error states
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (errorMessage.isNotEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        errorMessage,
                        style: const TextStyle(fontSize: 16, color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadVisitorEntries,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              // Visitors list
              Expanded(
                child: filteredTodayVisitors.isEmpty
                    ? const Center(
                        child: Text(
                          'No visitors found',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredTodayVisitors.length,
                        itemBuilder: (context, index) {
                          final visitor = filteredTodayVisitors[index];
                          return _TodayVisitorCard(visitor: visitor);
                        },
                      ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadVisitorEntries,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return FilterChip(
      label: Text(label),
      selected: selectedFilter == label,
      onSelected: (bool selected) {
        setState(() {
          if (label == 'Range') {
            _selectDateRange(context);
          } else {
            selectedFilter = label;
            _applySearchFilter();
          }
        });
      },
      selectedColor: const Color(0xFF006E80).withOpacity(0.2),
      backgroundColor: Colors.grey.shade100,
      labelStyle: TextStyle(
        color: selectedFilter == label ? const Color(0xFF006E80) : Colors.grey.shade700,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _TodayVisitorCard extends StatelessWidget {
  final TodayVisitor visitor;

  const _TodayVisitorCard({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  visitor.visitorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Chip(
                  backgroundColor: visitor.status == 'Checked In'
                      ? Colors.green.withOpacity(0.1)
                      : Colors.blue.withOpacity(0.1),
                  label: Text(
                    visitor.status,
                    style: TextStyle(
                      color: visitor.status == 'Checked In'
                          ? Colors.green
                          : Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              visitor.visitNo,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Host: ${visitor.personToVisit}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.work, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Purpose: ${visitor.natureOfWork}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Check-in: ${DateFormat('hh:mm a').format(visitor.intime)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                if (visitor.outtime != null)
                  Text(
                    'Check-out: ${DateFormat('hh:mm a').format(visitor.outtime!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}









// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:visitor_management_system/Model/emp_visitors_today_model.dart';
// import 'package:visitor_management_system/Services/emp_visitors_today_service.dart';

// class EmpVisitorsTodayScreen extends StatefulWidget {
//   const EmpVisitorsTodayScreen({super.key});

//   @override
//   State<EmpVisitorsTodayScreen> createState() => _EmpVisitorsTodayScreenState();
// }

// class _EmpVisitorsTodayScreenState extends State<EmpVisitorsTodayScreen> {
//   final TodayVisitorService _todayVisitorService = TodayVisitorService();
//   List<TodayVisitor> allTodayVisitors = [];
//   List<TodayVisitor> filteredTodayVisitors = [];
//   String searchQuery = '';
//   String selectedFilter = 'Today';
//   DateTime? startDate;
//   DateTime? endDate;
//   bool isLoading = true;
//   String errorMessage = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitorEntries();
//   }

//   Future<void> _loadVisitorEntries() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = '';
//     });

//     final TodayVisitorResponse response = await _todayVisitorService.getVisitorEntries();

//     if (response.success) {
//       setState(() {
//         allTodayVisitors = response.entries;
//         filteredTodayVisitors = _filterTodayVisitorsByDate(allTodayVisitors, 'Today');
//         isLoading = false;
//       });
//     } else {
//       setState(() {
//         isLoading = false;
//         errorMessage = response.message ?? 'Failed to load visitors';
//       });
//     }
//   }

//   List<TodayVisitor> _filterTodayVisitorsByDate(List<TodayVisitor> visitors, String filter) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final yesterday = today.subtract(const Duration(days: 1));

//     switch (filter) {
//       case 'Today':
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.intime.year,
//             visitor.intime.month,
//             visitor.intime.day,
//           );
//           return checkInDate.isAtSameMomentAs(today);
//         }).toList();
//       case 'Yesterday':
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.intime.year,
//             visitor.intime.month,
//             visitor.intime.day,
//           );
//           return checkInDate.isAtSameMomentAs(yesterday);
//         }).toList();
//       case 'Range':
//         if (startDate == null || endDate == null) {
//           return [];
//         }
//         final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
//         final end = DateTime(endDate!.year, endDate!.month, endDate!.day).add(const Duration(days: 1));
        
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.intime.year,
//             visitor.intime.month,
//             visitor.intime.day,
//           );
//           return checkInDate.isAfter(start.subtract(const Duration(days: 1))) && 
//                  checkInDate.isBefore(end);
//         }).toList();
//       default:
//         return visitors;
//     }
//   }

//   void _applySearchFilter() {
//     List<TodayVisitor> dateFiltered = _filterTodayVisitorsByDate(allTodayVisitors, selectedFilter);
    
//     if (searchQuery.isEmpty) {
//       setState(() {
//         filteredTodayVisitors = dateFiltered;
//       });
//       return;
//     }

//     setState(() {
//       filteredTodayVisitors = dateFiltered.where((visitor) {
//         return visitor.visitorName.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.personToVisit.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.visitNo.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.natureOfWork.toLowerCase().contains(searchQuery.toLowerCase());
//       }).toList();
//     });
//   }

//   Future<void> _selectDateRange(BuildContext context) async {
//     final DateTimeRange? picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//       currentDate: DateTime.now(),
//       saveText: 'Apply',
//     );
    
//     if (picked != null) {
//       setState(() {
//         startDate = picked.start;
//         endDate = picked.end;
//         selectedFilter = 'Range';
//         _applySearchFilter();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("Visitors"),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Filter chips
//             SizedBox(
//               height: 40,
//               child: ListView(
//                 scrollDirection: Axis.horizontal,
//                 children: [
//                   _buildFilterChip('Today'),
//                   const SizedBox(width: 8),
//                   _buildFilterChip('Yesterday'),
//                   const SizedBox(width: 8),
//                   _buildFilterChip('Range'),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
            
//             // Date range display (if range is selected)
//             if (selectedFilter == 'Range' && startDate != null && endDate != null)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Text(
//                   '${DateFormat('MMM d, y').format(startDate!)} - ${DateFormat('MMM d, y').format(endDate!)}',
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ),
            
//             // Header with date and count
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   selectedFilter == 'Today' 
//                     ? DateFormat('EEEE, MMMM d').format(DateTime.now())
//                     : selectedFilter == 'Yesterday'
//                       ? DateFormat('EEEE, MMMM d').format(DateTime.now().subtract(const Duration(days: 1)))
//                       : 'Selected Range',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: const Color(0xFF006E80).withOpacity(0.1),
//                   label: Text(
//                     '${filteredTodayVisitors.length} Visitors',
//                     style: const TextStyle(
//                       color: Color(0xFF006E80),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
            
//             // Search bar
//             TextField(
//               decoration: InputDecoration(
//                 hintText: 'Search visitors...',
//                 prefixIcon: const Icon(Icons.search),
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(vertical: 12),
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   searchQuery = value;
//                 });
//                 _applySearchFilter();
//               },
//             ),
//             const SizedBox(height: 20),
            
//             // Loading and error states
//             if (isLoading)
//               const Expanded(
//                 child: Center(
//                   child: CircularProgressIndicator(),
//                 ),
//               )
//             else if (errorMessage.isNotEmpty)
//               Expanded(
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         errorMessage,
//                         style: const TextStyle(fontSize: 16, color: Colors.red),
//                         textAlign: TextAlign.center,
//                       ),
//                       const SizedBox(height: 16),
//                       ElevatedButton(
//                         onPressed: _loadVisitorEntries,
//                         child: const Text('Retry'),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             else
//               // Visitors list
//               Expanded(
//                 child: filteredTodayVisitors.isEmpty
//                     ? const Center(
//                         child: Text(
//                           'No visitors found',
//                           style: TextStyle(fontSize: 16, color: Colors.grey),
//                         ),
//                       )
//                     : ListView.builder(
//                         itemCount: filteredTodayVisitors.length,
//                         itemBuilder: (context, index) {
//                           final visitor = filteredTodayVisitors[index];
//                           return _TodayVisitorCard(visitor: visitor);
//                         },
//                       ),
//               ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _loadVisitorEntries,
//         child: const Icon(Icons.refresh),
//       ),
//     );
//   }

//   Widget _buildFilterChip(String label) {
//     return FilterChip(
//       label: Text(label),
//       selected: selectedFilter == label,
//       onSelected: (bool selected) {
//         setState(() {
//           if (label == 'Range') {
//             _selectDateRange(context);
//           } else {
//             selectedFilter = label;
//             _applySearchFilter();
//           }
//         });
//       },
//       selectedColor: const Color(0xFF006E80).withOpacity(0.2),
//       backgroundColor: Colors.grey.shade100,
//       labelStyle: TextStyle(
//         color: selectedFilter == label ? const Color(0xFF006E80) : Colors.grey.shade700,
//         fontWeight: FontWeight.w500,
//       ),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//     );
//   }
// }

// class _TodayVisitorCard extends StatelessWidget {
//   final TodayVisitor visitor;

//   const _TodayVisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visitor.visitorName,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: visitor.status == 'Checked In'
//                       ? Colors.green.withOpacity(0.1)
//                       : Colors.blue.withOpacity(0.1),
//                   label: Text(
//                     visitor.status,
//                     style: TextStyle(
//                       color: visitor.status == 'Checked In'
//                           ? Colors.green
//                           : Colors.blue,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               visitor.visitNo,
//               style: const TextStyle(
//                 color: Colors.grey,
//                 fontSize: 14,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 const Icon(Icons.person, size: 16, color: Colors.grey),
//                 const SizedBox(width: 4),
//                 Text(
//                   'Host: ${visitor.personToVisit}',
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 const Icon(Icons.work, size: 16, color: Colors.grey),
//                 const SizedBox(width: 4),
//                 Text(
//                   'Purpose: ${visitor.natureOfWork}',
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Check-in: ${DateFormat('hh:mm a').format(visitor.intime)}',
//                   style: const TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 if (visitor.outtime != null)
//                   Text(
//                     'Check-out: ${DateFormat('hh:mm a').format(visitor.outtime!)}',
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }








//working code with dummy data but super design-------------------------------------
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';

// class EmpVisitorsTodayScreen extends StatefulWidget {
//   const EmpVisitorsTodayScreen({super.key});

//   @override
//   State<EmpVisitorsTodayScreen> createState() => _EmpVisitorsTodayScreenState();
// }

// class _EmpVisitorsTodayScreenState extends State<EmpVisitorsTodayScreen> {
//   final List<Visitor> allVisitors = [
//     Visitor(
//       id: 'VIS001',
//       name: 'John Smith',
//       company: 'ABC Corp',
//       purpose: 'Meeting',
//       hostName: 'Jane Doe',
//       checkInTime: DateTime.now().subtract(const Duration(hours: 2)),
//       status: 'Checked In',
//     ),
//     Visitor(
//       id: 'VIS002',
//       name: 'Sarah Johnson',
//       company: 'XYZ Ltd',
//       purpose: 'Interview',
//       hostName: 'Mike Wilson',
//       checkInTime: DateTime.now().subtract(const Duration(hours: 1)),
//       status: 'Checked In',
//     ),
//     Visitor(
//       id: 'VIS003',
//       name: 'Robert Brown',
//       company: 'Tech Solutions',
//       purpose: 'Delivery',
//       hostName: 'Lisa Chen',
//       checkInTime: DateTime.now().subtract(const Duration(minutes: 30)),
//       status: 'Checked Out',
//       checkOutTime: DateTime.now().subtract(const Duration(minutes: 10)),
//     ),
//     // Add some visitors from yesterday
//     Visitor(
//       id: 'VIS004',
//       name: 'Emily Davis',
//       company: 'Data Inc',
//       purpose: 'Meeting',
//       hostName: 'Tom Wilson',
//       checkInTime: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
//       status: 'Checked Out',
//       checkOutTime: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
//     ),
//     Visitor(
//       id: 'VIS005',
//       name: 'Michael Taylor',
//       company: 'Cloud Systems',
//       purpose: 'Interview',
//       hostName: 'Sarah Johnson',
//       checkInTime: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
//       status: 'Checked Out',
//       checkOutTime: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
//     ),
//     // Add some visitors from different dates
//     Visitor(
//       id: 'VIS006',
//       name: 'Jennifer Wilson',
//       company: 'Tech Innovations',
//       purpose: 'Delivery',
//       hostName: 'Robert Brown',
//       checkInTime: DateTime.now().subtract(const Duration(days: 3)),
//       status: 'Checked Out',
//       checkOutTime: DateTime.now().subtract(const Duration(days: 3, hours: 1)),
//     ),
//   ];

//   List<Visitor> filteredVisitors = [];
//   String searchQuery = '';
//   String selectedFilter = 'Today';
//   DateTime? startDate;
//   DateTime? endDate;

//   @override
//   void initState() {
//     super.initState();
//     filteredVisitors = _filterVisitorsByDate(allVisitors, 'Today');
//   }

//   List<Visitor> _filterVisitorsByDate(List<Visitor> visitors, String filter) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final yesterday = today.subtract(const Duration(days: 1));

//     switch (filter) {
//       case 'Today':
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.checkInTime.year,
//             visitor.checkInTime.month,
//             visitor.checkInTime.day,
//           );
//           return checkInDate.isAtSameMomentAs(today);
//         }).toList();
//       case 'Yesterday':
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.checkInTime.year,
//             visitor.checkInTime.month,
//             visitor.checkInTime.day,
//           );
//           return checkInDate.isAtSameMomentAs(yesterday);
//         }).toList();
//       case 'Range':
//         if (startDate == null || endDate == null) {
//           return [];
//         }
//         final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
//         final end = DateTime(endDate!.year, endDate!.month, endDate!.day).add(const Duration(days: 1));
        
//         return visitors.where((visitor) {
//           final checkInDate = DateTime(
//             visitor.checkInTime.year,
//             visitor.checkInTime.month,
//             visitor.checkInTime.day,
//           );
//           return checkInDate.isAfter(start.subtract(const Duration(days: 1))) && 
//                  checkInDate.isBefore(end);
//         }).toList();
//       default:
//         return visitors;
//     }
//   }

//   void _applySearchFilter() {
//     List<Visitor> dateFiltered = _filterVisitorsByDate(allVisitors, selectedFilter);
    
//     if (searchQuery.isEmpty) {
//       setState(() {
//         filteredVisitors = dateFiltered;
//       });
//       return;
//     }

//     setState(() {
//       filteredVisitors = dateFiltered.where((visitor) {
//         return visitor.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.company.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.hostName.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.purpose.toLowerCase().contains(searchQuery.toLowerCase()) ||
//                visitor.id.toLowerCase().contains(searchQuery.toLowerCase());
//       }).toList();
//     });
//   }

//   Future<void> _selectDateRange(BuildContext context) async {
//     final DateTimeRange? picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//       currentDate: DateTime.now(),
//       saveText: 'Apply',
//     );
    
//     if (picked != null) {
//       setState(() {
//         startDate = picked.start;
//         endDate = picked.end;
//         selectedFilter = 'Range';
//         _applySearchFilter();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("Visitors"),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Filter chips
//             SizedBox(
//               height: 40,
//               child: ListView(
//                 scrollDirection: Axis.horizontal,
//                 children: [
//                   _buildFilterChip('Today'),
//                   const SizedBox(width: 8),
//                   _buildFilterChip('Yesterday'),
//                   const SizedBox(width: 8),
//                   _buildFilterChip('Range'),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
            
//             // Date range display (if range is selected)
//             if (selectedFilter == 'Range' && startDate != null && endDate != null)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Text(
//                   '${DateFormat('MMM d, y').format(startDate!)} - ${DateFormat('MMM d, y').format(endDate!)}',
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ),
            
//             // Header with date and count
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   selectedFilter == 'Today' 
//                     ? DateFormat('EEEE, MMMM d').format(DateTime.now())
//                     : selectedFilter == 'Yesterday'
//                       ? DateFormat('EEEE, MMMM d').format(DateTime.now().subtract(const Duration(days: 1)))
//                       : 'Selected Range',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: const Color(0xFF006E80).withOpacity(0.1),
//                   label: Text(
//                     '${filteredVisitors.length} Visitors',
//                     style: const TextStyle(
//                       color: Color(0xFF006E80),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
            
//             // Search bar
//             TextField(
//               decoration: InputDecoration(
//                 hintText: 'Search visitors...',
//                 prefixIcon: const Icon(Icons.search),
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(vertical: 12),
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   searchQuery = value;
//                 });
//                 _applySearchFilter();
//               },
//             ),
//             const SizedBox(height: 20),
            
//             // Visitors list
//             Expanded(
//               child: filteredVisitors.isEmpty
//                   ? const Center(
//                       child: Text(
//                         'No visitors found',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: filteredVisitors.length,
//                       itemBuilder: (context, index) {
//                         final visitor = filteredVisitors[index];
//                         return _VisitorCard(visitor: visitor);
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFilterChip(String label) {
//     return FilterChip(
//       label: Text(label),
//       selected: selectedFilter == label,
//       onSelected: (bool selected) {
//         setState(() {
//           if (label == 'Range') {
//             _selectDateRange(context);
//           } else {
//             selectedFilter = label;
//             _applySearchFilter();
//           }
//         });
//       },
//       selectedColor: const Color(0xFF006E80).withOpacity(0.2),
//       backgroundColor: Colors.grey.shade100,
//       labelStyle: TextStyle(
//         color: selectedFilter == label ? const Color(0xFF006E80) : Colors.grey.shade700,
//         fontWeight: FontWeight.w500,
//       ),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//     );
//   }
// }

// class _VisitorCard extends StatelessWidget {
//   final Visitor visitor;

//   const _VisitorCard({required this.visitor});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   visitor.name,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: visitor.status == 'Checked In'
//                       ? Colors.green.withOpacity(0.1)
//                       : Colors.blue.withOpacity(0.1),
//                   label: Text(
//                     visitor.status,
//                     style: TextStyle(
//                       color: visitor.status == 'Checked In'
//                           ? Colors.green
//                           : Colors.blue,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               visitor.company,
//               style: const TextStyle(
//                 color: Colors.grey,
//                 fontSize: 14,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 const Icon(Icons.person, size: 16, color: Colors.grey),
//                 const SizedBox(width: 4),
//                 Text(
//                   'Host: ${visitor.hostName}',
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 const Icon(Icons.work, size: 16, color: Colors.grey),
//                 const SizedBox(width: 4),
//                 Text(
//                   'Purpose: ${visitor.purpose}',
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Check-in: ${DateFormat('hh:mm a').format(visitor.checkInTime)}',
//                   style: const TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 if (visitor.checkOutTime != null)
//                   Text(
//                     'Check-out: ${DateFormat('hh:mm a').format(visitor.checkOutTime!)}',
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class Visitor {
//   final String id;
//   final String name;
//   final String company;
//   final String purpose;
//   final String hostName;
//   final DateTime checkInTime;
//   final String status;
//   final DateTime? checkOutTime;

//   Visitor({
//     required this.id,
//     required this.name,
//     required this.company,
//     required this.purpose,
//     required this.hostName,
//     required this.checkInTime,
//     required this.status,
//     this.checkOutTime,
//   });
// }