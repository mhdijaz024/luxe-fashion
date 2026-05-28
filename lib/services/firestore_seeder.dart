import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreSeeder {
  FirestoreSeeder({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String _settingsCollection = 'settings';
  static const String _seedDocId = 'database_seed';
  // Bump this whenever the seed data changes so existing installs reseed
  // the catalog with the latest products/categories.
  static const int _seedVersion = 2;

  bool _runningOrDone = false;

  Future<void> initializeIfNeeded() async {
    if (_runningOrDone) {
      return;
    }
    _runningOrDone = true;
    try {
      final seedDoc =
          await _db.collection(_settingsCollection).doc(_seedDocId).get();
      final currentVersion =
          (seedDoc.data()?['version'] as num? ?? 0).toInt();

      if (seedDoc.exists && currentVersion >= _seedVersion) {
        debugPrint('FirestoreSeeder: already at version $currentVersion, skipping.');
        return;
      }

      debugPrint(
        'FirestoreSeeder: seeding catalog (from v$currentVersion -> v$_seedVersion)...',
      );

      await _seedCategories();
      await _seedProducts(forceReseed: currentVersion < _seedVersion);
      await _seedAppConfig();

      await _db.collection(_settingsCollection).doc(_seedDocId).set({
        'version': _seedVersion,
        'seededAt': FieldValue.serverTimestamp(),
      });

      debugPrint('FirestoreSeeder: catalog seeded successfully.');
    } catch (error, stack) {
      _runningOrDone = false; // allow retry on next launch
      debugPrint('FirestoreSeeder: seeding failed: $error');
      debugPrintStack(stackTrace: stack, label: 'FirestoreSeeder');
      // Don't rethrow — app should still start even if seeding can't complete.
    }
  }

  Future<void> _seedCategories() async {
    final collection = _db.collection('categories');
    final batch = _db.batch();
    for (final entry in _categorySeed) {
      final ref = collection.doc(entry['id'] as String);
      batch.set(ref, {
        'name': entry['name'],
        'imageUrl': entry['imageUrl'],
        'description': entry['description'],
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<void> _seedProducts({bool forceReseed = false}) async {
    final collection = _db.collection('products');

    if (!forceReseed) {
      final existing = await collection.limit(1).get();
      if (existing.docs.isNotEmpty) {
        return;
      }
    }

    // Firestore batched writes max out at 500 ops; our seed is well under
    // that, so a single batch is fine.
    final batch = _db.batch();
    for (final entry in _productSeed) {
      final ref = collection.doc(entry['id'] as String);
      final name = entry['name'] as String;
      batch.set(ref, {
        'name': name,
        'price': entry['price'],
        'description': entry['description'],
        'imageUrl': entry['imageUrl'],
        'categoryId': entry['categoryId'],
        'categoryName': entry['categoryName'],
        'isFeatured': entry['isFeatured'],
        'stock': entry['stock'] ?? 25,
        'searchKey': name.toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<void> _seedAppConfig() async {
    final ref = _db.collection(_settingsCollection).doc('app_config');
    await ref.set({
      'currencySymbol': r'$',
      'deliveryFee': 9.99,
      'appName': 'LUXE FASHION',
      'supportEmail': 'support@luxe.com',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static const List<Map<String, dynamic>> _categorySeed = <Map<String, dynamic>>[
    {
      'id': 'cat_dresses',
      'name': 'Dresses',
      'imageUrl':
          'https://images.unsplash.com/photo-1496747611176-843222e1e57c?auto=format&fit=crop&w=900&q=80',
      'description': 'Refined silhouettes for every occasion.',
    },
    {
      'id': 'cat_outerwear',
      'name': 'Outerwear',
      'imageUrl':
          'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?auto=format&fit=crop&w=900&q=80',
      'description': 'Sharp tailoring and lightweight layers.',
    },
    {
      'id': 'cat_shoes',
      'name': 'Shoes',
      'imageUrl':
          'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?auto=format&fit=crop&w=900&q=80',
      'description': 'Modern staples from day to night.',
    },
    {
      'id': 'cat_accessories',
      'name': 'Accessories',
      'imageUrl':
          'https://images.unsplash.com/photo-1523170335258-f5ed11844a49?auto=format&fit=crop&w=900&q=80',
      'description': 'Polished finishing touches.',
    },
  ];

  static const List<Map<String, dynamic>> _productSeed = <Map<String, dynamic>>[
    // Dresses (6)
    {
      'id': 'prod_01',
      'name': 'Satin Evening Dress',
      'price': 189.0,
      'description':
          'A fluid satin silhouette with a soft sheen, designed for elegant evenings and elevated events.',
      'imageUrl':
          'https://images.unsplash.com/photo-1496747611176-843222e1e57c?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': true,
      'stock': 24,
    },
    {
      'id': 'prod_02',
      'name': 'Pleated Midi Dress',
      'price': 139.0,
      'description':
          'Lightweight pleats, a cinched waist, and effortless movement make this a day-to-evening favorite.',
      'imageUrl':
          'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': true,
      'stock': 30,
    },
    {
      'id': 'prod_09',
      'name': 'Off-Shoulder Maxi Dress',
      'price': 169.0,
      'description':
          'A flowing maxi cut with delicate off-shoulder detailing for summer occasions and warm-weather travel.',
      'imageUrl':
          'https://images.unsplash.com/photo-1539008835657-9e8e9680c956?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': false,
      'stock': 21,
    },
    {
      'id': 'prod_10',
      'name': 'Floral Wrap Dress',
      'price': 119.0,
      'description':
          'A breezy printed wrap dress with a tie waist and soft drape for effortless daytime styling.',
      'imageUrl':
          'https://images.unsplash.com/photo-1502716119720-b23a93e5fe1b?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': true,
      'stock': 28,
    },
    {
      'id': 'prod_11',
      'name': 'Classic Sheath Dress',
      'price': 159.0,
      'description':
          'A polished sheath cut in a refined twill blend, made for boardrooms and after-hours dinners alike.',
      'imageUrl':
          'https://images.unsplash.com/photo-1485518882345-15568b007407?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': false,
      'stock': 17,
    },
    {
      'id': 'prod_12',
      'name': 'Lace Cocktail Dress',
      'price': 199.0,
      'description':
          'An intricate lace overlay on a slim cocktail silhouette designed for celebratory evenings.',
      'imageUrl':
          'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_dresses',
      'categoryName': 'Dresses',
      'isFeatured': false,
      'stock': 12,
    },

    // Outerwear (6)
    {
      'id': 'prod_03',
      'name': 'Tailored Linen Blazer',
      'price': 149.0,
      'description':
          'A clean-cut blazer with a breathable linen blend and structured shoulders for a confident finish.',
      'imageUrl':
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': true,
      'stock': 18,
    },
    {
      'id': 'prod_04',
      'name': 'Relaxed Trench Coat',
      'price': 219.0,
      'description':
          'A softly draped trench coat with a contemporary oversized cut and timeless detailing.',
      'imageUrl':
          'https://images.unsplash.com/photo-1529139574466-a303027c1d8b?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': false,
      'stock': 15,
    },
    {
      'id': 'prod_13',
      'name': 'Wool Overcoat',
      'price': 289.0,
      'description':
          'A long-line wool overcoat cut for warmth and movement, finished with horn buttons.',
      'imageUrl':
          'https://images.unsplash.com/photo-1539533113208-f6df8cc8b543?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': true,
      'stock': 9,
    },
    {
      'id': 'prod_14',
      'name': 'Quilted Bomber Jacket',
      'price': 159.0,
      'description':
          'A modern quilted bomber with ribbed cuffs and a lightweight insulated lining for layered days.',
      'imageUrl':
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': false,
      'stock': 20,
    },
    {
      'id': 'prod_15',
      'name': 'Cropped Leather Jacket',
      'price': 249.0,
      'description':
          'A short-length leather jacket in supple lambskin with a sleek YKK zip closure.',
      'imageUrl':
          'https://images.unsplash.com/photo-1551488831-00ddcb6c6bd3?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': true,
      'stock': 11,
    },
    {
      'id': 'prod_16',
      'name': 'Knit Cardigan Coat',
      'price': 129.0,
      'description':
          'A soft knit cardigan-coat hybrid with deep pockets, made for transitional weather.',
      'imageUrl':
          'https://images.unsplash.com/photo-1520975916090-3105956dac38?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_outerwear',
      'categoryName': 'Outerwear',
      'isFeatured': false,
      'stock': 23,
    },

    // Shoes (6)
    {
      'id': 'prod_05',
      'name': 'Leather Slingback Heels',
      'price': 129.0,
      'description':
          'Sculpted leather slingbacks built to pair easily with tailored looks and occasion dressing.',
      'imageUrl':
          'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': true,
      'stock': 22,
    },
    {
      'id': 'prod_06',
      'name': 'Minimal Court Sneakers',
      'price': 99.0,
      'description':
          'A pared-back sneaker in smooth neutrals for everyday elevated styling.',
      'imageUrl':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': false,
      'stock': 26,
    },
    {
      'id': 'prod_17',
      'name': 'Suede Ankle Boots',
      'price': 179.0,
      'description':
          'Block-heel ankle boots in rich suede with a clean almond toe — wardrobe staple for any season.',
      'imageUrl':
          'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': true,
      'stock': 16,
    },
    {
      'id': 'prod_18',
      'name': 'Pointed Leather Flats',
      'price': 109.0,
      'description':
          'Refined pointed-toe flats in smooth leather with a cushioned insole for all-day comfort.',
      'imageUrl':
          'https://images.unsplash.com/photo-1605733513597-a8f8341084e6?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': false,
      'stock': 25,
    },
    {
      'id': 'prod_19',
      'name': 'Strappy Block Sandals',
      'price': 119.0,
      'description':
          'Architectural strappy sandals on a modest block heel — perfect for warm-weather events.',
      'imageUrl':
          'https://images.unsplash.com/photo-1603487742131-4160ec999306?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': true,
      'stock': 19,
    },
    {
      'id': 'prod_20',
      'name': 'Knee-High Riding Boots',
      'price': 239.0,
      'description':
          'Tall riding boots in burnished leather with an equestrian-inspired silhouette.',
      'imageUrl':
          'https://images.unsplash.com/photo-1551107696-a4b0c5a0d9a2?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_shoes',
      'categoryName': 'Shoes',
      'isFeatured': false,
      'stock': 8,
    },

    // Accessories (6)
    {
      'id': 'prod_07',
      'name': 'Structured Leather Tote',
      'price': 159.0,
      'description':
          'A refined carryall with polished hardware and room for your daily essentials.',
      'imageUrl':
          'https://images.unsplash.com/photo-1584917865442-de89df76afd3?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': true,
      'stock': 14,
    },
    {
      'id': 'prod_08',
      'name': 'Signature Gold Watch',
      'price': 179.0,
      'description':
          'A slim statement piece that adds a warm metallic accent to both casual and formal outfits.',
      'imageUrl':
          'https://images.unsplash.com/photo-1523170335258-f5ed11844a49?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': false,
      'stock': 19,
    },
    {
      'id': 'prod_21',
      'name': 'Silk Twill Scarf',
      'price': 79.0,
      'description':
          'A printed silk twill scarf with hand-rolled edges — a finishing detail for any look.',
      'imageUrl':
          'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': true,
      'stock': 32,
    },
    {
      'id': 'prod_22',
      'name': 'Mini Crossbody Bag',
      'price': 129.0,
      'description':
          'A compact crossbody in smooth leather with an adjustable strap and polished gold hardware.',
      'imageUrl':
          'https://images.unsplash.com/photo-1547949003-9792a18a2601?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': true,
      'stock': 17,
    },
    {
      'id': 'prod_23',
      'name': 'Classic Aviator Sunglasses',
      'price': 89.0,
      'description':
          'Lightweight aviator frames with UV-protective lenses and a timeless silhouette.',
      'imageUrl':
          'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': false,
      'stock': 28,
    },
    {
      'id': 'prod_24',
      'name': 'Pearl Drop Earrings',
      'price': 69.0,
      'description':
          'Delicate freshwater pearl drops on hypoallergenic posts — a refined everyday accent.',
      'imageUrl':
          'https://images.unsplash.com/photo-1535632787350-4e68ef0ac584?auto=format&fit=crop&w=1200&q=80',
      'categoryId': 'cat_accessories',
      'categoryName': 'Accessories',
      'isFeatured': true,
      'stock': 36,
    },
  ];
}
