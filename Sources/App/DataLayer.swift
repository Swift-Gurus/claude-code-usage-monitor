/**
 solid-name: DataLayer
 solid-category: model
 solid-description: The assembled data layer of the app, the refresh data store and the coordinator that refreshes it.
 */
@MainActor
struct DataLayer {
    let dataStore: RefreshDataStore
    let refreshCoordinator: DataRefreshCoordinator
}
