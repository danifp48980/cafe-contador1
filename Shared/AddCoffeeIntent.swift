import AppIntents
import WidgetKit

/// La acción que ejecuta el botón del widget (también aparece en la app Atajos).
// LiveActivityIntent hace que iOS ejecute la acción en el proceso de la app (sin abrirla),
// en lugar de en el del widget.
struct AddCoffeeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Sumar un café"
    static var description = IntentDescription("Añade un café al contador de hoy.")

    func perform() async throws -> some IntentResult {
        try CoffeeStore.update { data in
            data.entries.append(CoffeeEntry(date: Date(), priceCents: data.defaultPriceCents))
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
