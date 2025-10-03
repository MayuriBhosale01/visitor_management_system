import 'package:flutter/material.dart';
import 'package:visitor_management_system/Services/ad_todays_visitor_service.dart';
import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';
import 'package:visitor_management_system/View/Screen/notification_screen.dart';
import 'package:visitor_management_system/Model/ad_todays_visitor_model.dart';

class TodaysVisitorScreen extends StatefulWidget {
  const TodaysVisitorScreen({super.key});

  @override
  State<TodaysVisitorScreen> createState() => _TodaysVisitorScreenState();
}

class _TodaysVisitorScreenState extends State<TodaysVisitorScreen> {
  int _selectedIndex = 0;
  final Color primaryColor = const Color(0xFF006E80);
  final TodaysVisitorService _visitorService = TodaysVisitorService();
  
  List<VisitorEntry> _visitors = [];
  List<PreapprovedEntry> _preapprovedVisitors = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _searchQuery = '';
  String _currentFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _visitorService.getTodaysVisitors();
      
      if (response.status == 'success') {
        // Filter visitors for today's date
        final today = DateTime.now();
        final todayFormatted = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
        
        // Filter regular visitors
        final todayRegularVisitors = response.visitorEntries.where((visitor) {
          if (visitor.inTime.isEmpty) return false;
          final visitorDate = visitor.inTime.split(' ')[0];
          return visitorDate == todayFormatted;
        }).toList();
        
        // Filter preapproved visitors
        final todayPreapprovedVisitors = response.preapprovedEntries.where((visitor) {
          if (visitor.fromDate.isEmpty) return false;
          final visitorDate = visitor.fromDate.split(' ')[0];
          return visitorDate == todayFormatted;
        }).toList();

        setState(() {
          _visitors = todayRegularVisitors;
          _preapprovedVisitors = todayPreapprovedVisitors;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Failed to load visitors';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load visitors: $e';
        _isLoading = false;
      });
    }
  }

  // Combine both types of visitors for display
  List<Map<String, dynamic>> get _combinedVisitors {
    final List<Map<String, dynamic>> combined = [];
    
    // Add regular visitor entries
    for (var visitor in _visitors) {
      final statusInfo = TodaysVisitorService.getStatusInfo(visitor.status);
      combined.add({
        'type': 'regular',
        'id': visitor.id,
        'name': visitor.visitorName,
        'meetingWith': visitor.personToVisit,
        'purpose': visitor.natureOfWork,
        'time': TodaysVisitorService.formatTime(visitor.inTime),
        'status': statusInfo['status'],
        'statusColor': statusInfo['color'],
        'filterKey': statusInfo['filterKey'],
        'data': visitor,
      });
    }
    
    // Add preapproved entries
    for (var visitor in _preapprovedVisitors) {
      final statusInfo = TodaysVisitorService.getStatusInfo(visitor.status);
      combined.add({
        'type': 'preapproved',
        'id': visitor.id,
        'name': visitor.visitorName,
        'meetingWith': visitor.personToVisitName,
        'purpose': visitor.natureOfWork,
        'time': TodaysVisitorService.formatTime(visitor.fromDate),
        'status': statusInfo['status'],
        'statusColor': statusInfo['color'],
        'filterKey': statusInfo['filterKey'],
        'data': visitor,
      });
    }
    
    // Sort by time (most recent first)
    combined.sort((a, b) => b['time'].compareTo(a['time']));
    
    return combined;
  }

  List<Map<String, dynamic>> get _filteredVisitors {
    var visitors = _combinedVisitors;
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      visitors = visitors.where((visitor) {
        final name = visitor['name'].toString().toLowerCase();
        final meetingWith = visitor['meetingWith'].toString().toLowerCase();
        final purpose = visitor['purpose'].toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        
        return name.contains(query) || 
               meetingWith.contains(query) || 
               purpose.contains(query);
      }).toList();
    }
    
    // Apply status filter
    if (_currentFilter != 'All') {
      visitors = visitors.where((visitor) {
        final filterKey = visitor['filterKey']?.toString() ?? '';
        final currentFilter = _currentFilter.toLowerCase();
        
        if (currentFilter == 'in') {
          return filterKey.toLowerCase() == 'in';
        } else if (currentFilter == 'out') {
          return filterKey.toLowerCase() == 'out';
        } else if (currentFilter == 'waiting approval') {
          return filterKey.toLowerCase() == 'waiting approval';
        } else if (currentFilter == 'approved') {
          return filterKey.toLowerCase() == 'approved';
        } else if (currentFilter == 'rejected') {
          return filterKey.toLowerCase() == 'rejected';
        }
        return filterKey.toLowerCase() == currentFilter;
      }).toList();
    }
    
    return visitors;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Today's Visitors"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitors,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search visitors...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.filter_list, color: Colors.white),
                      onPressed: () {
                        _showFilterOptions(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage.isNotEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadVisitors,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_filteredVisitors.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    _searchQuery.isNotEmpty || _currentFilter != 'All'
                        ? 'No visitors found matching your criteria'
                        : 'No visitors found for today',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: ListView.builder(
                    itemCount: _filteredVisitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _filteredVisitors[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: primaryColor,
                            child: Text(
                              visitor['name'][0],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            visitor['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Meeting With: ${visitor['meetingWith']}'),
                              Text('Purpose: ${visitor['purpose']}'),
                              Text('Time: ${visitor['time']}'),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              visitor['status'],
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: visitor['statusColor'],
                          ),
                          onTap: () {
                            _showVisitorDetails(context, visitor);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationScreen(
                  userType: 'Host',
                ),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(
                  userType: 'Host',
                  employeeId: 'HOST001',
                  name: 'Jane Smith',
                  dob: '02-02-1985',
                  mobile: '9876543211',
                  jobTitle: 'Receptionist',
                ),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),
    );
  }

  void _showFilterOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Visitors',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildFilterOption('All', Icons.people),
              _buildFilterOption('Approved', Icons.check_circle),
              _buildFilterOption('Rejected', Icons.cancel),
              _buildFilterOption('In', Icons.login),
              _buildFilterOption('Out', Icons.logout),
              _buildFilterOption('Waiting Approval', Icons.pending),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: primaryColor),
      title: Text(title),
      trailing: _currentFilter == title ? const Icon(Icons.check, color: Colors.green) : null,
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _currentFilter = title;
        });
      },
    );
  }

  void _showVisitorDetails(BuildContext context, Map<String, dynamic> visitor) {
    final visitorData = visitor['data'];
    
    showModalBottomSheet(
      context:context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  backgroundColor: primaryColor,
                  radius: 40,
                  child: Text(
                    visitor['name'][0],
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  visitor['name'],
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Meeting With', visitor['meetingWith']),
              _buildDetailRow('Purpose', visitor['purpose']),
              _buildDetailRow('Time', visitor['time']),
              _buildDetailRow('Status', visitor['status']),
              if (visitor['type'] == 'regular') ...[
                _buildDetailRow('Mobile', (visitorData as VisitorEntry).mobile),
                _buildDetailRow('Email', visitorData.email),
                _buildDetailRow('Vehicle No', visitorData.vehicleNo),
              ] else if (visitor['type'] == 'preapproved') ...[
                _buildDetailRow('Mobile', (visitorData as PreapprovedEntry).mobile),
                _buildDetailRow('Email', visitorData.email),
                _buildDetailRow('Visit Type', visitorData.visitType),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}



















// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Services/ad_todays_visitor_service.dart';
// import 'package:visitor_management_system/View/Screen/ProfileScreen/user_profile_screen.dart';
// import 'package:visitor_management_system/View/Screen/notification_screen.dart';
// import 'package:visitor_management_system/Model/ad_todays_visitor_model.dart';

// class TodaysVisitorScreen extends StatefulWidget {
//   const TodaysVisitorScreen({super.key});

//   @override
//   State<TodaysVisitorScreen> createState() => _TodaysVisitorScreenState();
// }

// class _TodaysVisitorScreenState extends State<TodaysVisitorScreen> {
//   int _selectedIndex = 0;
//   final Color primaryColor = const Color(0xFF006E80);
//   final TodaysVisitorService _visitorService = TodaysVisitorService();
  
//   List<VisitorEntry> _visitors = [];
//   List<PreapprovedEntry> _preapprovedVisitors = [];
//   bool _isLoading = true;
//   String _errorMessage = '';
//   String _searchQuery = '';
//   String _currentFilter = 'All';

//   @override
//   void initState() {
//     super.initState();
//     _loadVisitors();
//   }

//   Future<void> _loadVisitors() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });

//     try {
//       final response = await _visitorService.getTodaysVisitors();
      
//       if (response.status == 'success') {
//         setState(() {
//           _visitors = response.visitorEntries;
//           _preapprovedVisitors = response.preapprovedEntries;
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _errorMessage = response.message ?? 'Failed to load visitors';
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Failed to load visitors: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   // Combine both types of visitors for display
//   List<Map<String, dynamic>> get _combinedVisitors {
//     final List<Map<String, dynamic>> combined = [];
    
//     // Add regular visitor entries
//     for (var visitor in _visitors) {
//       final statusInfo = TodaysVisitorService.getStatusInfo(visitor.status);
//       combined.add({
//         'type': 'regular',
//         'id': visitor.id,
//         'name': visitor.visitorName,
//         'meetingWith': visitor.personToVisit,
//         'purpose': visitor.natureOfWork,
//         'time': TodaysVisitorService.formatTime(visitor.inTime),
//         'status': statusInfo['status'],
//         'statusColor': statusInfo['color'],
//         'filterKey': statusInfo['filterKey'],
//         'data': visitor,
//       });
//     }
    
//     // Add preapproved entries
//     for (var visitor in _preapprovedVisitors) {
//       final statusInfo = TodaysVisitorService.getStatusInfo(visitor.status);
//       combined.add({
//         'type': 'preapproved',
//         'id': visitor.id,
//         'name': visitor.visitorName,
//         'meetingWith': visitor.personToVisitName,
//         'purpose': visitor.natureOfWork,
//         'time': TodaysVisitorService.formatTime(visitor.fromDate),
//         'status': statusInfo['status'],
//         'statusColor': statusInfo['color'],
//         'filterKey': statusInfo['filterKey'],
//         'data': visitor,
//       });
//     }
    
//     // Sort by time (most recent first)
//     combined.sort((a, b) => b['time'].compareTo(a['time']));
    
//     return combined;
//   }

//   List<Map<String, dynamic>> get _filteredVisitors {
//     var visitors = _combinedVisitors;
    
//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       visitors = visitors.where((visitor) {
//         final name = visitor['name'].toString().toLowerCase();
//         final meetingWith = visitor['meetingWith'].toString().toLowerCase();
//         final purpose = visitor['purpose'].toString().toLowerCase();
//         final query = _searchQuery.toLowerCase();
        
//         return name.contains(query) || 
//                meetingWith.contains(query) || 
//                purpose.contains(query);
//       }).toList();
//     }
    
//     // Apply status filter
//     if (_currentFilter != 'All') {
//       visitors = visitors.where((visitor) {
//         final filterKey = visitor['filterKey']?.toString() ?? '';
//         final currentFilter = _currentFilter.toLowerCase();
        
//         if (currentFilter == 'in') {
//           return filterKey.toLowerCase() == 'in';
//         } else if (currentFilter == 'out') {
//           return filterKey.toLowerCase() == 'out';
//         } else if (currentFilter == 'waiting approval') {
//           return filterKey.toLowerCase() == 'waiting approval';
//         } else if (currentFilter == 'approved') {
//           return filterKey.toLowerCase() == 'approved';
//         } else if (currentFilter == 'rejected') {
//           return filterKey.toLowerCase() == 'rejected';
//         }
//         return filterKey.toLowerCase() == currentFilter;
//       }).toList();
//     }
    
//     return visitors;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("Today's Visitors"),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadVisitors,
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       decoration: InputDecoration(
//                         hintText: 'Search visitors...',
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           _searchQuery = value;
//                         });
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: primaryColor,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: IconButton(
//                       icon: const Icon(Icons.filter_list, color: Colors.white),
//                       onPressed: () {
//                         _showFilterOptions(context);
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (_isLoading)
//               const Expanded(
//                 child: Center(
//                   child: CircularProgressIndicator(),
//                 ),
//               )
//             else if (_errorMessage.isNotEmpty)
//               Expanded(
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         _errorMessage,
//                         style: const TextStyle(color: Colors.red),
//                         textAlign: TextAlign.center,
//                       ),
//                       const SizedBox(height: 16),
//                       ElevatedButton(
//                         onPressed: _loadVisitors,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: primaryColor,
//                           foregroundColor: Colors.white,
//                         ),
//                         child: const Text('Retry'),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             else if (_filteredVisitors.isEmpty)
//               Expanded(
//                 child: Center(
//                   child: Text(
//                     _searchQuery.isNotEmpty || _currentFilter != 'All'
//                         ? 'No visitors found matching your criteria'
//                         : 'No visitors found for today',
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                 ),
//               )
//             else
//               Expanded(
//                 child: RefreshIndicator(
//                   onRefresh: _loadVisitors,
//                   child: ListView.builder(
//                     itemCount: _filteredVisitors.length,
//                     itemBuilder: (context, index) {
//                       final visitor = _filteredVisitors[index];
//                       return Card(
//                         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                         child: ListTile(
//                           contentPadding: const EdgeInsets.all(16),
//                           leading: CircleAvatar(
//                             backgroundColor: primaryColor,
//                             child: Text(
//                               visitor['name'][0],
//                               style: const TextStyle(color: Colors.white),
//                             ),
//                           ),
//                           title: Text(
//                             visitor['name'],
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const SizedBox(height: 4),
//                               Text('Meeting With: ${visitor['meetingWith']}'),
//                               Text('Purpose: ${visitor['purpose']}'),
//                               Text('Time: ${visitor['time']}'),
//                             ],
//                           ),
//                           trailing: Chip(
//                             label: Text(
//                               visitor['status'],
//                               style: const TextStyle(color: Colors.white, fontSize: 12),
//                             ),
//                             backgroundColor: visitor['statusColor'],
//                           ),
//                           onTap: () {
//                             _showVisitorDetails(context, visitor);
//                           },
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         backgroundColor: Colors.white,
//         currentIndex: _selectedIndex,
//         selectedItemColor: primaryColor,
//         unselectedItemColor: Colors.black,
//         showSelectedLabels: false,
//         showUnselectedLabels: false,
//         onTap: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//           if (index == 1) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => const NotificationScreen(
//                   userType: 'Host',
//                 ),
//               ),
//             );
//           } else if (index == 2) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => const ProfileScreen(
//                   userType: 'Host',
//                   employeeId: 'HOST001',
//                   name: 'Jane Smith',
//                   dob: '02-02-1985',
//                   mobile: '9876543211',
//                   jobTitle: 'Receptionist',
//                 ),
//               ),
//             );
//           }
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
//           BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ""),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
//         ],
//       ),
//     );
//   }

//   void _showFilterOptions(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Filter Visitors',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               _buildFilterOption('All', Icons.people),
//               _buildFilterOption('Approved', Icons.check_circle),
//               _buildFilterOption('Rejected', Icons.cancel),
//               _buildFilterOption('In', Icons.login),
//               _buildFilterOption('Out', Icons.logout),
//               _buildFilterOption('Waiting Approval', Icons.pending),
//               const SizedBox(height: 16),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildFilterOption(String title, IconData icon) {
//     return ListTile(
//       leading: Icon(icon, color: primaryColor),
//       title: Text(title),
//       trailing: _currentFilter == title ? const Icon(Icons.check, color: Colors.green) : null,
//       onTap: () {
//         Navigator.pop(context);
//         setState(() {
//           _currentFilter = title;
//         });
//       },
//     );
//   }

//   void _showVisitorDetails(BuildContext context, Map<String, dynamic> visitor) {
//     final visitorData = visitor['data'];
    
//     showModalBottomSheet(
//       context:context,
//       isScrollControlled: true,
//       builder: (BuildContext context) {
//         return Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: CircleAvatar(
//                   backgroundColor: primaryColor,
//                   radius: 40,
//                   child: Text(
//                     visitor['name'][0],
//                     style: const TextStyle(color: Colors.white, fontSize: 24),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Center(
//                 child: Text(
//                   visitor['name'],
//                   style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               _buildDetailRow('Meeting With', visitor['meetingWith']),
//               _buildDetailRow('Purpose', visitor['purpose']),
//               _buildDetailRow('Time', visitor['time']),
//               _buildDetailRow('Status', visitor['status']),
//               if (visitor['type'] == 'regular') ...[
//                 _buildDetailRow('Mobile', (visitorData as VisitorEntry).mobile),
//                 _buildDetailRow('Email', visitorData.email),
//                 _buildDetailRow('Vehicle No', visitorData.vehicleNo),
//               ] else if (visitor['type'] == 'preapproved') ...[
//                 _buildDetailRow('Mobile', (visitorData as PreapprovedEntry).mobile),
//                 _buildDetailRow('Email', visitorData.email),
//                 _buildDetailRow('Visit Type', visitorData.visitType),
//               ],
//               const SizedBox(height: 24),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: primaryColor,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                   ),
//                   child: const Text('Close'),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Text(
//             '$label: ',
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(
//               value.isEmpty ? 'N/A' : value,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
