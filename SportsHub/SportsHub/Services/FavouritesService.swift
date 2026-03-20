// Services/FavouritesService.swift

internal import CoreData
import SwiftUI
import Combine

final class FavouritesService: ObservableObject {
    static let shared = FavouritesService()

    // Store IDs in simple Sets — no @Published needed here
    // Views observe via .onAppear or direct ViewModel refresh
    private(set) var favouritePlayerIDs: Set<String> = []
    private(set) var favouriteMatchIDs: Set<String> = []

    private var _context: NSManagedObjectContext?
    private var context: NSManagedObjectContext {
        if let ctx = _context { return ctx }
        let ctx = PersistenceController.shared.container.viewContext
        _context = ctx
        return ctx
    }

    private init() {}

    // MARK: - Load IDs into memory
    func loadFavouriteIDs() {
        let playerReq: NSFetchRequest<FavouritePlayerEntity> = FavouritePlayerEntity.fetchRequest()
        let matchReq: NSFetchRequest<FavouriteMatchEntity> = FavouriteMatchEntity.fetchRequest()

        if let players = try? context.fetch(playerReq) {
            favouritePlayerIDs = Set(players.compactMap { $0.id })
        }
        if let matches = try? context.fetch(matchReq) {
            favouriteMatchIDs = Set(matches.compactMap { $0.id })
        }
    }

    // MARK: - Players
    func isPlayerFavourited(_ player: Player) -> Bool {
        favouritePlayerIDs.contains(player.id)
    }

    func toggleFavourite(player: Player) {
        if isPlayerFavourited(player) { removePlayer(player) }
        else { savePlayer(player) }
        objectWillChange.send()
    }

    private func savePlayer(_ player: Player) {
        let entity = FavouritePlayerEntity(context: context)
        entity.id = player.id
        entity.name = player.name
        entity.team = player.team
        entity.sport = player.sport
        entity.nationality = player.nationality
        entity.position = player.position
        entity.dateOfBirth = player.dateOfBirth
        entity.height = player.height
        entity.weight = player.weight
        entity.thumbURL = player.thumbURL
        entity.savedAt = Date()
        save()
        favouritePlayerIDs.insert(player.id)
    }

    private func removePlayer(_ player: Player) {
        let req: NSFetchRequest<FavouritePlayerEntity> = FavouritePlayerEntity.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", player.id)
        if let entity = try? context.fetch(req).first {
            context.delete(entity)
            save()
        }
        favouritePlayerIDs.remove(player.id)
    }

    func fetchFavouritePlayers() -> [Player] {
        let req: NSFetchRequest<FavouritePlayerEntity> = FavouritePlayerEntity.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(keyPath: \FavouritePlayerEntity.savedAt, ascending: false)]
        guard let entities = try? context.fetch(req) else { return [] }
        return entities.map {
            Player(
                id: $0.id ?? UUID().uuidString,
                name: $0.name ?? "Unknown",
                team: $0.team ?? "",
                sport: $0.sport ?? "",
                nationality: $0.nationality,
                position: $0.position,
                dateOfBirth: $0.dateOfBirth,
                height: $0.height,
                weight: $0.weight,
                thumbURL: $0.thumbURL,
                description: nil,
                stats: nil
            )
        }
    }

    // MARK: - Matches
    func isMatchFavourited(_ match: Match) -> Bool {
        favouriteMatchIDs.contains(match.id)
    }

    func toggleFavourite(match: Match) {
        if isMatchFavourited(match) { removeMatch(match) }
        else { saveMatch(match) }
        objectWillChange.send()
    }

    private func saveMatch(_ match: Match) {
        let entity = FavouriteMatchEntity(context: context)
        entity.id = match.id
        entity.homeTeam = match.homeTeam
        entity.awayTeam = match.awayTeam
        entity.homeScore = match.homeScore
        entity.awayScore = match.awayScore
        entity.status = match.status.rawValue
        entity.sport = match.sport
        entity.league = match.league
        entity.date = match.date
        entity.venue = match.venue
        entity.savedAt = Date()
        save()
        favouriteMatchIDs.insert(match.id)
    }

    private func removeMatch(_ match: Match) {
        let req: NSFetchRequest<FavouriteMatchEntity> = FavouriteMatchEntity.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", match.id)
        if let entity = try? context.fetch(req).first {
            context.delete(entity)
            save()
        }
        favouriteMatchIDs.remove(match.id)
    }

    func fetchFavouriteMatches() -> [Match] {
        let req: NSFetchRequest<FavouriteMatchEntity> = FavouriteMatchEntity.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(keyPath: \FavouriteMatchEntity.savedAt, ascending: false)]
        guard let entities = try? context.fetch(req) else { return [] }
        return entities.map {
            Match(
                id: $0.id ?? UUID().uuidString,
                homeTeam: $0.homeTeam ?? "",
                awayTeam: $0.awayTeam ?? "",
                homeScore: $0.homeScore ?? "-",
                awayScore: $0.awayScore ?? "-",
                status: Match.MatchStatus(rawValue: $0.status ?? "NS") ?? .upcoming,
                sport: $0.sport ?? "",
                league: $0.league ?? "",
                date: $0.date ?? "",
                venue: $0.venue,
                homeTeamBadge: nil,
                awayTeamBadge: nil
            )
        }
    }

    // MARK: - Save
    private func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
