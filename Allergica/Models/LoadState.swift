import Foundation

/// Progress of loading remote data into a store.
nonisolated enum LoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed
}
