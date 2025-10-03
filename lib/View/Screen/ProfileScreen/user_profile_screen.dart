//BottomBar Navigation Issue Solved properly working for respective dashboard------------------------------------
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visitor_management_system/View/Screen/AuthScreen/login_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/employee_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/host_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/DashboardScreen/security_dashboard_screen.dart';
import 'package:visitor_management_system/View/Screen/notification_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userType;
  final String employeeId;
  final String name;
  final String dob;
  final String mobile;
  final String jobTitle;

  const ProfileScreen({
    super.key,
    required this.userType,
    required this.employeeId,
    required this.name,
    required this.dob,
    required this.mobile,
    required this.jobTitle,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditing = false;
  File? _profileImage; // Store the selected image
  final ImagePicker _picker = ImagePicker();

  late String employeeId;
  late String name;
  late String dob;
  late String mobile;
  late String jobTitle;

  final Color _primaryColor = const Color(0xFF006E80);

  @override
  void initState() {
    super.initState();
    employeeId = widget.employeeId;
    name = widget.name;
    dob = widget.dob;
    mobile = widget.mobile;
    jobTitle = widget.jobTitle;
  }

  // Function to pick an image from the gallery
  Future<void> _pickImage() async {
    if (!isEditing) return; // Allow image picking only in edit mode
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _editField(String title, String currentValue, Function(String) onSave) {
    TextEditingController controller = TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onSave(controller.text.trim());
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 0,
        title: const Text("Profile", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'edit') {
                setState(() => isEditing = !isEditing);
              } else if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit, color: Colors.black54, size: 20),
                    const SizedBox(width: 8),
                    Text(isEditing ? 'Done Editing' : 'Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.black54, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: _profileImage != null
                      ? FileImage(_profileImage!)
                      : const AssetImage('assets/images/avatar.jpg') as ImageProvider,
                ),
                if (isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: _primaryColor,
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FBFF),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildProfileField("Employee ID", employeeId, Icons.badge, null),
                  _buildProfileField("Name", name, Icons.person, () {
                    if (isEditing) _editField("Name", name, (value) => setState(() => name = value));
                  }),
                  _buildProfileField("Date of Birth", dob, Icons.cake, () {
                    if (isEditing) _editField("Date of Birth", dob, (value) => setState(() => dob = value));
                  }),
                  _buildProfileField("Mobile", mobile, Icons.phone, () {
                    if (isEditing) _editField("Mobile", mobile, (value) => setState(() => mobile = value));
                  }),
                  _buildProfileField("Job Title", jobTitle, Icons.work, () {
                    if (isEditing) _editField("Job Title", jobTitle, (value) => setState(() => jobTitle = value));
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: 2,
        selectedItemColor: _primaryColor,
        unselectedItemColor: Colors.black,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 0) {
            Widget targetScreen = widget.userType == 'Security'
                ? const SecurityDashboardScreen()
                : widget.userType == 'Employee'
                    ? const DashboardScreen()
                //: widget.userType == 'Host'    
                    : const HostDashboardScreen();
            Navigator.push( 
              context,
              MaterialPageRoute(builder: (_) => targetScreen),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NotificationScreen(
                  userType: widget.userType,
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

  Widget _buildProfileField(
    String label,
    String value,
    IconData icon,
    VoidCallback? onEdit,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: _primaryColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (isEditing && onEdit != null)
              IconButton(
                icon: Icon(Icons.edit, color: _primaryColor, size: 20),
                onPressed: onEdit,
              ),
          ],
        ),
        const Divider(height: 20),
      ],
    );
  }
}
