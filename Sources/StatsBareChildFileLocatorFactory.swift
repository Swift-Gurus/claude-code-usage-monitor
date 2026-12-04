import Foundation

/**
 solid-name: StatsBareChildFileLocatorFactory
 solid-category: factory
 solid-description: Builds the stats bare child locator that reads the first thirty lines, up to four megabytes, of each transcript to find the
   spawned-by marker.
 */
struct StatsBareChildFileLocatorFactory {
    private let prefixLineLimit = 30
    private let prefixByteLimit = 4 * 1_024 * 1_024

    func makeLocator() -> StatsBareChildFileLocating {
        let prefixReader = JSONLPrefixReader(lineLimit: prefixLineLimit, byteLimit: prefixByteLimit)
        return DefaultStatsBareChildFileLocator(
            fileSystem: FileManager.default,
            parents: SpawnedByParentIDReader(
                firstUserRecords: PrefixFirstUserRecordReader(prefixReader: prefixReader, lineLimit: prefixLineLimit)
            )
        )
    }
}
