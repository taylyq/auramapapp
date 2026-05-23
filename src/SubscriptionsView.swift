import SwiftUI

struct SubscriptionsView: View {
    @EnvironmentObject var state: AppState
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text("Recurring Subscriptions")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("We've detected recurring services based on your transaction patterns.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 16)
                
                // Key Metrics
                HStack(spacing: 20) {
                    let activeSubs = state.subscriptions.filter { $0.status == "Active" }
                    let totalCost = activeSubs.reduce(0.0) { $0 + $1.cost }
                    
                    SubscriptionMetricTile(
                        title: "Monthly Cost",
                        value: String(format: "$%.2f", totalCost),
                        icon: "creditcard.circle.fill",
                        color: .auraRed
                    )
                    
                    SubscriptionMetricTile(
                        title: "Active Services",
                        value: "\(activeSubs.count)",
                        icon: "checkmark.seal.fill",
                        color: .auraGreen
                    )
                    
                    SubscriptionMetricTile(
                        title: "Yearly Run Rate",
                        value: String(format: "$%.2f", totalCost * 12),
                        icon: "chart.line.uptrend.xyaxis.circle.fill",
                        color: .auraBlue
                    )
                }
                
                // Active Subscriptions
                VStack(alignment: .leading, spacing: 16) {
                    Text("Detected Subscriptions")
                        .font(.headline)
                    
                    VStack(spacing: 12) {
                        ForEach(state.subscriptions) { sub in
                            SubscriptionRowItem(sub: sub)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color.auraBgDark)
    }
}

struct SubscriptionMetricTile: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding()
        .background(Color.auraCardDark)
        .cornerRadius(12)
    }
}

struct SubscriptionRowItem: View {
    @EnvironmentObject var state: AppState
    let sub: SubscriptionData
    
    var body: some View {
        HStack(spacing: 16) {
            // Service category icon background
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(serviceColor(sub.category).opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: serviceIcon(sub.category))
                    .foregroundColor(serviceColor(sub.category))
                    .font(.system(size: 16))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(sub.name)
                        .font(.body)
                        .fontWeight(.bold)
                    
                    Text(sub.status)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(sub.status == "Active" ? .auraGreen : .auraRed)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(sub.status == "Active" ? Color.auraGreen.opacity(0.12) : Color.auraRed.opacity(0.12))
                        .cornerRadius(4)
                }
                
                Text("Next payment: \(formattedDate(sub.nextBilling)) (\(sub.billingCycle.lowercased()))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                Text(String(format: "$%.2f", sub.cost))
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Button(action: {
                    state.toggleSubscriptionStatus(id: sub.id)
                }) {
                    Text(sub.status == "Active" ? "Pause" : "Resume")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(sub.status == "Active" ? .auraRed : .auraGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(sub.status == "Active" ? Color.auraRed.opacity(0.1) : Color.auraGreen.opacity(0.1))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Color.auraCardDark)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(sub.status == "Paused" ? Color.auraRed.opacity(0.2) : Color.clear, lineWidth: 1)
        )
    }
    
    func serviceIcon(_ category: String) -> String {
        switch category.lowercased() {
        case "entertainment": return "play.tv.fill"
        case "infrastructure": return "cpu.fill"
        case "health & fitness": return "figure.run"
        case "developer tools": return "terminal.fill"
        default: return "creditcard.fill"
        }
    }
    
    func serviceColor(_ category: String) -> Color {
        switch category.lowercased() {
        case "entertainment": return .auraBlue
        case "infrastructure": return .auraPurple
        case "health & fitness": return .auraRed
        case "developer tools": return .auraGreen
        default: return .secondary
        }
    }
    
    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}
