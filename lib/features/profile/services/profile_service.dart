import '../../../core/services/storage_service.dart';
import '../../../data/models/profile.dart';

class ProfileService {
  const ProfileService(this._storage);

  final StorageService _storage;

  Profile load() {
    final json = _storage.readProfile();
    return json == null ? const Profile() : Profile.fromJson(json);
  }

  Future<void> save(Profile profile) => _storage.writeProfile(profile.toJson());
}
