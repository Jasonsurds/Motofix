import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text('Partner Approvals', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final apps = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index].data() as Map<String, dynamic>;
              final appId = apps[index].id;
              return _buildApplicationCard(context, appId, app);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 80, color: Colors.blueGrey[100]),
          const SizedBox(height: 16),
          Text(
            'No pending applications',
            style: TextStyle(color: Colors.blueGrey[300], fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            'Check back later for new partners.',
            style: TextStyle(color: Colors.blueGrey[200], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, String id, Map<String, dynamic> data) {
    final String role = data['role'] ?? 'vendor';
    final bool isVendor = role == 'vendor';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isVendor ? const Color(0xFFE8EFFF) : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  role.toUpperCase(),
                  style: TextStyle(
                    color: isVendor ? const Color(0xFF2E5BFF) : const Color(0xFF00C853),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'New Application',
                style: TextStyle(color: Colors.blueGrey[200], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data['fullName'] ?? 'Unknown Name',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
          ),
          Text(
            data['email'] ?? 'No Email',
            style: TextStyle(color: Colors.blueGrey[400], fontSize: 14),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.phone_outlined, data['phone'] ?? 'No Phone'),
          _buildInfoRow(Icons.location_on_outlined, data['address'] ?? 'No Address Provided'),
          _buildInfoRow(
            isVendor ? Icons.storefront_outlined : Icons.motorcycle_outlined,
            data['details'] ?? 'No Details Provided',
          ),
          const SizedBox(height: 16),
          const Text('Documents', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E), fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildDocThumbnail(context, isVendor ? 'Permit' : 'License', data['doc1Url']),
              const SizedBox(width: 12),
              _buildDocThumbnail(context, isVendor ? 'ID' : 'OR/CR', data['doc2Url']),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _handleAction(context, id, 'rejected'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAction(context, id, 'approved', data: data),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E5BFF),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Approve', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocThumbnail(BuildContext context, String label, String? url) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (url != null) {
            showDialog(
              context: context,
              builder: (context) => Dialog(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.network(url),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                  ],
                ),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD0E0FF)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              if (url != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(url, height: 60, width: double.infinity, fit: BoxFit.cover),
                )
              else
                const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey[300]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF1A237E), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String id, String status, {Map<String, dynamic>? data}) async {
    final bool isApprove = status == 'approved';
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isApprove ? 'Approve Application?' : 'Reject Application?'),
        content: Text('Are you sure you want to $status this ${data?['role'] ?? 'application'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(isApprove ? 'Approve' : 'Reject', style: TextStyle(color: isApprove ? Colors.blue : Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      if (isApprove && data != null) {
        final authService = AuthService();
        final password = data['password'] ?? 'motofix12345'; 
        
        final result = await authService.createRoleAccount(
          fullName: data['fullName'],
          email: data['email'],
          password: password,
          role: data['role'],
        );

        if (!result['success']) {
          throw Exception(result['error']);
        }
      }

      await FirebaseFirestore.instance.collection('applications').doc(id).update({
        'status': status,
        'processedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Application $status successfully!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing application: $e')),
        );
      }
    }
  }
}
