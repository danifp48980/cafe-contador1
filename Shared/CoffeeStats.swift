import Foundation

/// Un periodo (día, semana, mes u hora) con sus cafés y su gasto.
struct Bucket: Identifiable, Equatable {
    var start: Date
    var count: Int
    var cents: Int
    var id: Date { start }
    var euros: Double { Double(cents) / 100 }
}

struct CoffeeStats {
    let entries: [CoffeeEntry]
    let calendar: Calendar

    init(entries: [CoffeeEntry], calendar: Calendar = CoffeeStats.defaultCalendar) {
        self.entries = entries
        self.calendar = calendar
    }

    /// Las semanas empiezan en lunes.
    static var defaultCalendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    func start(of unit: Calendar.Component, for date: Date) -> Date {
        calendar.dateInterval(of: unit, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    func bucket(_ unit: Calendar.Component, containing date: Date) -> Bucket {
        let begin = start(of: unit, for: date)
        let matching = entries.filter { start(of: unit, for: $0.date) == begin }
        return Bucket(start: begin, count: matching.count, cents: matching.reduce(0) { $0 + $1.priceCents })
    }

    /// Los 7 días de la semana que contiene `date`, incluidos los que están a cero.
    func days(inWeekOf date: Date) -> [Bucket] {
        let monday = start(of: .weekOfYear, for: date)
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: monday).map { bucket(.day, containing: $0) }
        }
    }

    /// Los últimos `n` periodos hasta `now`, del más antiguo al más reciente.
    func last(_ n: Int, _ unit: Calendar.Component, until now: Date) -> [Bucket] {
        let current = start(of: unit, for: now)
        return (0..<n).reversed().compactMap { back in
            calendar.date(byAdding: unit, value: -back, to: current).map { bucket(unit, containing: $0) }
        }
    }

    func entries(on day: Date) -> [CoffeeEntry] {
        entries.filter { calendar.isDate($0.date, inSameDayAs: day) }.sorted { $0.date > $1.date }
    }

    /// Cafés por hora del día (0...23).
    var byHour: [Int] {
        var hours = Array(repeating: 0, count: 24)
        for entry in entries { hours[calendar.component(.hour, from: entry.date)] += 1 }
        return hours
    }

    /// Media diaria desde el primer café registrado, contando los días sin café.
    func dailyAverage(until now: Date) -> Double {
        guard let first = entries.map(\.date).min() else { return 0 }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: first),
                                           to: calendar.startOfDay(for: now)).day ?? 0
        return Double(entries.count) / Double(max(days, 0) + 1)
    }

    /// El día con más cafés; en caso de empate, el más reciente.
    var recordDay: Bucket? {
        Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
            .map { day, list in Bucket(start: day, count: list.count, cents: list.reduce(0) { $0 + $1.priceCents }) }
            .max { ($0.count, $0.start) < ($1.count, $1.start) }
    }

    var totalCents: Int { entries.reduce(0) { $0 + $1.priceCents } }
}
