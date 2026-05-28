import '../core/constants/app_constants.dart';
import '../core/utils/error_mapper.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class CartViewModel extends BaseViewModel {
  CartViewModel({
    required this.firestoreService,
    required this.userId,
  });

  final FirestoreService firestoreService;
  final String? userId;

  bool _initialized = false;
  List<CartItem> items = <CartItem>[];

  double get subtotal =>
      items.fold<double>(0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => items.isEmpty ? 0 : AppConstants.deliveryFee;
  double get total => subtotal + deliveryFee;
  int get itemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadCart();
  }

  Future<void> loadCart() async {
    if (userId == null || userId!.isEmpty) {
      items = <CartItem>[];
      notifyListeners();
      return;
    }

    setLoading(true);
    setError(null);

    try {
      items = await firestoreService.getCart(userId!);
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addToCart(ProductModel product) async {
    if (userId == null || userId!.isEmpty) {
      setError('Please sign in to add items to your cart.');
      return false;
    }

    setLoading(true);
    setError(null);

    try {
      await firestoreService.addToCart(userId: userId!, product: product);
      items = await firestoreService.getCart(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateQuantity({
    required String productId,
    required int quantity,
  }) async {
    if (userId == null || userId!.isEmpty) {
      return false;
    }

    setLoading(true);
    setError(null);

    try {
      await firestoreService.updateCartItemQuantity(
        userId: userId!,
        productId: productId,
        quantity: quantity,
      );
      items = await firestoreService.getCart(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> removeFromCart(String productId) async {
    if (userId == null || userId!.isEmpty) {
      return false;
    }

    setLoading(true);
    setError(null);

    try {
      await firestoreService.removeCartItem(
        userId: userId!,
        productId: productId,
      );
      items = await firestoreService.getCart(userId!);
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
