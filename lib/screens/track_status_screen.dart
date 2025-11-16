import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';

class TrackStatusScreen extends StatefulWidget {
  final String userId;
  
  const TrackStatusScreen({
    super.key,
    required this.userId,
  });

  @override
  State<TrackStatusScreen> createState() => _TrackStatusScreenState();
}

class _TrackStatusScreenState extends State<TrackStatusScreen> {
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

  Widget _buildStatusCard(Complaint complaint, int index) => Card(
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Complaint #${index + 1}', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Category: ${complaint.category}',
              style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            if (complaint.assignedToName != null)
              Text('Handler: ${complaint.assignedToName}',
                style: TextStyle(color: Colors.blue[700], fontSize: 14)),
          ]),
        ),
        Chip(
          backgroundColor: _getStatusColor(complaint.status).withOpacity(0.1),
          label: Text(complaint.status,
            style: TextStyle(color: _getStatusColor(complaint.status))),
        ),
      ]),
      children: [Padding(
        padding: const EdgeInsets.all(16),
        child: _buildStatusTimeline(complaint),
      )],
    ),
  );

  Widget _buildStatusTimeline(Complaint complaint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Status Timeline', 
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 16),
      // Initial submission
      _buildTimelineItem(
        date: complaint.createdAt,
        title: 'Complaint Submitted',
        description: 'Your complaint has been successfully registered.',
        icon: Icons.create,
        color: Colors.green,
      ),
      // Assignment status
      if (complaint.assignedAt != null)
        _buildTimelineItem(
          date: complaint.assignedAt!,
          title: 'Handler Assigned',
          description: 'Your complaint has been assigned to ${complaint.assignedToName}.',
          icon: Icons.person_add,
          color: Colors.blue,
        ),
      // Admin comments as timeline items
      ...complaint.adminComments.map((comment) => _buildTimelineItem(
        date: DateTime.parse(comment['timestamp'] as String),
        title: 'Status Update',
        description: comment['comment'] as String,
        icon: Icons.update,
        color: Colors.purple,
      )),
      // Current status
      if (complaint.status == 'Resolved' || complaint.status == 'Rejected')
        _buildTimelineItem(
          date: DateTime.now(),
          title: complaint.status,
          description: 'Your complaint has been ${complaint.status.toLowerCase()}.',
          icon: complaint.status == 'Resolved' ? Icons.check_circle : Icons.cancel,
          color: _getStatusColor(complaint.status),
        ),
    ],
  );

  Widget _buildTimelineItem({
    required DateTime date,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) => Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                date.toString().split('.')[0],
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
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
      title: const Text('Track Status'),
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
            itemBuilder: (_, i) => _buildStatusCard(_complaints[i], i),
          ),
  );
}
