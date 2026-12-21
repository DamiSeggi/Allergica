@testable import Allergica
import Foundation
import Testing

struct HistoryEntryTests {
    private func makeEntry(
        status: CompatibilityStatus = .ok,
        allergenTags: [String]? = ["en:soybeans"],
        traceTags: [String]? = [],
        isComplete: Bool? = true
    ) -> HistoryEntry {
        HistoryEntry(
            id: UUID(),
            barcode: "3017620422003",
            productName: "Test",
            brand: nil,
            imageURL: nil,
            status: status,
            triggeredAllergens: [],
            scannedAt: Date(),
            allergenTags: allergenTags,
            traceTags: traceTags,
            ingredientsText: isComplete == nil ? nil : "sugar, salt",
            isIngredientsListComplete: isComplete
        )
    }

    @Test func statusFollowsTheCurrentAllergySelection() {
        let entry = makeEntry(allergenTags: ["en:milk"])
        #expect(entry.currentStatus(selectedKeys: ["eggs"]) == .ok)
        #expect(entry.currentStatus(selectedKeys: ["eggs", "milk"]) == .notOK)
    }

    @Test func statusReturnsToOKWhenAllergyIsRemoved() {
        let entry = makeEntry(status: .notOK, allergenTags: ["en:milk"])
        #expect(entry.currentStatus(selectedKeys: ["milk"]) == .notOK)
        #expect(entry.currentStatus(selectedKeys: []) == .ok)
    }

    @Test func tracesMakeTheStatusUncertain() {
        let entry = makeEntry(traceTags: ["en:eggs"])
        #expect(entry.currentStatus(selectedKeys: ["eggs"]) == .uncertain)
    }

    @Test func entryWithoutProductDataNeverShowsOK() {
        let entry = makeEntry(status: .ok, allergenTags: nil, traceTags: nil, isComplete: nil)
        #expect(entry.productSnapshot == nil)
        #expect(entry.currentStatus(selectedKeys: ["milk"]) == .uncertain)
    }

    @Test func entryWithoutProductDataKeepsStoredWarning() {
        let notOK = makeEntry(status: .notOK, allergenTags: nil, traceTags: nil, isComplete: nil)
        let uncertain = makeEntry(status: .uncertain, allergenTags: nil, traceTags: nil, isComplete: nil)
        #expect(notOK.currentStatus(selectedKeys: []) == .notOK)
        #expect(uncertain.currentStatus(selectedKeys: []) == .uncertain)
    }

    @Test func incompleteSnapshotIsUncertain() {
        let entry = makeEntry(isComplete: false)
        #expect(entry.currentStatus(selectedKeys: ["milk"]) == .uncertain)
    }

    @Test func decodesRowWithAndWithoutProductData() throws {
        let withData = """
        {"id":"6e828b7d-3588-4434-a1a1-c12be4b24875","barcode":"1","product_name":"A","brand":null,
         "image_url":null,"status":"ok","triggered_allergens":[],"scanned_at":"2026-12-18T16:03:39Z",
         "allergen_tags":["en:milk"],"trace_tags":[],"ingredients_text":"milk","ingredients_complete":true}
        """
        let legacy = """
        {"id":"6e828b7d-3588-4434-a1a1-c12be4b24876","barcode":"2","product_name":"B","brand":null,
         "image_url":null,"status":"ok","triggered_allergens":[],"scanned_at":"2026-12-18T16:03:39Z"}
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let first = try decoder.decode(HistoryEntry.self, from: Data(withData.utf8))
        let second = try decoder.decode(HistoryEntry.self, from: Data(legacy.utf8))
        #expect(first.productSnapshot != nil)
        #expect(second.productSnapshot == nil)
    }

    @Test func entryWithoutNameAndProductDataHasNothingToShow() {
        let notFound = HistoryEntry(
            id: UUID(), barcode: "4001234567890", productName: nil, brand: nil, imageURL: nil,
            status: .uncertain, triggeredAllergens: [], scannedAt: Date(),
            allergenTags: nil, traceTags: nil, ingredientsText: nil, isIngredientsListComplete: nil
        )
        #expect(!notFound.hasProductInfo)
        #expect(makeEntry().hasProductInfo)
        #expect(makeEntry(isComplete: nil).hasProductInfo)
    }
}
