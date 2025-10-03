import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:visitor_management_system/Model/emp_reports_model.dart';
import 'package:visitor_management_system/services/emp_reports_service.dart';

class EmpReportsScreen extends StatefulWidget {
  const EmpReportsScreen({super.key});

  @override
  State<EmpReportsScreen> createState() => _EmpReportsScreenState();
}

class _EmpReportsScreenState extends State<EmpReportsScreen> {
  final EmpReportsService _reportsService = Get.put(EmpReportsService());
  DateTimeRange? _selectedDateRange;
  String _selectedReportType = 'Daily';
  final List<String> _reportTypes = ['Daily', 'Weekly', 'Monthly', 'Custom'];
  
  List<ReportVisitorEntry> _filteredVisitorEntries = [];
  List<ReportPreapprovedEntry> _filteredPreapprovedEntries = [];
  Map<String, dynamic> _summaryData = {
    'totalVisitors': 0,
    'approved': 0,
    'pending': 0,
    'avgDaily': 0.0,
  };

  @override
  void initState() {
    super.initState();
    // Set default date range to last 7 days
    final now = DateTime.now();
    _selectedDateRange = DateTimeRange(
      start: now.subtract(const Duration(days: 7)),
      end: now,
    );
    
    // Fetch initial data
    _fetchReports();
  }

  // Future<void> _fetchReports() async {
  //   await _reportsService.fetchVisitorReports();
  //   _filterData();
  // }
  // In the fetchReports method, add debug prints:
Future<void> _fetchReports() async {
  print('Fetching reports...');
  await _reportsService.fetchVisitorReports();
  print('Reports fetched, filtering data...');
  _filterData();
  print('Data filtered successfully');
}

