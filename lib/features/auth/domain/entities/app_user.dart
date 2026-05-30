import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String uid;
  final String? email;
  final bool isAnonymous;

  const AppUser({
    required this.uid,
    required this.email,
    required this.isAnonymous,
  });

  @override
  List<Object?> get props => [uid, email, isAnonymous];
}
