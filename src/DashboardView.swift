import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var state: AppState
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header Row
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome Back, \(state.userName)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                        Text(currentDateString)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    
                    if state.isPremium {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.auraGreen)
                            Text("PRO MEMBER")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.auraGreen)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.auraGreen.opacity(0.1))
                        .cornerRadius(8)
                    } else {
                        Button(action: {
                            // Can trigger paywall from AppState
                            NotificationCenter.default.post(name: NSNotification.Name("ShowPaywall"), object: nil)
                        }) {
                            Text("Upgrade to Pro")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(LinearGradient(
                                    colors: [.auraGreen, .auraBlue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 16)
                
                // Ring and Key Metrics Grid
                HStack(spacing: 24) {
                    // Left Card: Financial Health Score concentric rings
                    VStack(alignment: .center, spacing: 16) {
                        Text("Financial Health")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        ConcentricRingsView(
                            score: state.financialHealthScore,
                            ring1: state.budgetRingProgress,
                            ring2: state.savingsRingProgress,
                            ring3: state.investmentRingProgress
                        )
                        .padding(.vertical, 10)
                        
                        // Ring Legends
                        HStack(spacing: 12) {
                            LegendItem(name: "Budget", color: .auraRed, percent: Int(state.budgetRingProgress * 100))
                            LegendItem(name: "Savings", color: .auraGreen, percent: Int(state.savingsRingProgress * 100))
                            LegendItem(name: "Invest", color: .auraBlue, percent: Int(state.investmentRingProgress * 100))
                        }
                    }
                    .padding()
                    .background(Color.auraCardDark)
                    .cornerRadius(16)
                    .frame(width: 320)
                    
                    // Right Grid: Statistics
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            MetricCard(title: "Net Worth", value: "$48,250.00", delta: "+4.2%", isPositive: true)
                            MetricCard(title: "Monthly Budget", value: String(format: "$%.2f", state.envelopes.reduce(0.0) { $0 + $1.allocated }), delta: "Allocated", isPositive: nil)
                        }
                        HStack(spacing: 16) {
                            MetricCard(title: "Spent (Month)", value: String(format: "$%.2f", state.envelopes.reduce(0.0) { $0 + $1.spent }), delta: "Current", isPositive: false)
                            MetricCard(title: "Aura Score", value: "\(state.financialHealthScore)/100", delta: "Excellent", isPositive: true)
                        }
                    }
                }
                
                // AI Coach Insight Panel
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("Aura AI Coach Insight", systemImage: "sparkles")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        Text("On-Device Processing")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    if let lastAiMsg = state.aiMessages.last(where: { $0.sender == .ai }) {
                        Text(lastAiMsg.text)
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundColor(.white.opacity(0.9))
                    } else {
                        Text("Analyzing spending patterns... Setup categories to unlock deeper edge AI coaching.")
                            .foregroundColor(.secondary)
                    }
                    
                    Divider().background(Color.white.opacity(0.1))
                    
                    HStack {
                        Text("Skipping two Starbucks orders this week will boost your Health Score +1.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Details")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.auraGreen)
                    }
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.auraCardDark, Color(red: 0.15, green: 0.15, blue: 0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(LinearGradient(
                            colors: [.auraGreen.opacity(0.5), .clear, .auraBlue.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ), lineWidth: 1.5)
                )
                .cornerRadius(16)
                
                // Recent Transactions List
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recent Transactions")
                        .font(.headline)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(state.transactions.prefix(4))) { tx in
                            TransactionRow(tx: tx)
                            if tx.id != state.transactions.prefix(4).last?.id {
                                Divider().background(Color.white.opacity(0.05))
                            }
                        }
                    }
                    .background(Color.auraCardDark)
                    .cornerRadius(16)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color.auraBgDark)
    }
    
    private var currentDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: Date())
    }
}

// Subviews for Dashboard
struct ConcentricRingsView: View {
    let score: Int
    let ring1: Double
    let ring2: Double
    let ring3: Double
    
    var body: some View {
        ZStack {
            // Ring 1 (Outer - Budget Spent)
            Circle()
                .stroke(Color.auraRed.opacity(0.12), lineWidth: 14)
                .frame(width: 170, height: 170)
            Circle()
                .trim(from: 0, to: CGFloat(ring1))
                .stroke(
                    LinearGradient(colors: [.auraRed, .auraAmber], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .frame(width: 170, height: 170)
                .rotationEffect(.degrees(-90))
                .shadow(color: .auraRed.opacity(0.2), radius: 3, x: 0, y: 1)
            
            // Ring 2 (Middle - Savings Goal)
            Circle()
                .stroke(Color.auraGreen.opacity(0.12), lineWidth: 14)
                .frame(width: 132, height: 132)
            Circle()
                .trim(from: 0, to: CGFloat(ring2))
                .stroke(
                    LinearGradient(colors: [.auraGreen, .auraTeal], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .frame(width: 132, height: 132)
                .rotationEffect(.degrees(-90))
                .shadow(color: .auraGreen.opacity(0.2), radius: 3, x: 0, y: 1)
            
            // Ring 3 (Inner - Investments)
            Circle()
                .stroke(Color.auraBlue.opacity(0.12), lineWidth: 14)
                .frame(width: 94, height: 94)
            Circle()
                .trim(from: 0, to: CGFloat(ring3))
                .stroke(
                    LinearGradient(colors: [.auraBlue, .auraPurple], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .frame(width: 94, height: 94)
                .rotationEffect(.degrees(-90))
                .shadow(color: .auraBlue.opacity(0.2), radius: 3, x: 0, y: 1)
            
            // Score Label
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Health")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
            }
        }
    }
}

struct LegendItem: View {
    let name: String
    let color: Color
    let percent: Int
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text("\(percent)%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let delta: String
    let isPositive: Bool?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            HStack(alignment: .firstTextBaseline) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                
                if let positive = isPositive {
                    Text(delta)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(positive ? .auraGreen : .auraRed)
                } else {
                    Text(delta)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.auraCardDark)
        .cornerRadius(16)
        .frame(maxWidth: .infinity)
    }
}

struct TransactionRow: View {
    let tx: TransactionData
    
    var body: some View {
        HStack(spacing: 12) {
            // Category Icon background
            ZStack {
                Circle()
                    .fill(categoryColor(tx.category).opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: categoryIcon(tx.category))
                    .foregroundColor(categoryColor(tx.category))
                    .font(.system(size: 14))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(tx.merchant)
                    .font(.body)
                    .fontWeight(.medium)
                Text(tx.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "-$%.2f", tx.amount))
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Text(relativeDateString(tx.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    func categoryIcon(_ category: String) -> String {
        switch category.lowercased() {
        case "groceries": return "cart.fill"
        case "dining out": return "fork.knife"
        case "infrastructure", "developer tools": return "cpu.fill"
        case "entertainment": return "tv.fill"
        case "utilities": return "bolt.fill"
        case "health & fitness": return "heart.fill"
        case "transport": return "car.fill"
        case "housing": return "house.fill"
        default: return "creditcard.fill"
        }
    }
    
    func categoryColor(_ category: String) -> Color {
        switch category.lowercased() {
        case "groceries": return .auraGreen
        case "dining out": return .auraAmber
        case "infrastructure", "developer tools": return .auraPurple
        case "entertainment": return .auraBlue
        case "utilities": return .auraTeal
        case "health & fitness": return .auraRed
        case "transport": return .auraAmber
        case "housing": return .auraGreen
        default: return .secondary
        }
    }
    
    func relativeDateString(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
