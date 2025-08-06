import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_business_manager/controllers/subscription_controller.dart';

class SubscriptionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SubscriptionController subscriptionController = Get.find<SubscriptionController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription'),
      ),
      body: Obx(() {
        if (subscriptionController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Status
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            subscriptionController.isPremium ? Icons.star : Icons.star_border,
                            color: subscriptionController.isPremium ? Colors.orange : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Current Plan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: subscriptionController.isPremium 
                              ? Colors.orange[100] 
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          subscriptionController.getSubscriptionStatusText(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: subscriptionController.isPremium 
                                ? Colors.orange[800] 
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                      if (subscriptionController.isPremium && subscriptionController.subscriptionExpiry != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Expires on: ${subscriptionController.subscriptionExpiry!.day}/${subscriptionController.subscriptionExpiry!.month}/${subscriptionController.subscriptionExpiry!.year}',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                        if (subscriptionController.getDaysUntilExpiry() <= 7)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Your subscription expires in ${subscriptionController.getDaysUntilExpiry()} days!',
                              style: TextStyle(
                                color: Colors.red[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Features Comparison
              Text(
                'Features',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildFeatureRow('Local Storage', true, true),
                      _buildFeatureRow('Product Management', true, true),
                      _buildFeatureRow('Category Management', true, true),
                      _buildFeatureRow('Basic Sales', true, true),
                      const Divider(),
                      _buildFeatureRow('Cloud Storage', false, true),
                      _buildFeatureRow('Email Receipts', false, true),
                      _buildFeatureRow('Advanced Analytics', false, true),
                      _buildFeatureRow('Priority Support', false, true),
                      _buildFeatureRow('Data Backup', false, true),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Subscription Plans
              if (!subscriptionController.isPremium) ...[
                Text(
                  'Upgrade Plans',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),

                ...subscriptionController.getSubscriptionPlans().entries.map((entry) {
                  final planKey = entry.key;
                  final planData = entry.value;
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                planData['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                planData['price'],
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            planData['duration'],
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...planData['features'].map<Widget>((feature) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.green,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(feature),
                                ],
                              ),
                            );
                          }).toList(),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _showUpgradeConfirmation(planKey, planData),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                              ),
                              child: Text('Choose ${planData['name']}'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ] else ...[
                // Downgrade option for premium users
                Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning, color: Colors.red[600]),
                            const SizedBox(width: 8),
                            Text(
                              'Downgrade to Free',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[800],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You will lose access to cloud storage and premium features.',
                          style: TextStyle(
                            color: Colors.red[700],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => _showDowngradeConfirmation(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[600],
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Downgrade to Free'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFeatureRow(String feature, bool freeHas, bool premiumHas) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(feature),
          ),
          Expanded(
            child: Icon(
              freeHas ? Icons.check : Icons.close,
              color: freeHas ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          Expanded(
            child: Icon(
              premiumHas ? Icons.check : Icons.close,
              color: premiumHas ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _showUpgradeConfirmation(String planKey, Map<String, dynamic> planData) {
    Get.dialog(
      AlertDialog(
        title: Text('Upgrade to ${planData['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You are about to upgrade to ${planData['name']} for ${planData['price']}.'),
            const SizedBox(height: 12),
            Text('This will enable:'),
            const SizedBox(height: 8),
            ...planData['features'].map<Widget>((feature) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(Icons.check, size: 16, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(child: Text(feature)),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final subscriptionController = Get.find<SubscriptionController>();
              final success = await subscriptionController.upgradeToPremium(planKey);
              if (success) {
                Get.back();
              }
            },
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  void _showDowngradeConfirmation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Downgrade to Free'),
        content: const Text(
          'Are you sure you want to downgrade to the free plan? You will lose access to cloud storage and premium features.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final subscriptionController = Get.find<SubscriptionController>();
              final success = await subscriptionController.downgradeToFree();
              if (success) {
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Downgrade'),
          ),
        ],
      ),
    );
  }
}