  void _filterData() {
    if (_selectedDateRange != null) {
      _filteredVisitorEntries = _reportsService.filterVisitorEntriesByDateRange(_selectedDateRange!);
      _filteredPreapprovedEntries = _reportsService.filterPreapprovedEntriesByDateRange(_selectedDateRange!);
      _summaryData = _reportsService.calculateSummary(_filteredVisitorEntries, _filteredPreapprovedEntries);
    }
    setState(() {});
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    
    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
        _selectedReportType = 'Custom';
      });
      _filterData();
    }
  }

  void _generateReport() {
    _fetchReports();
    Get.snackbar(
      'Report Generated',
      'Report for ${_selectedReportType} period has been generated.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitor Reports'),
        backgroundColor: const Color(0xFF006E80),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Report Type Selection
            DropdownButtonFormField<String>(
              value: _selectedReportType,
              items: _reportTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedReportType = newValue!;
                  if (newValue != 'Custom') {
                    final now = DateTime.now();
                    if (newValue == 'Daily') {
                      _selectedDateRange = DateTimeRange(
                        start: DateTime(now.year, now.month, now.day),
                        end: DateTime(now.year, now.month, now.day),
                      );
                    } else if (newValue == 'Weekly') {
                      _selectedDateRange = DateTimeRange(
                        start: now.subtract(const Duration(days: 7)),
                        end: now,
                      );
                    } else if (newValue == 'Monthly') {
                      _selectedDateRange = DateTimeRange(
                        start: now.subtract(const Duration(days: 30)),
                        end: now,
                      );
                    }
                    _filterData();
                  }
                });
              },
              decoration: InputDecoration(
                labelText: 'Report Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Date Range Selection
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDateRange(context),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date Range',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Text(
                        _selectedDateRange != null
                            ? '${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}'
                            : 'Select date range',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _generateReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006E80),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text('Generate'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Loading indicator
            Obx(() {
              if (_reportsService.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return const SizedBox();
            }),
            
            // Error message
            Obx(() {
              if (_reportsService.errorMessage.value.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    _reportsService.errorMessage.value,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return const SizedBox();
            }),
            
            // Summary Cards
            const Text(
              'Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Total Visitors',
                    value: _summaryData['totalVisitors'].toString(),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryCard(
                    title: 'Approved',
                    value: _summaryData['approved'].toString(),
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Pending',
                    value: _summaryData['pending'].toString(),
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryCard(
                    title: 'Avg. Daily',
                    value: _summaryData['avgDaily'].toStringAsFixed(1),
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Report Data Table
            const Text(
              'Detailed Report - Visitor Entries',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: _filteredVisitorEntries.isEmpty
                  ? const Center(
                      child: Text(
                        'No visitor entries found for the selected date range',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredVisitorEntries.length,
                      itemBuilder: (context, index) {
                        final data = _filteredVisitorEntries[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(data.visitorName.isNotEmpty ? data.visitorName : 'Unknown Visitor'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Visit No: ${data.visitNo.isNotEmpty ? data.visitNo : 'N/A'}'),
                                Text('Mobile: ${data.mobile.isNotEmpty ? data.mobile : 'N/A'}'),
                                Text('Date: ${data.intime.isNotEmpty ? _formatDate(data.intime) : 'N/A'}'),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Persons: ${data.noOfPerson}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  data.status.isNotEmpty ? data.status : 'Unknown',
                                  style: TextStyle(
                                    color: data.status.toLowerCase() == 'approved' 
                                        ? Colors.green 
                                        : (data.status.toLowerCase() == 'pending' ? Colors.orange : Colors.grey),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString.split(' ')[0]);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return 'Invalid Date';
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
















// // Working code with dummy data--------------------------------------------------------------------
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// //import 'package:visitor_management_system/View/Utils/app_route.dart';

// class EmpReportsScreen extends StatefulWidget {
//   const EmpReportsScreen({super.key});

//   @override
//   State<EmpReportsScreen> createState() => _EmpReportsScreenState();
// }

// class _EmpReportsScreenState extends State<EmpReportsScreen> {
//   DateTimeRange? _selectedDateRange;
//   String _selectedReportType = 'Daily';
//   final List<String> _reportTypes = ['Daily', 'Weekly', 'Monthly', 'Custom'];
  
//   final List<Map<String, dynamic>> _reportData = [
//     {'date': '2023-10-01', 'visitors': 12, 'approved': 10, 'pending': 2},
//     {'date': '2023-10-02', 'visitors': 15, 'approved': 14, 'pending': 1},
//     {'date': '2023-10-03', 'visitors': 8, 'approved': 7, 'pending': 1},
//     {'date': '2023-10-04', 'visitors': 20, 'approved': 18, 'pending': 2},
//     {'date': '2023-10-05', 'visitors': 14, 'approved': 12, 'pending': 2},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     // Set default date range to last 7 days
//     final now = DateTime.now();
//     _selectedDateRange = DateTimeRange(
//       start: now.subtract(const Duration(days: 7)),
//       end: now,
//     );
//   }

//   Future<void> _selectDateRange(BuildContext context) async {
//     final DateTimeRange? picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//       initialDateRange: _selectedDateRange,
//     );
    
//     if (picked != null && picked != _selectedDateRange) {
//       setState(() {
//         _selectedDateRange = picked;
//         _selectedReportType = 'Custom';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Visitor Reports'),
//         backgroundColor: const Color(0xFF006E80),
//         foregroundColor: Colors.white,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Report Type Selection
//             DropdownButtonFormField<String>(
//               value: _selectedReportType,
//               items: _reportTypes.map((String type) {
//                 return DropdownMenuItem<String>(
//                   value: type,
//                   child: Text(type),
//                 );
//               }).toList(),
//               onChanged: (String? newValue) {
//                 setState(() {
//                   _selectedReportType = newValue!;
//                   if (newValue != 'Custom') {
//                     final now = DateTime.now();
//                     if (newValue == 'Daily') {
//                       _selectedDateRange = DateTimeRange(start: now, end: now);
//                     } else if (newValue == 'Weekly') {
//                       _selectedDateRange = DateTimeRange(
//                         start: now.subtract(const Duration(days: 7)),
//                         end: now,
//                       );
//                     } else if (newValue == 'Monthly') {
//                       _selectedDateRange = DateTimeRange(
//                         start: now.subtract(const Duration(days: 30)),
//                         end: now,
//                       );
//                     }
//                   }
//                 });
//               },
//               decoration: InputDecoration(
//                 labelText: 'Report Type',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//               ),
//             ),
            
//             const SizedBox(height: 16),
            
//             // Date Range Selection
//             Row(
//               children: [
//                 Expanded(
//                   child: InkWell(
//                     onTap: () => _selectDateRange(context),
//                     child: InputDecorator(
//                       decoration: InputDecoration(
//                         labelText: 'Date Range',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8.0),
//                         ),
//                       ),
//                       child: Text(
//                         _selectedDateRange != null
//                             ? '${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}'
//                             : 'Select date range',
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 ElevatedButton(
//                   onPressed: () {
//                     // Generate report action
//                     _generateReport();
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF006E80),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8.0),
//                     ),
//                   ),
//                   child: const Text('Generate'),
//                 ),
//               ],
//             ),
            
//             const SizedBox(height: 24),
            
//             // Summary Cards
//             const Text(
//               'Summary',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
            
//             Row(
//               children: [
//                 Expanded(
//                   child: _SummaryCard(
//                     title: 'Total Visitors',
//                     value: '69',
//                     color: Colors.blue,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _SummaryCard(
//                     title: 'Approved',
//                     value: '61',
//                     color: Colors.green,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: _SummaryCard(
//                     title: 'Pending',
//                     value: '8',
//                     color: Colors.orange,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _SummaryCard(
//                     title: 'Avg. Daily',
//                     value: '13.8',
//                     color: Colors.purple,
//                   ),
//                 ),
//               ],
//             ),
            
//             const SizedBox(height: 24),
            
//             // Report Data Table
//             const Text(
//               'Detailed Report',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
            
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _reportData.length,
//                 itemBuilder: (context, index) {
//                   final data = _reportData[index];
//                   return Card(
//                     margin: const EdgeInsets.only(bottom: 8),
//                     child: ListTile(
//                       title: Text(DateFormat('MMM dd, yyyy').format(DateTime.parse(data['date']))),
//                       subtitle: Text('Visitors: ${data['visitors']}'),
//                       trailing: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text('Approved: ${data['approved']}', style: const TextStyle(color: Colors.green)),
//                           Text('Pending: ${data['pending']}', style: const TextStyle(color: Colors.orange)),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
  
//   void _generateReport() {
//     // Implement report generation logic here
//     // This would typically fetch data from your API based on the selected date range
//     Get.snackbar(
//       'Report Generated',
//       'Report for ${_selectedReportType} period has been generated.',
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.green,
//       colorText: Colors.white,
//     );
//   }
// }

// class _SummaryCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final Color color;

//   const _SummaryCard({
//     required this.title,
//     required this.value,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[600],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }