part of 'profile_bloc.dart';

class ProfileState extends Equatable {
  const ProfileState(this.profile);

  final Profile profile;

  @override
  List<Object?> get props => [profile];
}
