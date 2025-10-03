//api is working properly with rejected visitors data-------------------------------------------------
import 'package:flutter/material.dart';
import 'package:visitor_management_system/Model/rejected_visitor_model.dart';
import 'package:visitor_management_system/Services/rejected_visitor_service.dart';

class RejectedVisitorScreen extends StatefulWidget {
  const RejectedVisitorScreen({super.key});

  @override
  State<RejectedVisitorScreen> createState() => _RejectedVisitorScreenState();
}

class _RejectedVisitorScreenState extends State<RejectedVisitorScreen> {
  final RejectedVisitorService _service = RejectedVisitorService();
  late Future<RejectedVisitorResponse> _visitorsFuture;

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  void _loadVisitors() {
    setState(() {
      _visitorsFuture = _service.fetchRejectedVisitors();
    });
  }

  String _formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return 'N/A';
    
    try {
      final date = DateTime.parse(dateTime);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rejected Visitors'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitors,
          ),
        ],
      ),
      body: FutureBuilder<RejectedVisitorResponse>(
        future: _visitorsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadVisitors,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.entries.isEmpty) {
            return const Center(
              child: Text(
                'No rejected visitors found',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          } else {
            final visitors = snapshot.data!.entries;
            
            return RefreshIndicator(
              onRefresh: () async => _loadVisitors(),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: visitors.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final visitor = visitors[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          shape: BoxShape.circle,
                          image: visitor.photoUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(visitor.photoUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: visitor.photoUrl.isEmpty
                            ? Icon(Icons.person_off, size: 30, color: Colors.red)
                            : null,
                      ),
                      title: Text(
                        visitor.visitorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          // Text(
                          //   'Visit #${visitor.visitNo}',
                          //   style: TextStyle(
                          //     color: Colors.grey[600],
                          //     fontSize: 14,
                          //   ),
                          // ),
                          Text(
                            'Meeting: ${visitor.personToVisit}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          if (visitor.inTime != null)
                            Text(
                              'Applied: ${_formatDateTime(visitor.inTime)}',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            'Reason: ${visitor.rejectionReason ?? 'Not specified'}',
                            style: TextStyle(
                              color: Colors.red[600],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}










// import 'package:flutter/material.dart';

// class RejectedVisitorScreen extends StatefulWidget {
//   const RejectedVisitorScreen({super.key});

//   @override
//   State<RejectedVisitorScreen> createState() => _RejectedVisitorScreenState();
// }

// class _RejectedVisitorScreenState extends State<RejectedVisitorScreen> {
//   // Sample data - replace with your actual data source
//   final List<Visitor> rejectedVisitors = [
//     Visitor(
//       id: 'V005',
//       name: 'David Wilson',
//       company: 'Test Corp',
//       purpose: 'Sales Meeting',
//       imageUrl: '',
//       date: 'Yesterday, 3:30 PM',
//       reason: 'No prior appointment',
//     ),
//     Visitor(
//       id: 'V006',
//       name: 'Lisa Ray',
//       company: 'Marketing Pro',
//       purpose: 'Product Demo',
//       imageUrl: '',
//       date: 'Today, 10:15 AM',
//       reason: 'Requested person not available',
//     ),
//     Visitor(
//       id: 'V007',
//       name: 'Robert Taylor',
//       company: 'Consulting Group',
//       purpose: 'Business Discussion',
//       imageUrl: '',
//       date: 'Today, 11:45 AM',
//       reason: 'Invalid documents',
//     ),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Rejected Visitors'),
//         centerTitle: true,
//       ),
//       body: rejectedVisitors.isEmpty
//           ? const Center(
//               child: Text(
//                 'No rejected visitors',
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//             )
//           : ListView.separated(
//               padding: const EdgeInsets.all(16),
//               itemCount: rejectedVisitors.length,
//               separatorBuilder: (context, index) => const SizedBox(height: 12),
//               itemBuilder: (context, index) {
//                 final visitor = rejectedVisitors[index];
//                 return Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.grey.withOpacity(0.1),
//                         spreadRadius: 2,
//                         blurRadius: 4,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: ListTile(
//                     leading: Container(
//                       width: 50,
//                       height: 50,
//                       decoration: BoxDecoration(
//                         color: Colors.red[50],
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(Icons.person_off, size: 30, color: Colors.red),
//                     ),
//                     title: Text(
//                       visitor.name,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 4),
//                         Text(
//                           visitor.company,
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 14,
//                           ),
//                         ),
//                         Text(
//                           visitor.purpose,
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 14,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           visitor.date,
//                           style: TextStyle(
//                             color: Colors.grey[700],
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Reason: ${visitor.reason}',
//                           style: TextStyle(
//                             color: Colors.red[600],
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }

// class Visitor {
//   final String id;
//   final String name;
//   final String company;
//   final String purpose;
//   final String imageUrl;
//   final String date;
//   final String reason;

//   Visitor({
//     required this.id,
//     required this.name,
//     required this.company,
//     required this.purpose,
//     required this.imageUrl,
//     required this.date,
//     required this.reason,
//   });
// }