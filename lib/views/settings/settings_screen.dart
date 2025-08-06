import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_business_manager/controllers/auth_controller.dart';
import 'package:smart_business_manager/controllers/subscription_controller.dart';
import 'package:smart_business_manager/utils/app_routes.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final SubscriptionController subscriptionController = Get.find<SubscriptionController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Information
            Text(
              'Shop Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            
            Obx(() => Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            authController.currentShop?.name.substring(0, 1).toUpperCase() ?? 'S',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authController.currentShop?.name ?? 'Shop Name',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                authController.currentShop?.ownerName ?? 'Owner Name',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                authController.currentShop?.email ?? 'email@example.com',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _showEditShopDialog(context),
                        child: const Text('Edit Shop Information'),
                      ),
                    ),
                  ],
                ),
              ),
            )),

            const SizedBox(height: 24),

            // Subscription
            Text(
              'Subscription',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            
            Obx(() => Card(
              child: ListTile(
                leading: Icon(
                  subscriptionController.isPremium ? Icons.star : Icons.star_border,
                  color: subscriptionController.isPremium ? Colors.orange : Colors.grey,
                ),
                title: Text(subscriptionController.getSubscriptionStatusText()),
                subtitle: subscriptionController.isPremium && subscriptionController.subscriptionExpiry != null
                    ? Text('Expires: ${subscriptionController.subscriptionExpiry!.day}/${subscriptionController.subscriptionExpiry!.month}/${subscriptionController.subscriptionExpiry!.year}')
                    : const Text('Basic features only'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => Get.toNamed(AppRoutes.subscription),
              ),
            )),

            const SizedBox(height: 24),

            // App Settings
            Text(
              'App Settings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text('Notifications'),
                    subtitle: const Text('Manage notification preferences'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showComingSoon('Notifications'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.backup),
                    title: const Text('Data Backup'),
                    subtitle: const Text('Backup and restore data'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showComingSoon('Data Backup'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text('Security'),
                    subtitle: const Text('Password and security settings'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showComingSoon('Security'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Support
            Text(
              'Support',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text('Help & FAQ'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showComingSoon('Help & FAQ'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.contact_support),
                    title: const Text('Contact Support'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showComingSoon('Contact Support'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('About'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout
            Card(
              color: Colors.red[50],
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red[600]),
                title: Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _showLogoutConfirmation(),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showEditShopDialog(BuildContext context) {
    final authController = Get.find<AuthController>();
    final shop = authController.currentShop;
    
    if (shop == null) return;

    final nameController = TextEditingController(text: shop.name);
    final ownerController = TextEditingController(text: shop.ownerName);
    final phoneController = TextEditingController(text: shop.phone);
    final addressController = TextEditingController(text: shop.address);

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Shop Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Shop Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ownerController,
                decoration: const InputDecoration(
                  labelText: 'Owner Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedShop = shop.copyWith(
                name: nameController.text.trim(),
                ownerName: ownerController.text.trim(),
                phone: phoneController.text.trim(),
                address: addressController.text.trim(),
              );
              
              final success = await authController.updateShop(updatedShop);
              if (success) {
                Get.back();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(String feature) {
    Get.snackbar(
      'Coming Soon',
      '$feature will be available in future updates',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Smart Business Manager',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.store,
          size: 30,
          color: Colors.white,
        ),
      ),
      children: [
        const Text('A comprehensive business management solution for small and medium businesses.'),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Product and category management'),
        const Text('• Sales and inventory tracking'),
        const Text('• Customer management'),
        const Text('• Receipt generation'),
        const Text('• Cloud storage (Premium)'),
      ],
    );
  }

  void _showLogoutConfirmation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.find<AuthController>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

