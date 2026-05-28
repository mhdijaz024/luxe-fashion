import '../core/utils/error_mapper.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'base_view_model.dart';

class AuthViewModel extends BaseViewModel {
  AuthViewModel({
    required this.authService,
    required this.firestoreService,
  });

  final AuthService authService;
  final FirestoreService firestoreService;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    setLoading(true);
    setError(null);

    try {
      await authService.login(email: email, password: password);
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    setLoading(true);
    setError(null);

    try {
      await authService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<void> logout() async {
    setLoading(true);
    setError(null);

    try {
      await authService.logout();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    setLoading(true);
    setError(null);
    try {
      await authService.sendPasswordResetEmail(email);
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
