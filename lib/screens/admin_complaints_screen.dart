import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';
import 'admin_assign_screen.dart';

class AdminComplaintsScreen extends StatefulWidget {
  final String adminId;

  const AdminComplaintsScreen({
    super.key,
    required this.adminId,
  });

  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  final _storageService = StorageService();
  List<Complaint> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    try {
      final complaints = await _storageService.getComplaints();
      setState(() {
        _complaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading complaints: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _assignComplaint(Complaint complaint) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminAssignScreen(
          complaint: complaint,
          adminId: widget.adminId,
        ),
      ),
    );

    if (result == true) {
      _loadComplaints();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _complaints.length,
              itemBuilder: (context, index) {
                final complaint = _complaints[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text(complaint.category),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status: ${complaint.status}'),
                        if (complaint.assignedToName != null)
                          Text('Assigned to: ${complaint.assignedToName}'),
                      ],
                    ),
                    trailing: complaint.status == 'Pending Review'
                        ? TextButton(
                            onPressed: () => _assignComplaint(complaint),
                            child: const Text('Assign'),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}
