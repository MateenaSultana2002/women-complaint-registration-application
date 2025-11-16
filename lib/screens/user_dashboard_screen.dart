import 'package:flutter/material.dart';
import 'complaint_screen.dart';
import 'my_complaints_screen.dart';
import 'track_status_screen.dart';

class UserDashboardScreen extends StatelessWidget {
  final String userId;
  final String userName;

  const UserDashboardScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context)
                .pushNamedAndRemoveUntil('/', (route) => false),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Welcome, $userName',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 32),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_circle_outline, color: Colors.pink),
              title: const Text('Register New Complaint'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ComplaintScreen(userId: userId),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history, color: Colors.pink),
              title: const Text('View Previous Complaints'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyComplaintsScreen(userId: userId),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.track_changes, color: Colors.pink),
              title: const Text('Track Complaint Status'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrackStatusScreen(userId: userId),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
