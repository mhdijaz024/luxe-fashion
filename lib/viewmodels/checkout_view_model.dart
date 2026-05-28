import '../core/utils/error_mapper.dart';
import '../models/cart_item.dart';
import '../models/delivery_details.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class CheckoutViewModel extends BaseViewModel {
  CheckoutViewModel({
    required this.firestoreService,
    required this.userId,
  });

  final FirestoreService firestoreService;
  final String? userId;

  Future<String?> placeOrder({
    required List<CartItem> items,
    required DeliveryDetails deliveryDetails,
  }) async {
    if (userId == null || userId!.isEmpty) {
      setError('Please sign in before checking out.');
      return null;
    }

    setLoading(true);
    setError(null);

    try {
      return await firestoreService.placeOrder(
        userId: userId!,
        items: items,
        deliveryDetails: deliveryDetails,
      );
    } catch (error) {
      setError(mapErrorToMessage(error));
      return null;
    } finally {
      setLoading(false);
    }
  }
}
