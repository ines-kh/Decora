/// Favoris de l'utilisateur (inspirations et meubles du catalogue).
abstract class FavoritesRepository {
  Stream<Set<String>> watch(String uid);
  Future<void> setFavorite(String uid, String id, bool favorite);
}
