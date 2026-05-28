import '../core/utils/error_mapper.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class OrdersViewModel extends BaseViewModel {
  OrdersViewModel({
    required this.firestoreService,
    required this.userId,
  });

  final FirestoreService firestoreService;
  final String? userId;

  bool _initialized = false;
  List<OrderModel> orders = <OrderModel>[];

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadOrders();
  }

  Future<void> loadOrders() async {
    if (userId == null || userId!.isEmpty) {
      orders = <OrderModel>[];
      notifyListeners();
      return;
    }

    setLoading(true);
    setError(null);

    try {
      orders = await firestoreService.getOrders(userId!);
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }
}
