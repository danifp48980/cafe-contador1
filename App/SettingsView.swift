import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: CoffeeModel
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PriceField(title: "Precio por café", cents: Binding(
                        get: { model.data.defaultPriceCents },
                        set: { model.setDefaultPrice(cents: $0) }
                    ))
                    .focused($focused)
                } footer: {
                    Text("Se aplica a los próximos cafés. Si uno cuesta distinto, tócalo en la lista y cambia su precio.")
                }

                Section("Widget de la pantalla de bloqueo") {
                    Text("Mantén pulsada la pantalla de bloqueo, toca Personalizar, elige la pantalla de bloqueo, toca la zona de widgets y añade «Cafés».")
                }
            }
            .navigationTitle("Precio")
            .safeAreaInset(edge: .bottom) {
                Text("Versión 1.1").font(.footnote).foregroundStyle(.secondary).padding(.bottom, 8)
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { focused = false }
                }
            }
        }
    }
}
