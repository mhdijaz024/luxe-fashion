import '../core/utils/error_mapper.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({
    required this.firestoreService,
  });

  final FirestoreService firestoreService;

  bool _initialized = false;
  List<CategoryModel> categories = <CategoryModel>[];
  List<ProductModel> featuredProducts = <ProductModel>[];

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadHome();
  }

  Future<void> loadHome() async {
    setLoading(true);
    setError(null);

    try {
      final results = await Future.wait<dynamic>([
        firestoreService.getCategories(),
        firestoreService.getFeaturedProducts(),
      ]);

      categories = results[0] as List<CategoryModel>;
      featuredProducts = results[1] as List<ProductModel>;
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }
}
