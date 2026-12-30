import SwiftUI
import WidgetKit

@MainActor
final class CoffeeModel: ObservableObject {
    @Published private(set) var data = CoffeeStore.load()
    @Published var saveFailed = false

    var stats: CoffeeStats { CoffeeStats(entries: data.entries) }

    func reload() { data = CoffeeStore.load() }

    func add(on date: Date = Date()) {
        save { $0.entries.append(CoffeeEntry(date: date, priceCents: $0.defaultPriceCents)) }
    }

    func delete(_ entry: CoffeeEntry) {
        save { $0.entries.removeAll { $0.id == entry.id } }
    }

    func replace(_ entry: CoffeeEntry) {
        save { data in
            if let index = data.entries.firstIndex(where: { $0.id == entry.id }) { data.entries[index] = entry }
        }
    }

    func setDefaultPrice(cents: Int) {
        save { $0.defaultPriceCents = cents }
    }

    private func save(_ change: (inout CoffeeData) -> Void) {
        do {
            data = try CoffeeStore.update(change)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            saveFailed = true
        }
    }
}

var currencyCode: String { Locale.current.currency?.identifier ?? "EUR" }

func money(_ cents: Int) -> String {
    (Double(cents) / 100).formatted(.currency(code: currencyCode))
}

func cafes(_ count: Int) -> String {
    count == 1 ? "1 café" : "\(count) cafés"
}
