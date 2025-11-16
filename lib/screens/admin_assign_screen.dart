import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';

class AdminAssignScreen extends StatefulWidget {
  final Complaint complaint;
  final String adminId;

  const AdminAssignScreen({
    super.key,
    required this.complaint,
    required this.adminId,
  });

  @override
  State<AdminAssignScreen> createState() => _AdminAssignScreenState();
}

class _AdminAssignScreenState extends State<AdminAssignScreen> {
  final _storageService = StorageService();
  final _handlerController = TextEditingController();
  final _handlerNameController = TextEditingController();
  bool _isLoading = false;

  Future<void> _assignComplaint() async {
    if (_handlerController.text.isEmpty || _handlerNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedComplaint = Complaint(
        id: widget.complaint.id,
        name: widget.complaint.name,
        age: widget.complaint.age,
        occupation: widget.complaint.occupation,
        contactNumber: widget.complaint.contactNumber,
        address: widget.complaint.address,
        culpritDetails: widget.complaint.culpritDetails,
        category: widget.complaint.category,
        description: widget.complaint.description,
        userId: widget.complaint.userId,
        userName: widget.complaint.userName,
        userEmail: widget.complaint.userEmail,
        createdAt: widget.complaint.createdAt,
        attachments: widget.complaint.attachments,
        status: 'Assigned',
        adminComments: [
          ...widget.complaint.adminComments,
          {
            'comment': 'Assigned to ${_handlerNameController.text}',
            'timestamp': DateTime.now().toIso8601String(),
            'adminId': widget.adminId,
          }
        ],
        assignedTo: _handlerController.text,
        assignedToName: _handlerNameController.text,
        assignedAt: DateTime.now(),
      );

      await _storageService.updateComplaint(updatedComplaint);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error assigning complaint: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Complaint')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _handlerController,
              decoration: const InputDecoration(
                labelText: 'Handler ID',
                hintText: 'Enter handler ID',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _handlerNameController,
              decoration: const InputDecoration(
                labelText: 'Handler Name',
                hintText: 'Enter handler name',
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _assignComplaint,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Assign Complaint'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _handlerController.dispose();
    _handlerNameController.dispose();
    super.dispose();
  }
}
