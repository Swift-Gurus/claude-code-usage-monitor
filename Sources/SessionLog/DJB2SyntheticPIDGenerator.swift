/**
 solid-name: DJB2SyntheticPIDGenerator
 solid-category: utility
 solid-description: Derives a stable pseudo process id with the djb2 hash, shifted by an offset to avoid collisions.
 */
struct DJB2SyntheticPIDGenerator: SyntheticPIDGenerating {
    private let offset: Int

    init(offset: Int) {
        self.offset = offset
    }

    func generatePID(for id: String) -> Int {
        var value = 5_381
        for byte in id.utf8 {
            value = ((value << 5) &+ value) &+ Int(byte)
        }
        return abs(value % 1_000_000) + offset
    }
}
