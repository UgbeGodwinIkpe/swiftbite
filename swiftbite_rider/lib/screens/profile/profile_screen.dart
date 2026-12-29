import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<AuthProvider>().rider;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body:  SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 45,
                backgroundColor: Colors.deepOrange,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),
        
              const SizedBox(height: 20),
        
              Text(
                rider?.name ?? 'Rider',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
        
              const SizedBox(height: 8),
        
              const Text(
                'SwiftBite Delivery Partner',
                style: TextStyle(color: Colors.grey),
              ),
        
              const SizedBox(height: 30),
        
              ProfileInfoTile(
                icon: Icons.person_outline,
                title: 'Full Name',
                value: rider?.name ?? 'Not available',
              ),
        
              ProfileInfoTile(
                icon: Icons.email_outlined,
                title: 'Email Address',
                value: rider?.email ?? 'Not available',
              ),
        
              ProfileInfoTile(
                icon: Icons.phone_outlined,
                title: 'Phone Number',
                value: rider?.phone.isNotEmpty == true
                    ? rider!.phone
                    : 'Not available',
              ),
        
              ProfileInfoTile(
                icon: Icons.delivery_dining,
                title: 'Account Role',
                value: rider?.role ?? 'Delivery',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.deepOrange,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}