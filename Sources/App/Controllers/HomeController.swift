import Fluent
import Vapor

// Phase 0 home page. Proves the full path end to end: it writes a row to Postgres
// and reads the running total back, then renders it through Leaf.
struct HomeController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        routes.get(use: index)
    }

    @Sendable
    func index(req: Request) async throws -> View {
        try await Ping().create(on: req.db)
        let count = try await Ping.query(on: req.db).count()
        return try await req.view.render("index", IndexContext(pingCount: count))
    }
}

struct IndexContext: Content {
    let pingCount: Int
}
