import Foundation

/// Looks up products via the Open Food Facts API.
nonisolated struct OpenFoodFactsService: ProductLookup {
    private static let fields = [
        "code", "product_name", "brands", "image_front_url",
        "ingredients_text", "ingredients_text_en", "ingredients_text_de", "ingredients_text_fr",
        "ingredients_text_it", "ingredients_text_es", "allergens_tags", "traces_tags", "states_tags"
    ].joined(separator: ",")

    private let session: URLSession
    private let userAgent: String
    private let baseURL: URL
    private let timeout: TimeInterval

    init(
        userAgent: String,
        session: URLSession = .shared,
        baseURL: URL = URL(string: "https://world.openfoodfacts.org")!,
        timeout: TimeInterval = 10
    ) {
        self.userAgent = userAgent
        self.session = session
        self.baseURL = baseURL
        self.timeout = timeout
    }

    func product(forBarcode barcode: String) async throws -> Product? {
        let request = try makeRequest(barcode: barcode)
        let (data, response) = try await send(request)

        guard let http = response as? HTTPURLResponse else {
            throw ProductLookupError.invalidResponse
        }
        switch http.statusCode {
        case 200:
            return try decodeProduct(from: data, requestedBarcode: barcode)
        case 404:
            return nil
        case 429:
            throw ProductLookupError.rateLimited
        case 500 ... 599:
            throw ProductLookupError.serverError(statusCode: http.statusCode)
        default:
            throw ProductLookupError.invalidResponse
        }
    }

    // MARK: - Request

    private func makeRequest(barcode: String) throws -> URLRequest {
        guard Barcode.isValid(barcode) else {
            throw ProductLookupError.invalidBarcode
        }
        var components = URLComponents(
            url: baseURL.appending(path: "api/v2/product/\(barcode).json"),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = [URLQueryItem(name: "fields", value: Self.fields)]
        guard let url = components?.url else {
            throw ProductLookupError.invalidBarcode
        }

        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    private func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch let error as URLError {
            switch error.code {
            case .cancelled:
                throw CancellationError()
            case .timedOut:
                throw ProductLookupError.timedOut
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                throw ProductLookupError.offline
            default:
                throw ProductLookupError.invalidResponse
            }
        }
    }

    // MARK: - Decoding

    private func decodeProduct(from data: Data, requestedBarcode: String) throws -> Product? {
        let payload: Payload
        do {
            payload = try JSONDecoder().decode(Payload.self, from: data)
        } catch {
            throw ProductLookupError.invalidResponse
        }
        guard payload.status == 1, let dto = payload.product else {
            return nil
        }
        return Product(
            barcode: dto.code ?? requestedBarcode,
            name: dto.productName.cleaned,
            brand: dto.brands.cleaned,
            imageURL: dto.imageFrontURL.cleaned.flatMap(URL.init(string:)),
            ingredientsText: IngredientTextSelection.choose(
                printed: dto.ingredientsText.cleaned,
                translations: [
                    dto.ingredientsTextEnglish, dto.ingredientsTextGerman, dto.ingredientsTextFrench,
                    dto.ingredientsTextItalian, dto.ingredientsTextSpanish
                ].map(\.cleaned)
            ),
            allergenTags: dto.allergensTags,
            traceTags: dto.tracesTags ?? [],
            isIngredientsListComplete: dto.statesTags?.contains("en:ingredients-completed") ?? false
        )
    }
}

/// Top-level Open Food Facts response.
private nonisolated struct Payload: Decodable {
    let status: Int?
    let product: ProductDTO?
}

/// Product fields requested from Open Food Facts.
private nonisolated struct ProductDTO: Decodable {
    let code: String?
    let productName: String?
    let brands: String?
    let imageFrontURL: String?
    let ingredientsText: String?
    let ingredientsTextEnglish: String?
    let ingredientsTextGerman: String?
    let ingredientsTextFrench: String?
    let ingredientsTextItalian: String?
    let ingredientsTextSpanish: String?
    let allergensTags: [String]?
    let tracesTags: [String]?
    let statesTags: [String]?

    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case brands
        case imageFrontURL = "image_front_url"
        case ingredientsText = "ingredients_text"
        case ingredientsTextEnglish = "ingredients_text_en"
        case ingredientsTextGerman = "ingredients_text_de"
        case ingredientsTextFrench = "ingredients_text_fr"
        case ingredientsTextItalian = "ingredients_text_it"
        case ingredientsTextSpanish = "ingredients_text_es"
        case allergensTags = "allergens_tags"
        case tracesTags = "traces_tags"
        case statesTags = "states_tags"
    }
}

private nonisolated extension String? {
    /// Trimmed value, or `nil` if missing or blank.
    var cleaned: String? {
        guard let trimmed = self?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
