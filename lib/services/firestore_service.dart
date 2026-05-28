import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/category_model.dart';
import '../models/delivery_details.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

enum ProductSortOption {
  newest,
  priceLowHigh,
  priceHighLow,
  nameAZ,
}

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _productsCol =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _categoriesCol =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _ordersCol =>
      _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get _reviewsCol =>
      _db.collection('reviews');

  DocumentReference<Map<String, dynamic>> _cartDoc(String userId) =>
      _usersCol.doc(userId).collection('cart').doc('default');
  DocumentReference<Map<String, dynamic>> _wishlistDoc(String userId) =>
      _usersCol.doc(userId).collection('wishlist').doc('default');
  CollectionReference<Map<String, dynamic>> _recentlyViewedCol(String userId) =>
      _usersCol.doc(userId).collection('recentlyViewed');
  CollectionReference<Map<String, dynamic>> _searchHistoryCol(String userId) =>
      _usersCol.doc(userId).collection('searchHistory');

  // -------- Users --------

  Future<void> createUserProfile(AppUser user) async {
    final docRef = _usersCol.doc(user.uid);
    final existing = await docRef.get();
    if (existing.exists) {
      await docRef.set(user.toMap(), SetOptions(merge: true));
    } else {
      await docRef.set(user.toMap());
    }
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final snap = await _usersCol.doc(uid).get();
    if (!snap.exists) {
      return null;
    }
    return AppUser.fromMap(snap.data()!, snap.id);
  }

  Stream<AppUser?> watchUserProfile(String uid) {
    return _usersCol.doc(uid).snapshots().map((snap) {
      if (!snap.exists) {
        return null;
      }
      return AppUser.fromMap(snap.data()!, snap.id);
    });
  }

  Future<void> updateUserProfile(AppUser user) async {
    await _usersCol.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> updateUserField(
    String uid,
    Map<String, dynamic> data,
  ) async {
    await _usersCol.doc(uid).set(data, SetOptions(merge: true));
  }

  // -------- Categories --------

  Future<List<CategoryModel>> getCategories() async {
    final snap = await _categoriesCol.orderBy('name').get();
    return snap.docs
        .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // -------- Products --------

  Future<List<ProductModel>> getFeaturedProducts({int limit = 12}) async {
    final snap = await _productsCol
        .where('isFeatured', isEqualTo: true)
        .limit(limit)
        .get();
    final products = snap.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  Future<List<ProductModel>> getLatestProducts({int limit = 12}) async {
    Query<Map<String, dynamic>> query = _productsCol.limit(limit);
    try {
      query = _productsCol.orderBy('createdAt', descending: true).limit(limit);
      final snap = await query.get();
      return snap.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      final snap = await _productsCol.limit(limit).get();
      final products = snap.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
      products.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return products;
    }
  }

  Future<List<ProductModel>> getProducts({
    String? categoryId,
    ProductSortOption sort = ProductSortOption.nameAZ,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = _productsCol;
    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final snap = await query.get();
    final products = snap.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();

    switch (sort) {
      case ProductSortOption.priceLowHigh:
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighLow:
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.newest:
        products.sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
      case ProductSortOption.nameAZ:
        products.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return products;
  }

  Future<ProductModel?> getProductById(String id) async {
    final snap = await _productsCol.doc(id).get();
    if (!snap.exists) {
      return null;
    }
    return ProductModel.fromMap(snap.data()!, snap.id);
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) {
      return <ProductModel>[];
    }

    final snap = await _productsCol.get();
    final products = snap.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .where((product) =>
            product.name.toLowerCase().contains(term) ||
            product.description.toLowerCase().contains(term) ||
            product.categoryName.toLowerCase().contains(term))
        .toList();
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  // -------- Cart --------

  Future<List<CartItem>> getCart(String userId) async {
    final snap = await _cartDoc(userId).get();
    if (!snap.exists) {
      return <CartItem>[];
    }
    final data = snap.data();
    final rawItems = data?['items'] as List<dynamic>? ?? <dynamic>[];
    return rawItems
        .map((entry) => CartItem.fromMap(Map<String, dynamic>.from(entry as Map)))
        .toList();
  }

  Stream<List<CartItem>> watchCart(String userId) {
    return _cartDoc(userId).snapshots().map((snap) {
      if (!snap.exists) {
        return <CartItem>[];
      }
      final rawItems = snap.data()?['items'] as List<dynamic>? ?? <dynamic>[];
      return rawItems
          .map(
            (entry) => CartItem.fromMap(Map<String, dynamic>.from(entry as Map)),
          )
          .toList();
    });
  }

  Future<void> _writeCart(String userId, List<CartItem> items) async {
    await _cartDoc(userId).set({
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addToCart({
    required String userId,
    required ProductModel product,
    int quantity = 1,
  }) async {
    final items = await getCart(userId);
    final index = items.indexWhere((item) => item.productId == product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + quantity,
      );
    } else {
      items.add(
        CartItem(
          productId: product.id,
          name: product.name,
          imageUrl: product.imageUrl,
          price: product.price,
          quantity: quantity,
          categoryId: product.categoryId,
        ),
      );
    }
    await _writeCart(userId, items);
  }

  Future<void> updateCartItemQuantity({
    required String userId,
    required String productId,
    required int quantity,
  }) async {
    final items = await getCart(userId);
    final index = items.indexWhere((item) => item.productId == productId);
    if (index < 0) {
      return;
    }
    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: quantity);
    }
    await _writeCart(userId, items);
  }

  Future<void> removeCartItem({
    required String userId,
    required String productId,
  }) async {
    final items = await getCart(userId);
    items.removeWhere((item) => item.productId == productId);
    await _writeCart(userId, items);
  }

  Future<void> clearCart(String userId) async {
    await _writeCart(userId, <CartItem>[]);
  }

  // -------- Orders --------

  Future<String> placeOrder({
    required String userId,
    required List<CartItem> items,
    required DeliveryDetails deliveryDetails,
  }) async {
    if (items.isEmpty) {
      throw ArgumentError('Your cart is empty.');
    }

    final subtotal = items.fold<double>(
      0,
      (runningTotal, item) => runningTotal + item.totalPrice,
    );
    final total = subtotal + AppConstants.deliveryFee;

    final orderRef = _ordersCol.doc();
    final order = OrderModel(
      id: orderRef.id,
      userId: userId,
      items: List<CartItem>.from(items),
      subtotal: subtotal,
      deliveryFee: AppConstants.deliveryFee,
      total: total,
      status: 'Processing',
      deliveryDetails: deliveryDetails,
      createdAt: DateTime.now(),
    );

    await orderRef.set({
      ...order.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await clearCart(userId);
    return orderRef.id;
  }

  Future<List<OrderModel>> getOrders(String userId) async {
    final snap = await _ordersCol
        .where('userId', isEqualTo: userId)
        .get();
    final orders = snap.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .toList();
    orders.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return orders;
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final snap = await _ordersCol.doc(orderId).get();
    if (!snap.exists) {
      return null;
    }
    return OrderModel.fromMap(snap.data()!, snap.id);
  }

  // -------- Wishlist --------

  Future<Set<String>> getWishlist(String userId) async {
    final snap = await _wishlistDoc(userId).get();
    if (!snap.exists) {
      return <String>{};
    }
    final rawIds = snap.data()?['productIds'] as List<dynamic>? ?? <dynamic>[];
    return rawIds.map((value) => value.toString()).toSet();
  }

  Stream<Set<String>> watchWishlist(String userId) {
    return _wishlistDoc(userId).snapshots().map((snap) {
      if (!snap.exists) {
        return <String>{};
      }
      final rawIds = snap.data()?['productIds'] as List<dynamic>? ?? <dynamic>[];
      return rawIds.map((value) => value.toString()).toSet();
    });
  }

  Future<void> setWishlist(String userId, Set<String> productIds) async {
    await _wishlistDoc(userId).set({
      'userId': userId,
      'productIds': productIds.toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addToWishlist(String userId, String productId) async {
    final ids = await getWishlist(userId);
    ids.add(productId);
    await setWishlist(userId, ids);
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    final ids = await getWishlist(userId);
    ids.remove(productId);
    await setWishlist(userId, ids);
  }

  Future<List<ProductModel>> getWishlistProducts(String userId) async {
    final ids = await getWishlist(userId);
    if (ids.isEmpty) {
      return <ProductModel>[];
    }
    final products = <ProductModel>[];
    for (final id in ids) {
      final product = await getProductById(id);
      if (product != null) {
        products.add(product);
      }
    }
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  // -------- Reviews --------

  Future<List<ReviewModel>> getReviewsForProduct(String productId) async {
    final snap = await _reviewsCol
        .where('productId', isEqualTo: productId)
        .get();
    final reviews = snap.docs
        .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
        .toList();
    reviews.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return reviews;
  }

  Future<void> addReview({
    required String productId,
    required String userId,
    required String userName,
    required double rating,
    required String review,
  }) async {
    final docRef = _reviewsCol.doc();
    await docRef.set({
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'review': review,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // -------- Recently viewed --------

  Future<void> recordRecentlyViewed({
    required String userId,
    required ProductModel product,
  }) async {
    await _recentlyViewedCol(userId).doc(product.id).set({
      'productId': product.id,
      'name': product.name,
      'imageUrl': product.imageUrl,
      'price': product.price,
      'categoryId': product.categoryId,
      'categoryName': product.categoryName,
      'viewedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<ProductModel>> getRecentlyViewed(
    String userId, {
    int limit = 10,
  }) async {
    final snap = await _recentlyViewedCol(userId).limit(50).get();
    final entries = snap.docs.map((doc) => doc.data()).toList()
      ..sort((a, b) {
        final aTs = a['viewedAt'];
        final bTs = b['viewedAt'];
        final aDate = aTs is Timestamp
            ? aTs.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = bTs is Timestamp
            ? bTs.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    final ids = entries.take(limit).map((map) => map['productId'].toString()).toList();
    final products = <ProductModel>[];
    for (final id in ids) {
      final product = await getProductById(id);
      if (product != null) {
        products.add(product);
      }
    }
    return products;
  }

  // -------- Search history --------

  Future<void> recordSearchTerm({
    required String userId,
    required String term,
  }) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final docId = trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
    await _searchHistoryCol(userId).doc(docId).set({
      'term': trimmed,
      'searchedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<String>> getSearchHistory(String userId, {int limit = 10}) async {
    final snap = await _searchHistoryCol(userId).limit(50).get();
    final entries = snap.docs.map((doc) => doc.data()).toList()
      ..sort((a, b) {
        final aTs = a['searchedAt'];
        final bTs = b['searchedAt'];
        final aDate = aTs is Timestamp
            ? aTs.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = bTs is Timestamp
            ? bTs.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return entries
        .take(limit)
        .map((map) => (map['term'] ?? '').toString())
        .where((term) => term.isNotEmpty)
        .toList();
  }

  Future<void> clearSearchHistory(String userId) async {
    final snap = await _searchHistoryCol(userId).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
