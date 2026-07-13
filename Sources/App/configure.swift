import Fluent
import FluentPostgresDriver
import Leaf
import Vapor

// Wires up static files, templating, the database, and migrations.
public func configure(_ app: Application) async throws {
    // Serve Public/ (CSS, JS, fonts, favicon).
    app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    // Leaf server-side templates.
    app.views.use(.leaf)

    // Postgres. In every hosted environment we pass a full DATABASE_URL;
    // locally we fall back to discrete vars matching docker-compose.yml.
    if let databaseURL = Environment.get("DATABASE_URL") {
        let config = try SQLPostgresConfiguration(url: databaseURL)
        app.databases.use(.postgres(configuration: config), as: .psql)
    } else {
        app.databases.use(
            .postgres(
                configuration: SQLPostgresConfiguration(
                    hostname: Environment.get("DATABASE_HOST") ?? "localhost",
                    port: Environment.get("DATABASE_PORT").flatMap(Int.init) ?? SQLPostgresConfiguration.ianaPortNumber,
                    username: Environment.get("DATABASE_USERNAME") ?? "stacks",
                    password: Environment.get("DATABASE_PASSWORD") ?? "stacks",
                    database: Environment.get("DATABASE_NAME") ?? "stacks",
                    tls: .disable
                )
            ),
            as: .psql
        )
    }

    // Migrations. Production applies them via the `migrate` release command
    // (see fly.*.toml); every other environment auto-migrates on boot.
    app.migrations.add(CreatePing())
    if app.environment != .production {
        try await app.autoMigrate()
    }

    try routes(app)
}
