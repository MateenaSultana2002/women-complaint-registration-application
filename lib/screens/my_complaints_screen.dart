import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';

class MyComplaintsScreen extends StatefulWidget {
  final String userId;
  
  const MyComplaintsScreen({
    super.key,
    required this.userId,
  });

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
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
      final complaints = await _storageService.getUserComplaints(widget.userId);
      if (!mounted) return;
      
      setState(() {
        _complaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error loading complaints: $e'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Widget _buildComplaintCard(Complaint complaint, int index) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: ExpansionTile(
      title: Row(children: [
        CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor,
          child: Text('${index + 1}', 
            style: const TextStyle(color: Colors.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Complaint #${index + 1}', 
                style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Category: ${complaint.category}',
                style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              if (complaint.assignedToName != null)
                Text('Handler: ${complaint.assignedToName}',
                  style: TextStyle(color: Colors.blue[700], fontSize: 14)),
            ],
          ),
        ),
        Chip(
          backgroundColor: _getStatusColor(complaint.status).withOpacity(0.1),
          label: Text(complaint.status,
            style: TextStyle(color: _getStatusColor(complaint.status))),
        ),
      ]),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildDetailSection('Complaint Details', [
              _buildDetailRow('Description', complaint.description),
              _buildDetailRow('Filed on', 
                complaint.createdAt.toString().split('.')[0]),
              if (complaint.assignedAt != null)
                _buildDetailRow('Assigned on', 
                  complaint.assignedAt!.toString().split('.')[0]),
            ]),
            const SizedBox(height: 16),
            _buildDetailSection('Culprit Information', [
              _buildDetailRow('Name', complaint.culpritDetails['name'] as String),
              _buildDetailRow('Age', complaint.culpritDetails['age'] as String),
              _buildDetailRow('Gender', complaint.culpritDetails['gender'] as String),
              _buildDetailRow('Address', complaint.culpritDetails['address'] as String),
              _buildDetailRow('Occupation', complaint.culpritDetails['occupation'] as String),
            ]),
            if (complaint.adminComments.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildDetailSection(
                'Admin Comments',
                complaint.adminComments.map((comment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(comment['comment'] as String),
                      Text(
                        DateTime.parse(comment['timestamp'] as String)
                            .toString()
                            .split('.')[0],
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ],
          ]),
        ),
      ],
    ),
  );

  Widget _buildDetailSection(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...children,
    ],
  );

  Widget _buildDetailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text('$label:', 
            style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending review': return Colors.orange;
      case 'assigned': return Colors.blue;
      case 'under investigation': return Colors.purple;
      case 'resolved': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Complaints'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadComplaints,
        ),
      ],
    ),
    body: _isLoading
      ? const Center(child: CircularProgressIndicator())
      : _complaints.isEmpty
        ? const Center(child: Text('No complaints found'))
        : ListView.builder(
            itemCount: _complaints.length,
            itemBuilder: (context, index) => 
              _buildComplaintCard(_complaints[index], index),
          ),
  );
}
