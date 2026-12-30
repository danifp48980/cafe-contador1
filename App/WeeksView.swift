import SwiftUI
import Charts

struct WeeksView: View {
    @EnvironmentObject private var model: CoffeeModel
    @State private var weeksBack = 0

    var body: some View {
        let stats = model.stats
        let reference = stats.calendar.date(byAdding: .weekOfYear, value: -weeksBack, to: Date()) ?? Date()
        let week = stats.bucket(.weekOfYear, containing: reference)
        let days = stats.days(inWeekOf: reference)

        NavigationStack {
            List {
                Section {
                    HStack {
                        Button { weeksBack += 1 } label: { Image(systemName: "chevron.left") }
                            .accessibilityLabel("Semana anterior")
                        Spacer()
                        Text(title(of: days)).font(.headline)
                        Spacer()
                        Button { weeksBack -= 1 } label: { Image(systemName: "chevron.right") }
                            .disabled(weeksBack == 0)
                            .accessibilityLabel("Semana siguiente")
                    }
                    .buttonStyle(.borderless)

                    LabeledContent("Total", value: cafes(week.count))
                    LabeledContent("Gasto", value: money(week.cents))

                    Chart(days) { day in
                        BarMark(x: .value("Día", day.start, unit: .day), y: .value("Cafés", day.count))
                            .foregroundStyle(.brown)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        }
                    }
                    .frame(height: 180)
                }

                Section("Por días") {
                    ForEach(days.filter { $0.start <= Date() }) { day in
                        NavigationLink {
                            DayDetailView(day: day.start)
                        } label: {
                            LabeledContent {
                                Text("\(cafes(day.count)) · \(money(day.cents))")
                            } label: {
                                Text(day.start.formatted(.dateTime.weekday(.wide).day()).capitalized)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Semanas")
        }
    }

    private func title(of days: [Bucket]) -> String {
        guard let first = days.first?.start, let last = days.last?.start else { return "" }
        let format = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return "\(first.formatted(format)) – \(last.formatted(format))"
    }
}

struct DayDetailView: View {
    @EnvironmentObject private var model: CoffeeModel
    let day: Date

    var body: some View {
        List {
            DayEntries(day: day, title: "Cafés")
        }
        .navigationTitle(day.formatted(.dateTime.day().month(.wide)))
        .toolbar {
            // Para apuntar un café olvidado; luego se puede ajustar la hora tocándolo.
            Button("Añadir", systemImage: "plus") {
                let calendar = model.stats.calendar
                let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
                model.add(on: min(noon, Date()))
            }
        }
    }
}
