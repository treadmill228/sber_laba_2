import Foundation


struct Product: Decodable {
    let id: Int
    let title: String
    let price: Double
}

struct ProductsResponse: Decodable {
    let products: [Product]
}
