import Foundation

struct CoffeeEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var date: Date
    /// Precio en céntimos, guardado en cada café para que cambiar el precio no altere el histórico.
    var priceCents: Int
}

struct CoffeeData: Codable, Equatable {
    var entries: [CoffeeEntry] = []
    var defaultPriceCents: Int = 150
}
