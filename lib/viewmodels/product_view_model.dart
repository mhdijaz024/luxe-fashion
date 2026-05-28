import '../core/utils/error_mapper.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class ProductViewModel extends BaseViewModel {
  ProductViewModel({
    required this.firestoreService,
    this.initialCategoryId,
  }) : selectedCategoryId = initialCategoryId;

  final FirestoreService firestoreService;
  final String? initialCategoryId;

  bool _initialized = false;
  List<CategoryModel> categories = <CategoryModel>[];
  List<ProductModel> products = <ProductModel>[];
  String? selectedCategoryId;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadProducts(categoryId: selectedCategoryId);
  }

  Future<void> loadProducts({String? categoryId}) async {
    selectedCategoryId = categoryId;
    setLoading(true);
    setError(null);

    try {
      final results = await Future.wait<dynamic>([
        firestoreService.getCategories(),
        firestoreService.getProducts(categoryId: categoryId),
      ]);

      categories = results[0] as List<CategoryModel>;
      products = results[1] as List<ProductModel>;
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }

  Future<void> selectCategory(String? categoryId) {
    return loadProducts(categoryId: categoryId);
  }
}
