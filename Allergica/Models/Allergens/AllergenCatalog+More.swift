import Foundation

/// The allergens in titled groups: the 14 EU main allergens first, then the further ones.
nonisolated extension AllergenCatalog {
    struct Group: Identifiable, Sendable {
        let id: String
        let title: String
        /// Other names of the group, e.g. in the other languages, that the search also finds.
        let aliases: [String]
        let allergens: [Allergen]

        /// True if the query is the start of a word of the group's name, so a search for its name lists all its
        /// allergens. A single letter is too unspecific.
        func matches(_ query: String) -> Bool {
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count >= 2, !trimmed.hasPrefix("=") else { return false }
            return ([title] + aliases).contains { TextMatching.contains(keyword: trimmed, in: $0) }
        }
    }

    static let mainGroup = Group(
        id: "main", title: String(localized: "Allergens with mandatory labeling"),
        aliases: [
            "Allergens with mandatory labeling",
            "Allergene mit Kennzeichnungspflicht",
            "Allergènes à déclaration obligatoire",
            "Allergeni a etichettatura obbligatoria",
            "EU",
            "EU 14",
            "Hauptallergene",
            "Kennzeichnung",
            "Pflicht",
            "main allergens",
            "labeling",
            "mandatory",
            "allergènes principaux",
            "déclaration",
            "allergeni principali",
            "etichettatura"
        ],
        allergens: main
    )

    static let moreGroups: [Group] = [fruitGroup, vegetablesGroup, legumesGroup, grainsGroup, meatGroup, otherGroup]

    /// The main allergens and the groups of further ones, in the order of the selection list.
    static let groups: [Group] = [mainGroup] + moreGroups

    /// All allergens beyond the 14 EU main allergens.
    static let more: [Allergen] = moreGroups.flatMap(\.allergens)
}
