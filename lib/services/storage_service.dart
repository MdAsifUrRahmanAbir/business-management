import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;
  late Database _database;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  bool get isPremium => _prefs.getBool('isPremium') ?? false;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _initLocalDatabase();
    return this;
  }

  Future<void> _initLocalDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'smart_business.db');
    
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // Create tables for local storage
        await db.execute('''
          CREATE TABLE shops (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            ownerName TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL,
            logoUrl TEXT,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            isPremium INTEGER DEFAULT 0,
            subscriptionType TEXT DEFAULT 'free',
            subscriptionExpiry TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            email TEXT NOT NULL,
            password TEXT NOT NULL,
            shopId TEXT NOT NULL,
            role TEXT DEFAULT 'owner',
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            isActive INTEGER DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE categories (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            shopId TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE subcategories (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            categoryId TEXT NOT NULL,
            shopId TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE products (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            price REAL NOT NULL,
            stock INTEGER DEFAULT 0,
            categoryId TEXT NOT NULL,
            subcategoryId TEXT,
            shopId TEXT NOT NULL,
            imageUrl TEXT,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE customers (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT,
            phone TEXT,
            address TEXT,
            shopId TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE sales (
            id TEXT PRIMARY KEY,
            customerId TEXT NOT NULL,
            shopId TEXT NOT NULL,
            totalAmount REAL NOT NULL,
            items TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Generic methods for data operations
  Future<void> saveData(String collection, Map<String, dynamic> data) async {
    if (isPremium) {
      await saveToFirestore(collection, data);
    } else {
      await _saveToLocal(collection, data);
    }
  }

  Future<List<Map<String, dynamic>>> getData(String collection, {String? shopId}) async {
    if (isPremium) {
      return await _getFromFirestore(collection, shopId: shopId);
    } else {
      return await getFromLocal(collection, shopId: shopId);
    }
  }

  Future<void> updateData(String collection, String id, Map<String, dynamic> data) async {
    if (isPremium) {
      await _updateInFirestore(collection, id, data);
    } else {
      await _updateInLocal(collection, id, data);
    }
  }

  Future<void> deleteData(String collection, String id) async {
    if (isPremium) {
      await _deleteFromFirestore(collection, id);
    } else {
      await _deleteFromLocal(collection, id);
    }
  }

  // Firestore operations
  Future<void> saveToFirestore(String collection, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(data['id']).set(data);
  }

  Future<List<Map<String, dynamic>>> _getFromFirestore(String collection, {String? shopId}) async {
    Query query = _firestore.collection(collection);
    if (shopId != null) {
      query = query.where('shopId', isEqualTo: shopId);
    }
    
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  Future<void> _updateInFirestore(String collection, String id, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(id).update(data);
  }

  Future<void> _deleteFromFirestore(String collection, String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }

  // Local database operations
  Future<void> _saveToLocal(String table, Map<String, dynamic> data) async {
    await _database.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getFromLocal(String table, {String? shopId}) async {
    if (shopId != null) {
      return await _database.query(table, where: 'shopId = ?', whereArgs: [shopId]);
    }
    return await _database.query(table);
  }

  Future<void> _updateInLocal(String table, String id, Map<String, dynamic> data) async {
    await _database.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _deleteFromLocal(String table, String id) async {
    await _database.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  // Preference operations
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool getBool(String key) {
    return _prefs.getBool(key) ?? false;
  }

  Future<void> clear() async {
    await _prefs.clear();
  }
}

