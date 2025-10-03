import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visitor_management_system/Model/approved_visitor_model.dart';
import 'package:visitor_management_system/Services/emp_approved_service.dart';


class EmpApprovedScreen extends StatefulWidget {
  const EmpApprovedScreen({super.key});

  @override
  State<EmpApprovedScreen> createState() => _EmpApprovedScreenState();
}

class _EmpApprovedScreenState extends State<EmpApprovedScreen> {
  final EmpApprovedService _service = EmpApprovedService(
    baseUrl: 'http://143.110.185.182:8070', // Replace with your actual base URL
  );
  late Future<List<ApprovedVisitor>> _approvedVisitorsFuture;

  @override
  void initState() {
    super.initState();
    _approvedVisitorsFuture = _service.fetchApprovedVisitors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approved Visitors'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<ApprovedVisitor>>(
          future: _approvedVisitorsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No approved visitors found'));
            } else {
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  return _ApprovedVisitorCard(visitor: snapshot.data![index]);
                },
              );
            }
          },
        ),
      ),
    );
  }
}

class _ApprovedVisitorCard extends StatelessWidget {
  final ApprovedVisitor visitor;

  const _ApprovedVisitorCard({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  visitor.visitorName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(visitor.status),
                  backgroundColor: Colors.green.withOpacity(0.2),
                  labelStyle: const TextStyle(color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Name: ${visitor.visitorName}'),
            Text('Mobile: ${visitor.mobile}'),
            //Text('Visit Date: ${visitor.visitDate}'),
            //Text('Purpose: ${visitor.purpose}'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}








//properly working with dummy data-----------------------------------
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class EmpApprovedScreen extends StatelessWidget {
//   const EmpApprovedScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Approved Visitors'),
//         centerTitle: true,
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
//             const SizedBox(height: 16),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: 10, // Replace with actual data length
//                 itemBuilder: (context, index) {
//                   return _ApprovedVisitorCard(index: index);
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ApprovedVisitorCard extends StatelessWidget {
//   final int index;

//   const _ApprovedVisitorCard({required this.index});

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
//                   'Visitor ${index + 1}',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Chip(
//                   label: const Text('Approved'),
//                   backgroundColor: Colors.green.withOpacity(0.2),
//                   labelStyle: const TextStyle(color: Colors.green),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text('Name: John Doe'),
//             const Text('Mobile: 9876543210'),
//             const Text('Visit Date: 15-06-2023'),
//             const Text('Purpose: Meeting'),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }