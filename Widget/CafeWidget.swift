import AppIntents
import SwiftUI
import WidgetKit

struct CoffeeSnapshot: TimelineEntry {
    let date: Date
    let count: Int
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> CoffeeSnapshot { CoffeeSnapshot(date: Date(), count: 2) }

    func getSnapshot(in context: Context, completion: @escaping (CoffeeSnapshot) -> Void) {
        completion(current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CoffeeSnapshot>) -> Void) {
        let now = current()
        let calendar = CoffeeStats.defaultCalendar
        // A medianoche el contador vuelve a cero sin necesidad de abrir la app.
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now.date))!
        completion(Timeline(entries: [now, CoffeeSnapshot(date: midnight, count: 0)], policy: .atEnd))
    }

    private func current() -> CoffeeSnapshot {
        let now = Date()
        let count = CoffeeStats(entries: CoffeeStore.load().entries).bucket(.day, containing: now).count
        return CoffeeSnapshot(date: now, count: count)
    }
}

/// Taza cuyo vapor sube cada vez que cambia el contador.
struct AnimatedCup: View {
    let count: Int

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { index in
                    Steam()
                        .stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                        .frame(width: 4, height: index == 1 ? 10 : 8)
                }
            }
            .opacity(count == 0 ? 0.25 : 1)
            .id(count)
            .transition(.push(from: .bottom))

            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 18))
        }
        .animation(.spring(duration: 0.6, bounce: 0.4), value: count)
    }
}

struct Steam: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                      control1: CGPoint(x: rect.minX - 1, y: rect.height * 0.65),
                      control2: CGPoint(x: rect.maxX + 1, y: rect.height * 0.35))
        return path
    }
}

struct CafeWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CoffeeSnapshot

    private var number: some View {
        Text("\(entry.count)")
            .monospacedDigit()
            .contentTransition(.numericText(value: Double(entry.count)))
            .invalidatableContent()
    }

    var body: some View {
        Button(intent: AddCoffeeIntent()) {
            switch family {
            case .accessoryCircular:
                ZStack {
                    AccessoryWidgetBackground()
                    VStack(spacing: -2) {
                        AnimatedCup(count: entry.count)
                        number.font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                }
            default:
                HStack(spacing: 10) {
                    AnimatedCup(count: entry.count)
                    VStack(alignment: .leading) {
                        number.font(.system(.title, design: .rounded).bold())
                        Text("cafés hoy").font(.caption)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Sumar un café. Hoy llevas \(entry.count)")
        .widgetURL(URL(string: "cafecontador://sumar"))
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct CafeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CafeWidget", provider: Provider()) { entry in
            CafeWidgetView(entry: entry)
        }
        .configurationDisplayName("Contador de cafés")
        .description("Toca la taza para sumar un café.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall])
    }
}
