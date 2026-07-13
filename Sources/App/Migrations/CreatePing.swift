import Fluent

struct CreatePing: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema("pings")
            .id()
            .field("created_at", .datetime)
            .create()
    }

    func revert(on database: Database) async throws {
        try await database.schema("pings").delete()
    }
}
