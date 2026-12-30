import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject private var model: CoffeeModel

    var body: some View {
        let stats = model.stats
        let now = Date()
        let weeks = stats.last(8, .weekOfYear, until: now)
        let months = stats.last(6, .month, until: now)

        NavigationStack {
            List {
                if stats.entries.isEmpty {
                    ContentUnavailableView("Sin datos todavía", systemImage: "cup.and.saucer",
                                           description: Text("Apunta tu primer café para ver estadísticas."))
                } else {
                    Section("Resumen") {
                        LabeledContent("Cafés en total", value: "\(stats.entries.count)")
                        LabeledContent("Gasto total", value: money(stats.totalCents))
                        LabeledContent("Media al día",
                                       value: stats.dailyAverage(until: now).formatted(.number.precision(.fractionLength(1))))
                        if let record = stats.recordDay {
                            LabeledContent("Récord",
                                           value: "\(cafes(record.count)) (\(record.start.formatted(.dateTime.day().month())))")
                        }
                    }

                    Section("Cafés por semana (8 últimas)") {
                        Chart(weeks) { week in
                            BarMark(x: .value("Semana", week.start, unit: .weekOfYear), y: .value("Cafés", week.count))
                                .foregroundStyle(.brown)
                        }
                        .frame(height: 180)
                    }

                    Section("Gasto semanal") {
                        Chart(weeks) { week in
                            LineMark(x: .value("Semana", week.start, unit: .weekOfYear), y: .value("Gasto", week.euros))
                                .foregroundStyle(.brown)
                            PointMark(x: .value("Semana", week.start, unit: .weekOfYear), y: .value("Gasto", week.euros))
                                .foregroundStyle(.brown)
                        }
                        .chartYAxis { AxisMarks(format: .currency(code: currencyCode)) }
                        .frame(height: 180)
                    }

                    Section("Gasto mensual") {
                        Chart(months) { month in
                            BarMark(x: .value("Mes", month.start, unit: .month), y: .value("Gasto", month.euros))
                                .foregroundStyle(.brown)
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .month)) { _ in
                                AxisValueLabel(format: .dateTime.month(.abbreviated), centered: true)
                            }
                        }
                        .chartYAxis { AxisMarks(format: .currency(code: currencyCode)) }
                        .frame(height: 180)

                        ForEach(months.reversed().filter { $0.count > 0 }) { month in
                            LabeledContent(month.start.formatted(.dateTime.month(.wide).year()).capitalized,
                                           value: "\(cafes(month.count)) · \(money(month.cents))")
                        }
                    }

                    Section("¿A qué hora tomas café?") {
                        Chart(Array(stats.byHour.enumerated()), id: \.offset) { item in
                            BarMark(x: .value("Hora", item.offset), y: .value("Cafés", item.element), width: 8)
                                .foregroundStyle(.brown)
                        }
                        .chartXScale(domain: -1...24)
                        .chartXAxis { AxisMarks(values: [0, 6, 12, 18, 23]) }
                        .frame(height: 160)
                    }
                }
            }
            .navigationTitle("Estadísticas")
        }
    }
}
