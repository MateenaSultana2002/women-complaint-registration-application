import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';
import 'confirmation_screen.dart';

class ComplaintScreen extends StatefulWidget {
  final String userId;
  
  const ComplaintScreen({
    super.key,
    required this.userId,
  });

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storageService = StorageService();
  
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _occupationController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController(); 
  final _culpritNameController = TextEditingController();
  final _culpritAgeController = TextEditingController();
  final _culpritAddressController = TextEditingController();
  final _culpritOccupationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedGender = 'Male';
  String _selectedCategory = 'Sexual Harassment';

  final _categories = ['Sexual Harassment', 'Rape', 'Domestic Violence', 
    'Workplace Harassment', 'Stalking', 'Dowry Harassment', 
    'Cyber Harassment', 'Physical Assault', 'Verbal Abuse', 'Other'];

  final _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await _storageService.getUserData(widget.userId);
      if (userData != null && mounted) {
        setState(() {
          _nameController.text = userData['name'] as String;
          _emailController.text = userData['email'] as String;
        });
      }
    } catch (e) {
      // Only show error for actual errors, not for missing data
      if (!mounted) return;
      debugPrint('User data not found or error: $e');
    }
  }

  @override
  void dispose() {
    for (var controller in [_nameController, _ageController, _occupationController, 
     _contactNumberController, _addressController, _emailController,
     _culpritNameController, _culpritAgeController, _culpritAddressController, 
     _culpritOccupationController, _descriptionController]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;
    
    try {
      final complaint = Complaint(
        id: const Uuid().v4(),
        name: _nameController.text,
        age: int.parse(_ageController.text),
        occupation: _occupationController.text,
        contactNumber: _contactNumberController.text,
        address: _addressController.text,
        culpritDetails: {
          'name': _culpritNameController.text,
          'age': _culpritAgeController.text,
          'gender': _selectedGender,
          'address': _culpritAddressController.text,
          'occupation': _culpritOccupationController.text,
        },
        category: _selectedCategory,
        description: _descriptionController.text,
        userId: widget.userId,
        userName: _nameController.text,
        userEmail: _emailController.text,
        createdAt: DateTime.now(),
        status: 'Pending Review',
        adminComments: const [],
        attachments: const [],
      );

      await _storageService.saveComplaint(complaint);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmationScreen(complaint: complaint)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error submitting complaint: $e'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Widget _buildField(TextEditingController controller, String label, 
      {IconData? icon, bool isMultiLine = false, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
        ),
        maxLines: isMultiLine ? 3 : 1,
        keyboardType: keyboardType,
        validator: (v) => v?.isEmpty == true ? 'Please enter $label' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Register Complaint')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildField(_nameController, 'Name', icon: Icons.person),
            _buildField(_emailController, 'Email', 
                icon: Icons.email, keyboardType: TextInputType.emailAddress),
            _buildField(_ageController, 'Age', 
                icon: Icons.calendar_today, keyboardType: TextInputType.number),
            _buildField(_occupationController, 'Occupation', icon: Icons.work),
            _buildField(_contactNumberController, 'Contact', 
                icon: Icons.phone, keyboardType: TextInputType.phone),
            _buildField(_addressController, 'Address', 
                icon: Icons.location_on, isMultiLine: true),
            const Divider(height: 32),
            const Text('Culprit Information', 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildField(_culpritNameController, 'Name', icon: Icons.person),
            _buildField(_culpritAgeController, 'Age', 
                icon: Icons.calendar_today, keyboardType: TextInputType.number),
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _selectedGender = v!),
            ),
            _buildField(_culpritAddressController, 'Address', 
                icon: Icons.location_on, isMultiLine: true),
            _buildField(_culpritOccupationController, 'Occupation', icon: Icons.work),
            const Divider(height: 32),
            const Text('Complaint Details', 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _selectedCategory = v!),
            ),
            _buildField(_descriptionController, 'Description', 
                icon: Icons.description, isMultiLine: true),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitComplaint,
              child: const Text('Submit Complaint'),
            ),
          ],
        ),
      ),
    ),
  );
}
