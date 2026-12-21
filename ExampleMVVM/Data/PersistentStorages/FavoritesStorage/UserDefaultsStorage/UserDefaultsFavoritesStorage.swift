import Foundation

final class UserDefaultsFavoritesStorage: FavoritesStorage {

    private enum Keys {
        static let favorites = "favorites.movies.v1"
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func fetchFavorites() -> [Movie] {
        return fetchRecords().map { $0.toDomain() }
    }

    func addFavorite(_ movie: Movie) {
        var records = fetchRecords()
        records.removeAll { $0.id == movie.id }
        records.insert(FavoriteMovieRecord(movie: movie), at: 0)
        save(records)
    }

    func removeFavorite(withId id: Movie.Identifier) {
        var records = fetchRecords()
        records.removeAll { $0.id == id }
        save(records)
    }

    // MARK: - Private

    private func fetchRecords() -> [FavoriteMovieRecord] {
        guard let data = userDefaults.data(forKey: Keys.favorites),
              let records = try? JSONDecoder().decode([FavoriteMovieRecord].self, from: data) else {
            return []
        }
        return records
    }

    private func save(_ records: [FavoriteMovieRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        userDefaults.set(data, forKey: Keys.favorites)
    }
}

private struct FavoriteMovieRecord: Codable {
    let id: String
    let title: String?
    let posterPath: String?
    let overview: String?
    let releaseDate: Date?

    init(movie: Movie) {
        self.id = movie.id
        self.title = movie.title
        self.posterPath = movie.posterPath
        self.overview = movie.overview
        self.releaseDate = movie.releaseDate
    }

    func toDomain() -> Movie {
        Movie(id: id,
              title: title,
              genre: nil,
              posterPath: posterPath,
              overview: overview,
              releaseDate: releaseDate)
    }
}
