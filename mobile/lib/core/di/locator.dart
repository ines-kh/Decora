import 'package:get_it/get_it.dart';

import '../../planner/layout_advisor.dart';
import '../../repositories/impl/api_ai_repository.dart';
import '../../repositories/impl/api_catalog_admin_repository.dart';
import '../../repositories/impl/api_catalog_repository.dart';
import '../../repositories/impl/api_score_repository.dart';
import '../../repositories/impl/firebase_auth_repository.dart';
import '../../repositories/impl/firestore_favorites_repository.dart';
import '../../repositories/impl/firestore_item_repository.dart';
import '../../repositories/impl/firestore_profile_repository.dart';
import '../../repositories/impl/firestore_rental_repository.dart';
import '../../repositories/impl/firestore_room_repository.dart';
import '../../repositories/interfaces/ai_repository.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/catalog_admin_repository.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../repositories/interfaces/favorites_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../repositories/interfaces/rental_repository.dart';
import '../../repositories/interfaces/score_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../services/connectivity_service.dart';
import '../network/api_client.dart';

/// Injection de dépendances : on enregistre les implémentations derrière
/// leurs interfaces (on peut les remplacer par des fausses pour les tests).
final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  locator.registerLazySingleton<CloudinaryService>(() => CloudinaryService());

  final connectivity = ConnectivityService();
  await connectivity.init();
  locator.registerSingleton<ConnectivityService>(connectivity);

  locator.registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository());
  locator.registerLazySingleton<ApiClient>(
    () => ApiClient(tokenProvider: () => locator<AuthRepository>().getIdToken()),
  );
  locator.registerLazySingleton<LayoutAdvisor>(() => ApiLayoutAdvisor(locator<ApiClient>()));
  locator.registerLazySingleton<AiRepository>(() => ApiAiRepository(locator<ApiClient>()));
  locator.registerLazySingleton<CatalogRepository>(() => ApiCatalogRepository(locator<ApiClient>()));
  locator.registerLazySingleton<CatalogAdminRepository>(() => ApiCatalogAdminRepository(locator<ApiClient>()));
  locator.registerLazySingleton<RentalRepository>(() => FirestoreRentalRepository());
  locator.registerLazySingleton<ScoreRepository>(() => ApiScoreRepository(locator<ApiClient>()));
  locator.registerLazySingleton<RoomRepository>(() => FirestoreRoomRepository());
  locator.registerLazySingleton<ItemRepository>(() => FirestoreItemRepository());
  locator.registerLazySingleton<FavoritesRepository>(() => FirestoreFavoritesRepository());
  locator.registerLazySingleton<ProfileRepository>(
    () => FirestoreProfileRepository(cloudinary: locator<CloudinaryService>()),
  );
}
