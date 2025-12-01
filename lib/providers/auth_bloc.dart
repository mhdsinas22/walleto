// import 'dart:async';

// import 'package:equatable/equatable.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:walleto/services/auth_service.dart';

// part 'auth_event.dart';
// part 'auth_state.dart';

// /// Coordinates every authentication entry point and exposes a simple state.
// class AuthBloc extends Bloc<AuthEvent, AuthState> {
//   AuthBloc({AuthService? authService})
//     : _authService = authService ?? AuthService(),
//       super(const AuthInitial()) {
//     on<AuthObserveRequested>(_onObserveRequested);
//     on<AuthSignInRequested>(_onSignInRequested);
//     on<AuthRegisterRequested>(_onRegisterRequested);
//     on<AuthSignOutRequested>(_onSignOutRequested);
//     on<AuthGoogleRequested>(_onGoogleRequested);
//     on<_AuthUserChanged>(_onAuthUserChanged);
//   }

//   final AuthService _authService;
//   StreamSubscription<User?>? _authSubscription;

//   void _onObserveRequested(
//     AuthObserveRequested event,
//     Emitter<AuthState> emit,
//   ) {
//     emit(const AuthLoading());
//     _authSubscription?.cancel();
//     _authSubscription = _authService.authStateChanges.listen(
//       (user) => add(_AuthUserChanged(user)),
//     );
//   }

//   Future<void> _onSignInRequested(
//     AuthSignInRequested event,
//     Emitter<AuthState> emit,
//   ) async {
//     try {
//       emit(const AuthLoading());
//       await _authService.signInWithEmail(
//         email: event.email,
//         password: event.password,
//       );
//     } on FirebaseAuthException catch (error) {
//       emit(AuthFailure(error.message ?? 'Failed to sign in'));
//       emit(const Unauthenticated());
//     }
//   }

//   Future<void> _onRegisterRequested(
//     AuthRegisterRequested event,
//     Emitter<AuthState> emit,
//   ) async {
//     try {
//       emit(const AuthLoading());
//       await _authService.registerWithEmail(
//         email: event.email,
//         password: event.password,
//       );
//     } on FirebaseAuthException catch (error) {
//       emit(AuthFailure(error.message ?? 'Failed to register'));
//       emit(const Unauthenticated());
//     }
//   }

//   Future<void> _onGoogleRequested(
//     AuthGoogleRequested event,
//     Emitter<AuthState> emit,
//   ) async {
//     try {
//       emit(const AuthLoading());
//       await _authService.signInWithGoogle();
//     } on FirebaseAuthException catch (error) {
//       emit(AuthFailure(error.message ?? 'Google Sign-In failed'));
//       emit(const Unauthenticated());
//     }
//   }

//   Future<void> _onSignOutRequested(
//     AuthSignOutRequested event,
//     Emitter<AuthState> emit,
//   ) async {
//     await _authService.signOut();
//     emit(const Unauthenticated());
//   }

//   void _onAuthUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
//     final user = event.user;
//     if (user == null) {
//       emit(const Unauthenticated());
//     } else {
//       emit(Authenticated(user));
//     }
//   }

//   @override
//   Future<void> close() {
//     _authSubscription?.cancel();
//     return super.close();
//   }
// }
