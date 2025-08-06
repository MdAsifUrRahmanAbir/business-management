import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:smart_business_manager/models/user_model.dart';
import 'package:smart_business_manager/models/shop_model.dart';
import 'package:smart_business_manager/services/storage_service.dart';
import 'package:smart_business_manager/utils/app_routes.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  final Rx<User?> _currentUser = Rx<User?>(null);
  final Rx<Shop?> _currentShop = Rx<Shop?>(null);
  final RxBool _isLoading = false.obs;

  User? get currentUser => _currentUser.value;
  Shop? get currentShop => _currentShop.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _currentUser.value != null;

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final userJson = _storageService.getString('current_user');
    final shopJson = _storageService.getString('current_shop');
    
    if (userJson != null && shopJson != null) {
      _currentUser.value = User.fromJson(json.decode(userJson));
      _currentShop.value = Shop.fromJson(json.decode(shopJson));
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String shopName,
    required String ownerName,
    required String phone,
    required String address,
    String? logoUrl,
  }) async {
    try {
      _isLoading.value = true;

      // Check if user already exists
      final existingUsers = await _storageService.getData('users');
      final userExists = existingUsers.any((user) => user['email'] == email);
      
      if (userExists) {
        Get.snackbar('Error', 'User with this email already exists');
        return false;
      }

      final now = DateTime.now();
      final shopId = DateTime.now().millisecondsSinceEpoch.toString();
      final userId = '${shopId}_owner';

      // Create shop
      final shop = Shop(
        id: shopId,
        name: shopName,
        ownerName: ownerName,
        email: email,
        phone: phone,
        address: address,
        logoUrl: logoUrl ?? '',
        createdAt: now,
        updatedAt: now,
      );

      // Create user
      final user = User(
        id: userId,
        email: email,
        password: _hashPassword(password),
        shopId: shopId,
        role: 'owner',
        createdAt: now,
        updatedAt: now,
      );

      // Save to storage
      await _storageService.saveData('shops', shop.toJson());
      await _storageService.saveData('users', user.toJson());

      // Set current user and shop
      _currentUser.value = user;
      _currentShop.value = shop;

      // Save to preferences
      await _storageService.setString('current_user', json.encode(user.toJson()));
      await _storageService.setString('current_shop', json.encode(shop.toJson()));

      Get.snackbar('Success', 'Registration successful');
      Get.offAllNamed(AppRoutes.dashboard);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Registration failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;

      final users = await _storageService.getData('users');
      final hashedPassword = _hashPassword(password);
      
      final userMap = users.firstWhereOrNull(
        (user) => user['email'] == email && user['password'] == hashedPassword,
      );

      if (userMap == null) {
        Get.snackbar('Error', 'Invalid email or password');
        return false;
      }

      final user = User.fromJson(userMap);
      
      // Get shop details
      final shops = await _storageService.getData('shops');
      final shopMap = shops.firstWhereOrNull(
        (shop) => shop['id'] == user.shopId,
      );

      if (shopMap == null) {
        Get.snackbar('Error', 'Shop not found');
        return false;
      }

      final shop = Shop.fromJson(shopMap);

      // Set current user and shop
      _currentUser.value = user;
      _currentShop.value = shop;

      // Save to preferences
      await _storageService.setString('current_user', json.encode(user.toJson()));
      await _storageService.setString('current_shop', json.encode(shop.toJson()));

      Get.snackbar('Success', 'Login successful');
      Get.offAllNamed(AppRoutes.dashboard);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Login failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      _isLoading.value = true;

      // Clear user data
      _currentUser.value = null;
      _currentShop.value = null;

      // Clear preferences
      await _storageService.clear();

      // Sign out from Firebase if premium
      if (_storageService.isPremium) {
        await _auth.signOut();
      }

      Get.offAllNamed(AppRoutes.login);
      Get.snackbar('Success', 'Logged out successfully');
    } catch (e) {
      Get.snackbar('Error', 'Logout failed: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> updateShop(Shop updatedShop) async {
    try {
      _isLoading.value = true;

      final shopData = updatedShop.copyWith(updatedAt: DateTime.now()).toJson();
      await _storageService.updateData('shops', updatedShop.id, shopData);

      _currentShop.value = Shop.fromJson(shopData);
      await _storageService.setString('current_shop', json.encode(shopData));

      Get.snackbar('Success', 'Shop updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Update failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }
}

