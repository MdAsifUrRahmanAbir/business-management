import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_business_manager/controllers/product_controller.dart';
import 'package:smart_business_manager/models/product_model.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'dart:io';

class ProductScreen extends StatefulWidget {
  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductController _productController = Get.find<ProductController>();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          if (_searchQuery.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.grey[100],
              child: Row(
                children: [
                  Expanded(
                    child: Text('Search results for: "$_searchQuery"'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  ),
                ],
              ),
            ),
          
          // Products List
          Expanded(
            child: Obx(() {
              final products = _searchQuery.isEmpty 
                  ? _productController.products
                  : _productController.searchProducts(_searchQuery);

              if (_productController.isLoading && products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty ? 'No products yet' : 'No products found',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _searchQuery.isEmpty 
                            ? 'Tap + to add your first product'
                            : 'Try a different search term',
                        style: TextStyle(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => _productController.loadProducts(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final category = _productController.getCategoryById(product.categoryId);
                    final subcategory = product.subcategoryId != null 
                        ? _productController.getSubcategoryById(product.subcategoryId!)
                        : null;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: product.isInStock 
                              ? Theme.of(context).primaryColor 
                              : Colors.red,
                          child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                              ? ClipOval(
                                  child: Image.file(
                                    File(product.imageUrl!),
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.inventory,
                                        color: Colors.white,
                                      );
                                    },
                                  ),
                                )
                              : Icon(
                                  Icons.inventory,
                                  color: Colors.white,
                                ),
                        ),
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.formattedPrice,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: product.isInStock ? Colors.green[100] : Colors.red[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${product.stock} in stock',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: product.isInStock ? Colors.green[800] : Colors.red[800],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  category?.name ?? 'Unknown',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                if (subcategory != null) ...[
                                  Text(' • ', style: TextStyle(color: Colors.grey[600])),
                                  Text(
                                    subcategory.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showEditProductDialog(product);
                            } else if (value == 'delete') {
                              _showDeleteConfirmation(product);
                            }
                          },
                        ),
                        onTap: () => _showProductDetails(product),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showSearchDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter product name...',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = _searchController.text.trim();
              });
              Get.back();
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    if (_productController.categories.isEmpty) {
      Get.snackbar('Error', 'Please add categories first');
      return;
    }

    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final ImagePicker imagePicker = ImagePicker();
    
    String? selectedCategoryId;
    String? selectedSubcategoryId;
    File? productImage;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          final subcategories = selectedCategoryId != null 
              ? _productController.getSubcategoriesByCategory(selectedCategoryId!)
              : <dynamic>[];

          return AlertDialog(
            title: const Text('Add Product'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Image
                    GestureDetector(
                      onTap: () async {
                        final XFile? image = await imagePicker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 512,
                          maxHeight: 512,
                          imageQuality: 80,
                        );
                        if (image != null) {
                          setState(() {
                            productImage = File(image.path);
                          });
                        }
                      },
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: productImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  productImage!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, color: Colors.grey[600]),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add Image',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Product Name
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: RequiredValidator(errorText: 'Name is required'),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Description
                    TextFormField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Price
                    TextFormField(
                      controller: priceController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '\$',
                        border: OutlineInputBorder(),
                      ),
                      validator: MultiValidator([
                        RequiredValidator(errorText: 'Price is required'),
                        PatternValidator(r'^\d+\.?\d{0,2}$', errorText: 'Enter valid price'),
                      ]),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Stock
                    TextFormField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock Quantity',
                        border: OutlineInputBorder(),
                      ),
                      validator: MultiValidator([
                        RequiredValidator(errorText: 'Stock is required'),
                        PatternValidator(r'^\d+$', errorText: 'Enter valid number'),
                      ]),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Category
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _productController.categories.map((category) {
                        return DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                          selectedSubcategoryId = null;
                        });
                      },
                      validator: RequiredValidator(errorText: 'Category is required'),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Subcategory (optional)
                    if (subcategories.isNotEmpty)
                      DropdownButtonFormField(
                        decoration: const InputDecoration(
                          labelText: 'Subcategory (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: subcategories.map((subcategory) {
                          return DropdownMenuItem(
                            value: subcategory.id,
                            child: Text(subcategory.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSubcategoryId = value as String?;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate() && selectedCategoryId != null) {
                    final success = await _productController.addProduct(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      price: double.parse(priceController.text),
                      stock: int.parse(stockController.text),
                      categoryId: selectedCategoryId!,
                      subcategoryId: selectedSubcategoryId,
                      imageUrl: productImage?.path,
                    );
                    if (success) {
                      Get.back();
                    }
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditProductDialog(Product product) {
    final nameController = TextEditingController(text: product.name);
    final descriptionController = TextEditingController(text: product.description);
    final priceController = TextEditingController(text: product.price.toString());
    final stockController = TextEditingController(text: product.stock.toString());
    final formKey = GlobalKey<FormState>();
    final ImagePicker imagePicker = ImagePicker();
    
    String? selectedCategoryId = product.categoryId;
    String? selectedSubcategoryId = product.subcategoryId;
    File? productImage = product.imageUrl != null ? File(product.imageUrl!) : null;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          final subcategories = selectedCategoryId != null 
              ? _productController.getSubcategoriesByCategory(selectedCategoryId!)
              : <dynamic>[];

          return AlertDialog(
            title: const Text('Edit Product'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Image
                    GestureDetector(
                      onTap: () async {
                        final XFile? image = await imagePicker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 512,
                          maxHeight: 512,
                          imageQuality: 80,
                        );
                        if (image != null) {
                          setState(() {
                            productImage = File(image.path);
                          });
                        }
                      },
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: productImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  productImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_a_photo, color: Colors.grey[600]),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Add Image',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, color: Colors.grey[600]),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add Image',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Product Name
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: RequiredValidator(errorText: 'Name is required'),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Description
                    TextFormField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Price
                    TextFormField(
                      controller: priceController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '\$',
                        border: OutlineInputBorder(),
                      ),
                      validator: MultiValidator([
                        RequiredValidator(errorText: 'Price is required'),
                        PatternValidator(r'^\d+\.?\d{0,2}$', errorText: 'Enter valid price'),
                      ]),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Stock
                    TextFormField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock Quantity',
                        border: OutlineInputBorder(),
                      ),
                      validator: MultiValidator([
                        RequiredValidator(errorText: 'Stock is required'),
                        PatternValidator(r'^\d+$', errorText: 'Enter valid number'),
                      ]),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Category
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _productController.categories.map((category) {
                        return DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                          selectedSubcategoryId = null;
                        });
                      },
                      validator: RequiredValidator(errorText: 'Category is required'),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Subcategory (optional)
                    if (subcategories.isNotEmpty)
                      DropdownButtonFormField(
                        value: selectedSubcategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Subcategory (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: subcategories.map((subcategory) {
                          return DropdownMenuItem(
                            value: subcategory.id,
                            child: Text(subcategory.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSubcategoryId = value.toString();
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate() && selectedCategoryId != null) {
                    final updatedProduct = product.copyWith(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      price: double.parse(priceController.text),
                      stock: int.parse(stockController.text),
                      categoryId: selectedCategoryId!,
                      subcategoryId: selectedSubcategoryId,
                      imageUrl: productImage?.path,
                    );
                    final success = await _productController.updateProduct(updatedProduct);
                    if (success) {
                      Get.back();
                    }
                  }
                },
                child: const Text('Update'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(Product product) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _productController.deleteProduct(product.id);
              if (success) {
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showProductDetails(Product product) {
    final category = _productController.getCategoryById(product.categoryId);
    final subcategory = product.subcategoryId != null 
        ? _productController.getSubcategoryById(product.subcategoryId!)
        : null;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(product.imageUrl!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(Icons.inventory, color: Colors.grey[600]),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        product.formattedPrice,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            if (product.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Description',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4),
              Text(product.description),
            ],
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Text(
                            product.stock.toString(),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: product.isInStock ? Colors.green : Colors.red,
                            ),
                          ),
                          Text(
                            'In Stock',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Text(
                            category?.name ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            subcategory?.name ?? 'No subcategory',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

