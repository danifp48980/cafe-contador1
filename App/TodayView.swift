import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var model: CoffeeModel
    @State private var taps = 0

    var body: some View {
        let now = Date()
        let stats = model.stats
        let today = stats.bucket(.day, containing: now)

        NavigationStack {
            List {
                if !CoffeeStore.isShared {
                    Label("El widget no puede compartir datos con la app. Reinstálala sin quitar las extensiones.",
                          systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                }

                Section {
                    VStack(spacing: 12) {
                        Button {
                            model.add()
                            taps += 1
                        } label: {
                            Image(systemName: "cup.and.saucer.fill")
                                .font(.system(size: 80))
                                .symbolEffect(.bounce, value: taps)
                                .padding(30)
                                .background(.brown.opacity(0.15), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.brown)
                        .accessibilityLabel("Sumar un café")
                        .sensoryFeedback(.success, trigger: taps)

                        Text("\(today.count)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .contentTransition(.numericText(value: Double(today.count)))
                            .animation(.snappy, value: today.count)
                        Text(today.count == 1 ? "café hoy" : "cafés hoy").foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                }

                Section("Gasto") {
                    LabeledContent("Hoy", value: money(today.cents))
                    LabeledContent("Esta semana", value: money(stats.bucket(.weekOfYear, containing: now).cents))
                    LabeledContent("Este mes", value: money(stats.bucket(.month, containing: now).cents))
                }

                DayEntries(day: now, title: "Cafés de hoy")
            }
            .navigationTitle("Hoy")
        }
    }
}

/// Lista de cafés de un día: deslizar para borrar, tocar para editar.
struct DayEntries: View {
    @EnvironmentObject private var model: CoffeeModel
    let day: Date
    let title: String

    var body: some View {
        let entries = model.stats.entries(on: day)
        Section(title) {
            if entries.isEmpty {
                Text("Ninguno todavía").foregroundStyle(.secondary)
            }
            ForEach(entries) { EntryRow(entry: $0) }
        }
    }
}

struct EntryRow: View {
    @EnvironmentObject private var model: CoffeeModel
    let entry: CoffeeEntry
    @State private var editing = false

    var body: some View {
        Button {
            editing = true
        } label: {
            LabeledContent(entry.date.formatted(date: .omitted, time: .shortened),
                           value: money(entry.priceCents))
        }
        .foregroundStyle(.primary)
        .swipeActions {
            Button("Borrar", role: .destructive) { model.delete(entry) }
        }
        .sheet(isPresented: $editing) { EditEntryView(entry: entry) }
    }
}

struct EditEntryView: View {
    @EnvironmentObject private var model: CoffeeModel
    @Environment(\.dismiss) private var dismiss
    @State var entry: CoffeeEntry

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Fecha", selection: $entry.date, in: ...Date())
                PriceField(title: "Precio", cents: $entry.priceCents)
            }
            .navigationTitle("Editar café")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        model.replace(entry)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct PriceField: View {
    let title: String
    @Binding var cents: Int

    var body: some View {
        LabeledContent(title) {
            TextField(title, value: Binding(
                get: { Double(cents) / 100 },
                set: { cents = Int((max($0, 0) * 100).rounded()) }
            ), format: .currency(code: currencyCode))
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
        }
    }
}
