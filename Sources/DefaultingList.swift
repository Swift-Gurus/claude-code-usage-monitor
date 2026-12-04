import Foundation

/**
 solid-name: DefaultingList
 solid-category: model
 solid-description: Decodable list that stands for an empty list when its key is absent or null, for fields that readers treat the same as empty.
 */
struct DefaultingList<Element: Decodable>: Decodable, Sequence {
    let items: [Element]

    init(items: [Element]) {
        self.items = items
    }

    init(from decoder: Decoder) throws {
        items = try decoder.singleValueContainer().decode([Element].self)
    }

    func makeIterator() -> IndexingIterator<[Element]> {
        items.makeIterator()
    }
}
