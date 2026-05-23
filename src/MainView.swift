import SwiftUI

struct MainView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedTab: Tab = .dashboard
    @State private var showPaywall = false
    
    enum Tab: Hashable {
        case dashboard
        case transactions
        case aiCoach
        case subscriptions
    }
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(selection: $selectedTab) {
                Section("Taylor's Aura") {
                    NavigationLink(value: Tab.dashboard) {
                        Label("Dashboard", systemImage: "chart.pie.fill")
                    }
                    NavigationLink(value: Tab.transactions) {
                        Label("Envelopes & Budget", systemImage: "envelope.fill")
                    }
                    NavigationLink(value: Tab.aiCoach) {
                        Label("Aura AI Coach", systemImage: "sparkles")
                            .foregroundStyle(LinearGradient(
                                colors: [.auraGreen, .auraBlue, .auraPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                    }
                    NavigationLink(value: Tab.subscriptions) {
                        Label("Subscriptions", systemImage: "arrow.3.arrow.trianglepath")
                    }
                }
                
                Section("Membership") {
                    Button(action: { showPaywall = true }) {
                        HStack {
                            Label(state.isPremium ? "Premium Active" : "Upgrade to Premium", systemImage: "crown.fill")
                                .foregroundColor(state.isPremium ? .auraGreen : .auraAmber)
                            Spacer()
                            if state.isPremium {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.auraGreen)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 220, ideal: 240, max: 300)
        } detail: {
            // Detail View based on selection
            switch selectedTab {
            case .dashboard:
                DashboardView()
            case .transactions:
                TransactionsView()
            case .aiCoach:
                AuraAIView()
            case .subscriptions:
                SubscriptionsView()
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .environmentObject(state)
        }
    }
}
