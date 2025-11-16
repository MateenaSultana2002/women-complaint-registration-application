import 'package:flutter/material.dart';
import '../models/complaint.dart';
import 'user_dashboard_screen.dart';

class ConfirmationScreen extends StatelessWidget {
  final Complaint complaint;

  const ConfirmationScreen({super.key, required this.complaint});

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final culpritDetails = complaint.culpritDetails;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Submitted'),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'Thank You!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Your complaint has been submitted successfully.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 32),
                _buildSection(
                  'Complainant Details',
                  [
                    _buildDetailRow('Name', complaint.name),
                    _buildDetailRow('Age', complaint.age.toString()),
                    _buildDetailRow('Occupation', complaint.occupation),
                  ],
                ),
                _buildSection(
                  'Culprit Details',
                  [
                    _buildDetailRow('Name', culpritDetails['name'] as String),
                    _buildDetailRow('Age', culpritDetails['age'] as String),
                    _buildDetailRow(
                        'Gender', culpritDetails['gender'] as String),
                    _buildDetailRow(
                        'Address', culpritDetails['address'] as String),
                    _buildDetailRow(
                        'Occupation', culpritDetails['occupation'] as String),
                  ],
                ),
                _buildSection(
                  'Complaint Information',
                  [
                    _buildDetailRow('Category', complaint.category),
                    _buildDetailRow('Description', complaint.description),
                    _buildDetailRow('Reference ID', complaint.id),
                    _buildDetailRow(
                      'Submitted on',
                      complaint.createdAt.toString().split('.')[0],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'What\'s Next?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. Our team will review your complaint\n'
                  '2. You will be notified of any updates\n'
                  '3. You can track your complaint status in "Track Status"',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to dashboard
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDashboardScreen(
                            userId: complaint.userId,
                            userName: complaint.userName,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text(
                      'Return to Home',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
