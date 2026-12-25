@testable import Allergica
import Foundation
import Testing

/// Answers every request with a fixed body and records the URL of the last request.
private final nonisolated class StubURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var body = Data()
    nonisolated(unsafe) static var lastURL: URL?

    override class func canInit(with _: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastURL = request.url
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@Suite(.serialized)
struct OpenFoodFactsServiceTests {
    private func product(json: String) async throws -> Product? {
        StubURLProtocol.body = Data(json.utf8)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let service = OpenFoodFactsService(userAgent: "Test", session: URLSession(configuration: configuration))
        return try await service.product(forBarcode: "3017620422003")
    }

    @Test func theRequestAsksForTheTranslationsOfTheIngredients() async throws {
        _ = try await product(json: #"{"status": 1, "product": {"code": "3017620422003"}}"#)
        let query = StubURLProtocol.lastURL?.query() ?? ""
        for language in ["en", "de", "fr", "it", "es"] {
            #expect(query.contains("ingredients_text_\(language)"))
        }
    }

    @Test func aTranslationReplacesAnUnreadablePrintedText() async throws {
        let json = """
        {"status": 1, "product": {"code": "3017620422003",
         "ingredients_text": "Suiker, cacaomassa, hazelnoten 12%, palmolie, cacaoboter, volle melk, zout",
         "ingredients_text_en": "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, whole milk, salt"}}
        """
        let result = try await product(json: json)
        #expect(result?.ingredientsText == "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, whole milk, salt")
    }

    @Test func aReadablePrintedTextIsNotReplaced() async throws {
        let json = """
        {"status": 1, "product": {"code": "3017620422003",
         "ingredients_text": "Wasser, Zucker, Weizenmehl, Palmöl, Salz, natürliches Aroma",
         "ingredients_text_en": "Water, sugar, wheat flour, palm oil, salt, natural flavouring"}}
        """
        let result = try await product(json: json)
        #expect(result?.ingredientsText == "Wasser, Zucker, Weizenmehl, Palmöl, Salz, natürliches Aroma")
    }

    @Test func aBlankTranslationIsIgnored() async throws {
        let json = """
        {"status": 1, "product": {"code": "3017620422003",
         "ingredients_text": "Suiker, cacaomassa, hazelnoten 12%, palmolie, cacaoboter, volle melk, zout",
         "ingredients_text_en": "   "}}
        """
        let result = try await product(json: json)
        #expect(result?.ingredientsText == "Suiker, cacaomassa, hazelnoten 12%, palmolie, cacaoboter, volle melk, zout")
    }
}
