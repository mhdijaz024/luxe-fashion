import '../core/utils/error_mapper.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class WishlistViewModel extends BaseViewModel {
  WishlistViewModel({
    required this.firestoreService,
    required this.userId,
  });

  final FirestoreService firestoreService;
  final String? userId;

  bool _initialized = false;
  Set<String> _productIds = <String>{};
  List<ProductModel> products = <ProductModel>[];

  Set<String> get productIds => _productIds;
  bool isWishlisted(String productId) => _productIds.contains(productId);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    await refresh();
  }

  Future<void> refresh() async {
    if (userId == null || userId!.isEmpty) {
      _productIds = <String>{};
      products = <ProductModel>[];
      notifyListeners();
      return;
    }

    setLoading(true);
    setError(null);
    try {
      _productIds = await firestoreService.getWishlist(userId!);
      products = await firestoreService.getWishlistProducts(userId!);
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> toggle(ProductModel product) async {
    if (userId == null || userId!.isEmpty) {
      setError('Please sign in to save items to your wishlist.');
      return false;
    }

    final wasWishlisted = _productIds.contains(product.id);
    setLoading(true);
    setError(null);
    try {
      if (wasWishlisted) {
        await firestoreService.removeFromWishlist(userId!, product.id);
        _productIds.remove(product.id);
        products.removeWhere((item) => item.id == product.id);
      } else {
        await firestoreService.addToWishlist(userId!, product.id);
        _productIds.add(product.id);
        products.add(product);
        products.sort((a, b) => a.name.compareTo(b.name));
      }
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
