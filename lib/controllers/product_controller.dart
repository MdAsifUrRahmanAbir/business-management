import 'package:get/get.dart';
import 'package:smart_business_manager/models/category_model.dart';
import 'package:smart_business_manager/models/product_model.dart';
import 'package:smart_business_manager/services/storage_service.dart';
import 'package:smart_business_manager/controllers/auth_controller.dart';

class ProductController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<Category> _categories = <Category>[].obs;
  final RxList<SubCategory> _subcategories = <SubCategory>[].obs;
  final RxList<Product> _products = <Product>[].obs;
  final RxBool _isLoading = false.obs;

  List<Category> get categories => _categories;
  List<SubCategory> get subcategories => _subcategories;
  List<Product> get products => _products;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    await Future.wait([
      loadCategories(),
      loadSubcategories(),
      loadProducts(),
    ]);
  }

  // Category Management
  Future<void> loadCategories() async {
    try {
      _isLoading.value = true;
      final shopId = _authController.currentShop?.id;
      if (shopId == null) return;

      final categoriesData = await _storageService.getData('categories', shopId: shopId);
      _categories.value = categoriesData.map((data) => Category.fromJson(data)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load categories: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> addCategory({
    required String name,
    required String description,
  }) async {
    try {
      _isLoading.value = true;
      final shopId = _authController.currentShop?.id;
      if (shopId == null) {
        Get.snackbar('Error', 'Shop not found');
        return false;
      }

      final now = DateTime.now();
      final category = Category(
        id: now.millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        shopId: shopId,
        createdAt: now,
        updatedAt: now,
      );

      await _storageService.saveData('categories', category.toJson());
      _categories.add(category);
      
      Get.snackbar('Success', 'Category added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add category: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      _isLoading.value = true;
      
      final updatedCategory = category.copyWith(updatedAt: DateTime.now());
      await _storageService.updateData('categories', category.id, updatedCategory.toJson());
      
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }
      
      Get.snackbar('Success', 'Category updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update category: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      _isLoading.value = true;
      
      // Check if category has products
      final categoryProducts = _products.where((p) => p.categoryId == categoryId).toList();
      if (categoryProducts.isNotEmpty) {
        Get.snackbar('Error', 'Cannot delete category with existing products');
        return false;
      }

      await _storageService.deleteData('categories', categoryId);
      _categories.removeWhere((c) => c.id == categoryId);
      
      // Also delete subcategories
      final subcategoriesToDelete = _subcategories.where((s) => s.categoryId == categoryId).toList();
      for (final subcategory in subcategoriesToDelete) {
        await _storageService.deleteData('subcategories', subcategory.id);
      }
      _subcategories.removeWhere((s) => s.categoryId == categoryId);
      
      Get.snackbar('Success', 'Category deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete category: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Subcategory Management
  Future<void> loadSubcategories() async {
    try {
      final shopId = _authController.currentShop?.id;
      if (shopId == null) return;

      final subcategoriesData = await _storageService.getData('subcategories', shopId: shopId);
      _subcategories.value = subcategoriesData.map((data) => SubCategory.fromJson(data)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load subcategories: ${e.toString()}');
    }
  }

  Future<bool> addSubcategory({
    required String name,
    required String description,
    required String categoryId,
  }) async {
    try {
      _isLoading.value = true;
      final shopId = _authController.currentShop?.id;
      if (shopId == null) {
        Get.snackbar('Error', 'Shop not found');
        return false;
      }

      final now = DateTime.now();
      final subcategory = SubCategory(
        id: now.millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        categoryId: categoryId,
        shopId: shopId,
        createdAt: now,
        updatedAt: now,
      );

      await _storageService.saveData('subcategories', subcategory.toJson());
      _subcategories.add(subcategory);
      
      Get.snackbar('Success', 'Subcategory added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add subcategory: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> deleteSubcategory(String subcategoryId) async {
    try {
      _isLoading.value = true;
      
      // Check if subcategory has products
      final subcategoryProducts = _products.where((p) => p.subcategoryId == subcategoryId).toList();
      if (subcategoryProducts.isNotEmpty) {
        Get.snackbar('Error', 'Cannot delete subcategory with existing products');
        return false;
      }

      await _storageService.deleteData('subcategories', subcategoryId);
      _subcategories.removeWhere((s) => s.id == subcategoryId);
      
      Get.snackbar('Success', 'Subcategory deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete subcategory: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Product Management
  Future<void> loadProducts() async {
    try {
      final shopId = _authController.currentShop?.id;
      if (shopId == null) return;

      final productsData = await _storageService.getData('products', shopId: shopId);
      _products.value = productsData.map((data) => Product.fromJson(data)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products: ${e.toString()}');
    }
  }

  Future<bool> addProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required String categoryId,
    String? subcategoryId,
    String? imageUrl,
  }) async {
    try {
      _isLoading.value = true;
      final shopId = _authController.currentShop?.id;
      if (shopId == null) {
        Get.snackbar('Error', 'Shop not found');
        return false;
      }

      final now = DateTime.now();
      final product = Product(
        id: now.millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        price: price,
        stock: stock,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        shopId: shopId,
        imageUrl: imageUrl,
        createdAt: now,
        updatedAt: now,
      );

      await _storageService.saveData('products', product.toJson());
      _products.add(product);
      
      Get.snackbar('Success', 'Product added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add product: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      _isLoading.value = true;
      
      final updatedProduct = product.copyWith(updatedAt: DateTime.now());
      await _storageService.updateData('products', product.id, updatedProduct.toJson());
      
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
      
      Get.snackbar('Success', 'Product updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update product: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      _isLoading.value = true;
      
      await _storageService.deleteData('products', productId);
      _products.removeWhere((p) => p.id == productId);
      
      Get.snackbar('Success', 'Product deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete product: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Helper methods
  List<SubCategory> getSubcategoriesByCategory(String categoryId) {
    return _subcategories.where((s) => s.categoryId == categoryId).toList();
  }

  List<Product> getProductsByCategory(String categoryId) {
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  List<Product> getProductsBySubcategory(String subcategoryId) {
    return _products.where((p) => p.subcategoryId == subcategoryId).toList();
  }

  Category? getCategoryById(String categoryId) {
    return _categories.firstWhereOrNull((c) => c.id == categoryId);
  }

  SubCategory? getSubcategoryById(String subcategoryId) {
    return _subcategories.firstWhereOrNull((s) => s.id == subcategoryId);
  }

  Product? getProductById(String productId) {
    return _products.firstWhereOrNull((p) => p.id == productId);
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;
    
    return _products.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
             product.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Product> getLowStockProducts() {
    return _products.where((product) => product.stock < 10 && product.stock > 0).toList();
  }

  List<Product> getOutOfStockProducts() {
    return _products.where((product) => product.stock == 0).toList();
  }
}

