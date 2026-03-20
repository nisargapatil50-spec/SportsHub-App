// Services/CacheService.swift
// CoreData caching for live match scores (offline support)

internal import CoreData

final class CacheService {
    static let shared = CacheService()
    private let context: NSManagedObjectContext
    private let cacheExpirySeconds: TimeInterval = 300 // 5 minutes

    private init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }

    // MARK: - Save matches to cache
    func cacheMatches(_ matches: [Match]) {
        // Clear old cache first
        clearCache()

        for match in matches {
            let entity = CachedMatchEntity(context: context)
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
            entity.cachedAt = Date()
        }

        try? context.save()
    }

    // MARK: - Load cached matches
    func loadCachedMatches() -> [Match]? {
        let req: NSFetchRequest<CachedMatchEntity> = CachedMatchEntity.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(keyPath: \CachedMatchEntity.cachedAt, ascending: false)]

        guard let entities = try? context.fetch(req), !entities.isEmpty else { return nil }

        // Check if cache is still fresh
        if let cachedAt = entities.first?.cachedAt,
           Date().timeIntervalSince(cachedAt) > cacheExpirySeconds {
            clearCache()
            return nil
        }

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

    // MARK: - Cache age string for UI
    func cacheAgeString() -> String? {
        let req: NSFetchRequest<CachedMatchEntity> = CachedMatchEntity.fetchRequest()
        req.fetchLimit = 1
        guard let entity = try? context.fetch(req).first,
              let cachedAt = entity.cachedAt else { return nil }

        let mins = Int(Date().timeIntervalSince(cachedAt) / 60)
        if mins < 1 { return "Just updated" }
        if mins == 1 { return "1 min ago" }
        return "\(mins) mins ago"
    }

    // MARK: - Clear cache
    func clearCache() {
        let req: NSFetchRequest<NSFetchRequestResult> = CachedMatchEntity.fetchRequest()
        let deleteReq = NSBatchDeleteRequest(fetchRequest: req)
        _ = try? context.execute(deleteReq)
        try? context.save()
    }

    var isCacheAvailable: Bool {
        loadCachedMatches() != nil
    }
}
