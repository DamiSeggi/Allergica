import Foundation

/// Splits a raw ingredients text into a clean list of entries.
nonisolated enum IngredientList {
    /// Leading labels such as "Ingredients:" or "Zutaten:" that are not part of the list.
    private static let labelPattern = "^\\s*(ingredients?|zutaten|ingr[eé]dients?|ingredientes|ingredienti)\\s*:\\s*"

    /// Entries are separated by commas or semicolons outside of brackets. Decimal commas
    /// such as in "8,7 %" do not separate entries.
    static func items(from text: String) -> [String] {
        let characters = Array(
            text.replacingOccurrences(of: labelPattern, with: "", options: [.regularExpression, .caseInsensitive])
        )
        var items: [String] = []
        var current = ""
        var depth = 0

        for (index, character) in characters.enumerated() {
            switch character {
            case "(", "[":
                depth += 1
                current.append(character)
            case ")", "]":
                depth = max(0, depth - 1)
                current.append(character)
            case "," where depth == 0 && !isDecimalSeparator(at: index, in: characters),
                 ";" where depth == 0:
                items.append(current)
                current = ""
            default:
                current.append(character)
            }
        }
        items.append(current)
        return items.compactMap(clean)
    }

    private static func isDecimalSeparator(at index: Int, in characters: [Character]) -> Bool {
        guard index > 0, index < characters.count - 1 else { return false }
        return characters[index - 1].isNumber && characters[index + 1].isNumber
    }

    /// Trims, collapses whitespace and capitalizes the first letter. Entries written in
    /// capitals only are converted to normal case.
    private static func clean(_ item: String) -> String? {
        let words = item.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        var trimmed = words.trimmingCharacters(in: CharacterSet(charactersIn: ".:;, "))
        guard !trimmed.isEmpty else { return nil }
        if !trimmed.contains(where: \.isLowercase) {
            trimmed = trimmed.lowercased()
        }
        return trimmed.prefix(1).uppercased() + trimmed.dropFirst()
    }
}
