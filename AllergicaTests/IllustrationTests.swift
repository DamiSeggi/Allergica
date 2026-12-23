@testable import Allergica
import Testing
import UIKit

struct IllustrationTests {
    @Test func everyAllergenWithAnIconHasItsImage() {
        let icons = AllergenCatalog.all.compactMap(\.icon)
        #expect(!icons.isEmpty)
        for icon in icons {
            #expect(UIImage(named: icon) != nil, "\(icon)")
        }
    }

    @Test func everyTopLevelAllergenHasAnIcon() {
        for allergen in AllergenCatalog.all {
            #expect(allergen.icon != nil, "\(allergen.key)")
        }
    }

    @Test func everyGroupHasATintOfItsOwn() {
        let ids = AllergenCatalog.groups.map(\.id)
        #expect(Set(ids).count == ids.count)
        for id in ids {
            #expect(Theme.Palette.groupTint(id) != Theme.Palette.background, "\(id)")
        }
    }
}
