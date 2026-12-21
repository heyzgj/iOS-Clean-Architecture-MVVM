import Foundation

protocol FavoritesStorage {
    func fetchFavorites() -> [Movie]
    func addFavorite(_ movie: Movie)
    func removeFavorite(withId id: Movie.Identifier)
}
