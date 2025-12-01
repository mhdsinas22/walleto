// part of 'auth_bloc.dart';

// sealed class AuthState extends Equatable {
//   const AuthState();

//   @override
//   List<Object?> get props => [];
// }

// class AuthInitial extends AuthState {
//   const AuthInitial();
// }

// class AuthLoading extends AuthState {
//   const AuthLoading();
// }

// class Authenticated extends AuthState {
//   const Authenticated(this.user);

//   final User user;

//   @override
//   List<Object?> get props => [user.uid];
// }

// class Unauthenticated extends AuthState {
//   const Unauthenticated();
// }

// class AuthFailure extends AuthState {
//   const AuthFailure(this.message);

//   final String message;

//   @override
//   List<Object?> get props => [message];
// }
