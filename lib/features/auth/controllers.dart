import 'package:blood_donation_app/data/services/service_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/user_model.dart';
import '../../core/utils.dart';

// Sign Up Controller
final signUpControllerProvider =
    NotifierProvider<SignUpController, SignUpState>(() {
  return SignUpController();
});

class SignUpState {
  final bool isLoading;
  final String? error;
  final bool isDonor;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;
  final DateTime? lastDonationDate;
  final bool isFormValid;

  SignUpState({
    this.isLoading = false,
    this.error,
    this.isDonor = false,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.confirmPassword = '',
    this.lastDonationDate,
    this.isFormValid = false,
  });

  SignUpState copyWith({
    bool? isLoading,
    String? error,
    bool? isDonor,
    String? fullName,
    String? email,
    String? phone,
    String? password,
    String? confirmPassword,
    DateTime? lastDonationDate,
    bool? isFormValid,
  }) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isDonor: isDonor ?? this.isDonor,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      isFormValid: isFormValid ?? this.isFormValid,
    );
  }
}

class SignUpController extends Notifier<SignUpState> {
  @override
  SignUpState build() {
    return SignUpState();
  }

  void updateField(String field, dynamic value) {
    switch (field) {
      case 'isDonor':
        state = state.copyWith(isDonor: value as bool);
        break;
      case 'fullName':
        state = state.copyWith(fullName: value as String);
        break;
      case 'email':
        state = state.copyWith(email: value as String);
        break;
      case 'phone':
        state = state.copyWith(phone: value as String);
        break;
      case 'password':
        state = state.copyWith(password: value as String);
        break;
      case 'confirmPassword':
        state = state.copyWith(confirmPassword: value as String);
        break;
      case 'lastDonationDate':
        state = state.copyWith(lastDonationDate: value as DateTime?);
        break;
    }
    _validateForm();
  }

  void _validateForm() {
    final isValid = state.fullName.isNotEmpty &&
        state.email.isNotEmpty &&
        state.phone.isNotEmpty &&
        state.password.isNotEmpty &&
        state.confirmPassword.isNotEmpty &&
        AppUtils.validateName(state.fullName) == null &&
        AppUtils.validateEmail(state.email) == null &&
        AppUtils.validatePhone(state.phone) == null &&
        AppUtils.validatePassword(state.password) == null &&
        AppUtils.validateConfirmPassword(
                state.confirmPassword, state.password) ==
            null;

    state = state.copyWith(isFormValid: isValid);
  }

  Future<bool> signUp() async {
    if (!state.isFormValid) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final authService = ref.read(authServiceProvider);

      // Create Firebase Auth user
      final userCredential = await authService.createUserWithEmailAndPassword(
        state.email,
        state.password,
      );

      // Create user profile in Firestore
      final user = UserModel(
        uid: userCredential.user!.uid,
        fullName: state.fullName,
        email: state.email,
        phone: state.phone,
        isDonor: state.isDonor,
        lastDonationDate: state.lastDonationDate,
        createdAt: DateTime.now(),
      );

      await authService.createUserProfile(user);

      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to create account';

      switch (e.code) {
        case 'email-already-in-use':
          errorMessage =
              'An account with this email already exists. Please sign in instead';
          break;
        case 'weak-password':
          errorMessage =
              'Password is too weak. Please choose a stronger password';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password sign up is not enabled';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many requests. Please try again later';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection';
          break;
        default:
          errorMessage = 'Account creation failed. Please try again';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      // Handle the PigeonUserDetails error specifically
      if (e.toString().contains('PigeonUserDetails') ||
          e.toString().contains('subtype of type') ||
          e.toString().contains('type cast')) {
        // The user was actually created successfully, but there's a plugin issue
        // Wait a moment for the auth state to update
        await Future.delayed(const Duration(milliseconds: 1000));

        final currentUser = ref.read(authServiceProvider).currentUser;
        if (currentUser != null && currentUser.email == state.email) {
          // User was created successfully, create the profile
          final user = UserModel(
            uid: currentUser.uid,
            fullName: state.fullName,
            email: state.email,
            phone: state.phone,
            isDonor: state.isDonor,
            lastDonationDate: state.lastDonationDate,
            createdAt: DateTime.now(),
          );

          try {
            await ref.read(authServiceProvider).createUserProfile(user);
            state = state.copyWith(isLoading: false);
            return true;
          } catch (profileError) {
            // Even if profile creation fails, the account was created
            state = state.copyWith(isLoading: false);
            return true;
          }
        }
      }

      state = state.copyWith(
          isLoading: false,
          error: 'An unexpected error occurred. Please try again');
      return false;
    }
  }
}

// Sign In Controller
final signInControllerProvider =
    NotifierProvider<SignInController, SignInState>(() {
  return SignInController();
});

class SignInState {
  final bool isLoading;
  final String? error;
  final String email;
  final String password;
  final bool isFormValid;

  SignInState({
    this.isLoading = false,
    this.error,
    this.email = '',
    this.password = '',
    this.isFormValid = false,
  });

  SignInState copyWith({
    bool? isLoading,
    String? error,
    String? email,
    String? password,
    bool? isFormValid,
  }) {
    return SignInState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      email: email ?? this.email,
      password: password ?? this.password,
      isFormValid: isFormValid ?? this.isFormValid,
    );
  }
}

class SignInController extends Notifier<SignInState> {
  @override
  SignInState build() {
    return SignInState();
  }

