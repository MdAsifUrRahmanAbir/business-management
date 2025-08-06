import 'package:get/get.dart';
import 'package:smart_business_manager/services/storage_service.dart';
import 'package:smart_business_manager/controllers/auth_controller.dart';

class SubscriptionController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  final RxBool _isPremium = false.obs;
  final RxString _subscriptionType = 'free'.obs;
  final Rx<DateTime?> _subscriptionExpiry = Rx<DateTime?>(null);
  final RxBool _isLoading = false.obs;

  bool get isPremium => _isPremium.value;
  String get subscriptionType => _subscriptionType.value;
  DateTime? get subscriptionExpiry => _subscriptionExpiry.value;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    _loadSubscriptionStatus();
  }

  void _loadSubscriptionStatus() {
    final authController = Get.find<AuthController>();
    if (authController.currentShop != null) {
      _isPremium.value = authController.currentShop!.isPremium;
      _subscriptionType.value = authController.currentShop!.subscriptionType;
      _subscriptionExpiry.value = authController.currentShop!.subscriptionExpiry;
    }
  }

  Future<bool> upgradeToPremium(String planType) async {
    try {
      _isLoading.value = true;

      final authController = Get.find<AuthController>();
      if (authController.currentShop == null) {
        Get.snackbar('Error', 'No shop found');
        return false;
      }

      DateTime expiry;
      switch (planType) {
        case 'monthly':
          expiry = DateTime.now().add(const Duration(days: 30));
          break;
        case 'half_yearly':
          expiry = DateTime.now().add(const Duration(days: 180));
          break;
        case 'yearly':
          expiry = DateTime.now().add(const Duration(days: 365));
          break;
        default:
          Get.snackbar('Error', 'Invalid plan type');
          return false;
      }

      // Update shop with premium status
      final updatedShop = authController.currentShop!.copyWith(
        isPremium: true,
        subscriptionType: planType,
        subscriptionExpiry: expiry,
        updatedAt: DateTime.now(),
      );

      final success = await authController.updateShop(updatedShop);
      
      if (success) {
        _isPremium.value = true;
        _subscriptionType.value = planType;
        _subscriptionExpiry.value = expiry;
        
        // Update storage service premium status
        await _storageService.setBool('isPremium', true);
        
        // Here you would typically migrate data from local to Firebase
        await _migrateDataToFirebase();
        
        Get.snackbar('Success', 'Upgraded to premium successfully');
        return true;
      }
      
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Upgrade failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> downgradeToFree() async {
    try {
      _isLoading.value = true;

      final authController = Get.find<AuthController>();
      if (authController.currentShop == null) {
        Get.snackbar('Error', 'No shop found');
        return false;
      }

      // Update shop with free status
      final updatedShop = authController.currentShop!.copyWith(
        isPremium: false,
        subscriptionType: 'free',
        subscriptionExpiry: null,
        updatedAt: DateTime.now(),
      );

      final success = await authController.updateShop(updatedShop);
      
      if (success) {
        _isPremium.value = false;
        _subscriptionType.value = 'free';
        _subscriptionExpiry.value = null;
        
        // Update storage service premium status
        await _storageService.setBool('isPremium', false);
        
        Get.snackbar('Success', 'Downgraded to free plan');
        return true;
      }
      
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Downgrade failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _migrateDataToFirebase() async {
    try {
      final authController = Get.find<AuthController>();
      if (authController.currentShop == null) return;

      final shopId = authController.currentShop!.id;

      // Get all local data
      final categories = await _storageService.getFromLocal('categories', shopId: shopId);
      final subcategories = await _storageService.getFromLocal('subcategories', shopId: shopId);
      final products = await _storageService.getFromLocal('products', shopId: shopId);
      final customers = await _storageService.getFromLocal('customers', shopId: shopId);
      final sales = await _storageService.getFromLocal('sales', shopId: shopId);

      // Migrate to Firebase
      for (final category in categories) {
        await _storageService.saveToFirestore('categories', category);
      }
      
      for (final subcategory in subcategories) {
        await _storageService.saveToFirestore('subcategories', subcategory);
      }
      
      for (final product in products) {
        await _storageService.saveToFirestore('products', product);
      }
      
      for (final customer in customers) {
        await _storageService.saveToFirestore('customers', customer);
      }
      
      for (final sale in sales) {
        await _storageService.saveToFirestore('sales', sale);
      }

      Get.snackbar('Success', 'Data migrated to cloud successfully');
    } catch (e) {
      Get.snackbar('Warning', 'Data migration partially failed: ${e.toString()}');
    }
  }

  bool isSubscriptionExpired() {
    if (!isPremium || subscriptionExpiry == null) return false;
    return DateTime.now().isAfter(subscriptionExpiry!);
  }

  int getDaysUntilExpiry() {
    if (!isPremium || subscriptionExpiry == null) return 0;
    return subscriptionExpiry!.difference(DateTime.now()).inDays;
  }

  String getSubscriptionStatusText() {
    if (!isPremium) return 'Free Plan';
    
    if (isSubscriptionExpired()) {
      return 'Expired';
    }
    
    final daysLeft = getDaysUntilExpiry();
    return '$subscriptionType (${daysLeft} days left)';
  }

  Map<String, dynamic> getSubscriptionPlans() {
    return {
      'monthly': {
        'name': 'Monthly Plan',
        'price': '\$9.99',
        'duration': '30 days',
        'features': [
          'Cloud storage',
          'Email receipts',
          'Advanced analytics',
          'Priority support',
        ],
      },
      'half_yearly': {
        'name': 'Half Yearly Plan',
        'price': '\$49.99',
        'duration': '180 days',
        'features': [
          'Cloud storage',
          'Email receipts',
          'Advanced analytics',
          'Priority support',
          '17% savings',
        ],
      },
      'yearly': {
        'name': 'Yearly Plan',
        'price': '\$89.99',
        'duration': '365 days',
        'features': [
          'Cloud storage',
          'Email receipts',
          'Advanced analytics',
          'Priority support',
          '25% savings',
          'Free updates',
        ],
      },
    };
  }
}

