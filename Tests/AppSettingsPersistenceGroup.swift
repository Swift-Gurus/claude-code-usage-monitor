import Testing

/**
 solid-name: AppSettingsPersistenceGroup
 solid-category: test-fixture
 solid-description: Groups the suites that share the process-wide settings defaults so they never run in parallel.
 */
@Suite("AppSettings persistence", .serialized)
struct AppSettingsPersistenceGroup {}