  void updateField(String field, String value) {
    switch (field) {
      case 'email':
        state = state.copyWith(email: value);
        break;
      case 'password':
        state = state.copyWith(password: value);
        break;
    }
    _validateForm();
  }

  void _validateForm() {
    final isValid = state.email.isNotEmpty &&
        state.password.isNotEmpty &&
        AppUtils.validateEmail(state.email) == null &&
        AppUtils.validatePassword(state.password) == null;

    state = state.copyWith(isFormValid: isValid);
  }

  Future<bool> signIn() async {
    if (!state.isFormValid) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithEmailAndPassword(state.email, state.password);

      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to sign in';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email address';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again';
          break;
        case 'invalid-credential':
          errorMessage =
              'Invalid email or password. Please check your credentials';
          break;
        case 'user-disabled':
          errorMessage =
              'This account has been disabled. Please contact support';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password sign in is not enabled';
          break;
        default:
          errorMessage = 'Sign in failed. Please try again';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
          isLoading: false,
          error: 'An unexpected error occurred. Please try again');
      return false;
    }
  }
}

// Forgot Password Controller
final forgotPasswordControllerProvider =
    NotifierProvider<ForgotPasswordController, ForgotPasswordState>(() {
  return ForgotPasswordController();
});

class ForgotPasswordState {
  final bool isLoading;
  final String? error;
  final String email;
  final bool isFormValid;
  final bool isSuccess;

  ForgotPasswordState({
    this.isLoading = false,
    this.error,
    this.email = '',
    this.isFormValid = false,
    this.isSuccess = false,
  });

  ForgotPasswordState copyWith({
    bool? isLoading,
    String? error,
    String? email,
    bool? isFormValid,
    bool? isSuccess,
  }) {
    return ForgotPasswordState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      email: email ?? this.email,
      isFormValid: isFormValid ?? this.isFormValid,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class ForgotPasswordController extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() {
    return ForgotPasswordState();
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email, isSuccess: false);
    _validateForm();
  }

  void _validateForm() {
    final isValid =
        state.email.isNotEmpty && AppUtils.validateEmail(state.email) == null;

    state = state.copyWith(isFormValid: isValid);
  }

  Future<bool> resetPassword() async {
    if (!state.isFormValid) return false;

    state = state.copyWith(isLoading: true, error: null, isSuccess: false);

    try {
      final authService = ref.read(authServiceProvider);
      await authService.resetPassword(state.email);

      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to send reset email';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email address';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many requests. Please try again later';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Password reset is not enabled for this account';
          break;
        default:
          errorMessage = 'Failed to send reset email. Please try again';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
          isLoading: false,
          error: 'An unexpected error occurred. Please try again');
      return false;
    }
  }
}

// Change Password Controller
final changePasswordControllerProvider =
    NotifierProvider<ChangePasswordController, ChangePasswordState>(() {
  return ChangePasswordController();
});

class ChangePasswordState {
  final bool isLoading;
  final String? error;
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;
  final bool isFormValid;
  final bool isSuccess;

  ChangePasswordState({
    this.isLoading = false,
    this.error,
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.isFormValid = false,
    this.isSuccess = false,
  });

  ChangePasswordState copyWith({
    bool? isLoading,
    String? error,
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    bool? isFormValid,
    bool? isSuccess,
  }) {
    return ChangePasswordState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isFormValid: isFormValid ?? this.isFormValid,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class ChangePasswordController extends Notifier<ChangePasswordState> {
  @override
  ChangePasswordState build() {
    return ChangePasswordState();
  }

  void updateField(String field, String value) {
    switch (field) {
      case 'currentPassword':
        state = state.copyWith(currentPassword: value, isSuccess: false);
        break;
      case 'newPassword':
        state = state.copyWith(newPassword: value, isSuccess: false);
        break;
      case 'confirmPassword':
        state = state.copyWith(confirmPassword: value, isSuccess: false);
        break;
    }
    _validateForm();
  }

  void _validateForm() {
    final isValid = state.currentPassword.isNotEmpty &&
        state.newPassword.isNotEmpty &&
        state.confirmPassword.isNotEmpty &&
        AppUtils.validatePassword(state.newPassword) == null &&
        state.newPassword == state.confirmPassword &&
        state.newPassword != state.currentPassword;

    state = state.copyWith(isFormValid: isValid);
  }

  Future<bool> changePassword() async {
    if (!state.isFormValid) return false;

    state = state.copyWith(isLoading: true, error: null, isSuccess: false);

    try {
      final authService = ref.read(authServiceProvider);
      await authService.changePassword(
          state.currentPassword, state.newPassword);

      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to change password';

      switch (e.code) {
        case 'wrong-password':
          errorMessage = 'Current password is incorrect';
          break;
        case 'weak-password':
          errorMessage =
              'New password is too weak. Please choose a stronger password';
          break;
        case 'requires-recent-login':
          errorMessage = 'Please sign in again before changing your password';
          break;
        case 'user-mismatch':
          errorMessage = 'User mismatch. Please try again';
          break;
        case 'user-not-found':
          errorMessage = 'User not found. Please sign in again';
          break;
        case 'invalid-credential':
          errorMessage =
              'Invalid credentials. Please check your current password';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many attempts. Please try again later';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection';
          break;
        default:
          errorMessage = 'Failed to change password: ${e.message}';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: 'An unexpected error occurred');
      return false;
    }
  }

  void resetState() {
    state = ChangePasswordState();
  }
}
