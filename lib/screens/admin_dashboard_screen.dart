import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _storageService = StorageService();
  final _commentController = TextEditingController();
  final _handlerIdController = TextEditingController();
  final _handlerNameController = TextEditingController();
  List<Complaint> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _handlerIdController.dispose();
    _handlerNameController.dispose();
    super.dispose();
  }

  Future<void> _loadComplaints() async {
    try {
      final complaints = await _storageService.getComplaints();
      if (!mounted) return;
      setState(() {
        _complaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error loading complaints: ${e.toString()}'),
        backgroundColor: Colors.red,
      ));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateComplaint(Complaint complaint, {String? newStatus, Map<String, dynamic>? newComment}) async {
    try {
      final updatedComplaint = Complaint(
        id: complaint.id,
        name: complaint.name,
        age: complaint.age,
        occupation: complaint.occupation,
        culpritDetails: complaint.culpritDetails,
        category: complaint.category,
        description: complaint.description,
        userId: complaint.userId,
        userName: complaint.userName,
        userEmail: complaint.userEmail,
        createdAt: complaint.createdAt,
        status: newStatus ?? complaint.status,
        attachments: complaint.attachments,
        adminComments: newComment != null 
          ? [...complaint.adminComments, newComment]
          : complaint.adminComments,
        contactNumber: complaint.contactNumber,
        address: complaint.address,
        assignedTo: complaint.assignedTo,
        assignedToName: complaint.assignedToName,
        assignedAt: complaint.assignedAt,
      );
      await _storageService.updateComplaint(updatedComplaint);
      _commentController.clear();
      await _loadComplaints();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error updating complaint: ${e.toString()}'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> _assignComplaint(Complaint complaint) async {
    _handlerIdController.clear();
    _handlerNameController.clear();
    
    BuildContext dialogContext;
    final result = await showDialog<Map<String, String>?>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        dialogContext = ctx;
        return AlertDialog(
          title: const Text('Assign Complaint'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _handlerIdController,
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
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final handlerId = _handlerIdController.text.trim();
                final handlerName = _handlerNameController.text.trim();
                
                if (handlerId.isEmpty || handlerName.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).clearSnackBars();
                  ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(
                    content: Text('Please enter both handler ID and name'),
                    backgroundColor: Colors.red,
                  ));
                  return;
                }
                Navigator.pop(ctx, {
                  'id': handlerId,
                  'name': handlerName,
                });
              },
              child: const Text('Assign'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    try {
      final updatedComplaint = Complaint(
        id: complaint.id,
        name: complaint.name,
        age: complaint.age,
        occupation: complaint.occupation,
        culpritDetails: complaint.culpritDetails,
        category: complaint.category,
        description: complaint.description,
        userId: complaint.userId,
        userName: complaint.userName,
        userEmail: complaint.userEmail,
        createdAt: complaint.createdAt,
        status: 'Assigned',
        attachments: complaint.attachments,
        adminComments: [
          ...complaint.adminComments,
          {
            'comment': 'Assigned to ${result['name']}',
            'timestamp': DateTime.now().toIso8601String(),
          }
        ],
        contactNumber: complaint.contactNumber,
        address: complaint.address,
        assignedTo: result['id'],
        assignedToName: result['name'],
        assignedAt: DateTime.now(),
      );

      await _storageService.updateComplaint(updatedComplaint);
      await _loadComplaints();

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Complaint assigned successfully'),
        backgroundColor: Colors.green,
      ));
    } catch (e, stackTrace) {
      print('Error assigning complaint: $e\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error assigning complaint: $e'),
        duration: const Duration(seconds: 5),
        backgroundColor: Colors.red,
      ));
    }
  }

  Widget _buildDetailRow(String label, String value) =>
    Row(children: [
      Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(value),
    ]);

  Widget _buildComplaintCard(Complaint complaint) => Card(
    margin: const EdgeInsets.all(8),
    child: ExpansionTile(
      title: Text('Complaint by ${complaint.userName}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status: ${complaint.status} | Category: ${complaint.category}'),
          if (complaint.assignedToName != null)
            Text('Assigned to: ${complaint.assignedToName}'),
        ],
      ),
      children: [Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Name', complaint.name),
            _buildDetailRow('Age', complaint.age.toString()),
            _buildDetailRow('Occupation', complaint.occupation),
            _buildDetailRow('Contact', complaint.contactNumber),
            _buildDetailRow('Address', complaint.address),
            _buildDetailRow('Category', complaint.category),
            const SizedBox(height: 16),
            const Text('Culprit Details:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...['name', 'age', 'gender', 'address', 'occupation'].map((field) =>
              _buildDetailRow(field.toUpperCase()[0] + field.substring(1), 
                complaint.culpritDetails[field] as String)),
            const SizedBox(height: 16),
            _buildDetailRow('Description', complaint.description),
            Text('Filed on: ${complaint.createdAt}'),
            const Divider(),
            Row(
              children: [
                const Text('Update Status: '),
                DropdownButton<String>(
                  value: ['Pending Review', 'Under Investigation', 'Resolved', 'Rejected']
                    .contains(complaint.status) ? complaint.status : 'Pending Review',
                  items: ['Pending Review', 'Under Investigation', 'Resolved', 'Rejected']
                    .map((value) => DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    )).toList(),
                  onChanged: (value) => value != null ? 
                    _updateComplaint(complaint, newStatus: value) : null,
                ),
                const Spacer(),
                if (complaint.assignedTo == null)
                  TextButton(
                    onPressed: () => _assignComplaint(complaint),
                    child: const Text('Assign Handler'),
                  ),
              ],
            ),
            const Divider(),
            const Text('Admin Comments:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...complaint.adminComments.map((comment) => Padding(
              padding: const EdgeInsets.only(left: 8, top: 4, bottom: 4),
              child: Text('${comment['comment']} (${DateTime.parse(comment['timestamp'] as String)})'),
            )),
            Row(children: [
              Expanded(child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  hintText: 'Add a comment...',
                  border: OutlineInputBorder(),
                ),
              )),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _commentController.text.isNotEmpty ? 
                  _updateComplaint(complaint, newComment: {
                    'comment': _commentController.text,
                    'timestamp': DateTime.now().toIso8601String(),
                  }) : null,
              ),
            ]),
          ],
        ),
      )],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _complaints.length,
                itemBuilder: (_, index) => _buildComplaintCard(_complaints[index]),
              ),
      ),
    );
  }
}
