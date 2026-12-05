import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Registers a new customer account with `role = "user"`.
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();

    if (trimmedName.isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Full name is required.',
          fieldErrors: {'name': 'Full name is required.'},
        ),
      );
    }

    if (password.length < BusinessConstants.minPasswordLength) {
      return Err(
        ValidationFailure(
          message:
              'Password must be at least ${BusinessConstants.minPasswordLength} characters.',
          fieldErrors: {
            'password':
                'Use at least ${BusinessConstants.minPasswordLength} characters.',
          },
        ),
      );
    }

    return _repository.register(
      name: trimmedName,
      email: trimmedEmail,
      password: password,
    );
  }
}
