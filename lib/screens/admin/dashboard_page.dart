import 'package:flutter/material.dart';
import '../../widgets/stat_card.dart';
import '../../services/auth_service.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withAlpha(25),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 32),
                  _buildStatsGrid(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Repairs',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _buildRepairsList()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AuthService authService = AuthService();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MotoFix Dashboard',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text('Welcome back, Admin'),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: () async {
                await authService.signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                }
              },
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              tooltip: 'Logout',
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(51),
              child: const Icon(Icons.person, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        StatCard(
          title: 'Total Repairs',
          value: '1,284',
          icon: Icons.build,
          color: Colors.blue,
        ),
        StatCard(
          title: 'In Progress',
          value: '42',
          icon: Icons.pending_actions,
          color: Colors.orange,
        ),
        StatCard(
          title: 'Ready',
          value: '12',
          icon: Icons.check_circle_outline,
          color: Colors.green,
        ),
        StatCard(
          title: 'Revenue',
          value: '\$12.4k',
          icon: Icons.attach_money,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildRepairsList() {
    final repairs = [
      {'bike': 'Yamaha R1', 'customer': 'John Doe', 'status': 'Fixing Engine', 'progress': 0.6},
      {'bike': 'Ducati Panigale', 'customer': 'Jane Smith', 'status': 'Brake Check', 'progress': 0.9},
      {'bike': 'Honda CBR600', 'customer': 'Mike Ross', 'status': 'Tire Change', 'progress': 0.2},
    ];

    return ListView.builder(
      itemCount: repairs.length,
      itemBuilder: (context, index) {
        final item = repairs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.motorcycle, color: Colors.blue),
            ),
            title: Text(item['bike'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${item['customer']} • ${item['status']}'),
            trailing: SizedBox(
              width: 60,
              child: LinearProgressIndicator(
                value: item['progress'] as double,
                backgroundColor: Colors.grey[800],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
      },
    );
  }
}
