import Foundation
import Combine

public class AppState: ObservableObject {
    public static let shared = AppState()
    
    @Published var userName: String = "Taylor"
    @Published var userEmail: String = "taylor@aura-finance.co"
    @Published var financialHealthScore: Int = 84
    @Published var isPremium: Bool = false
    
    // Rings percentage
    @Published var budgetRingProgress: Double = 0.68  // 68% of budget spent
    @Published var savingsRingProgress: Double = 0.42 // 42% towards savings goal
    @Published var investmentRingProgress: Double = 0.75 // 75% investment target hit
    
    @Published var transactions: [TransactionData] = []
    @Published var envelopes: [EnvelopeData] = []
    @Published var subscriptions: [SubscriptionData] = []
    @Published var aiMessages: [AIMessage] = []
    
    private init() {
        loadMockData()
    }
    
    public func loadMockData() {
        // Mock Transactions
        self.transactions = [
            TransactionData(merchant: "AWS Cloud Services", amount: 149.99, category: "Infrastructure", date: Date().addingTimeInterval(-3600 * 4), isRecurring: true),
            TransactionData(merchant: "Whole Foods Market", amount: 84.50, category: "Groceries", date: Date().addingTimeInterval(-3600 * 24)),
            TransactionData(merchant: "Starbucks Coffee", amount: 6.75, category: "Dining Out", date: Date().addingTimeInterval(-3600 * 36)),
            TransactionData(merchant: "Netflix Premium", amount: 22.99, category: "Entertainment", date: Date().addingTimeInterval(-3600 * 48 * 1.5), isRecurring: true),
            TransactionData(merchant: "Pacific Gas & Electric", amount: 112.40, category: "Utilities", date: Date().addingTimeInterval(-3600 * 72), isRecurring: true),
            TransactionData(merchant: "Sweetgreen", amount: 18.25, category: "Dining Out", date: Date().addingTimeInterval(-3600 * 96)),
            TransactionData(merchant: "Equinox Gym", amount: 250.00, category: "Health & Fitness", date: Date().addingTimeInterval(-3600 * 120), isRecurring: true),
            TransactionData(merchant: "Uber Ride", amount: 32.10, category: "Transport", date: Date().addingTimeInterval(-3600 * 144)),
            TransactionData(merchant: "App Store Purchase", amount: 4.99, category: "Entertainment", date: Date().addingTimeInterval(-3600 * 168)),
            TransactionData(merchant: "Landlord Rent", amount: 2450.00, category: "Housing", date: Date().addingTimeInterval(-3600 * 240), isRecurring: true)
        ]
        
        // Mock Budgets Envelopes
        self.envelopes = [
            EnvelopeData(name: "Dining Out", allocated: 300.0, spent: 185.50, colorHex: "FF9500"),
            EnvelopeData(name: "Utilities", allocated: 200.0, spent: 112.40, colorHex: "5AC8FA"),
            EnvelopeData(name: "Groceries", allocated: 500.0, spent: 342.10, colorHex: "4CD964"),
            EnvelopeData(name: "Entertainment", allocated: 150.0, spent: 87.98, colorHex: "AF52DE"),
            EnvelopeData(name: "Transport", allocated: 250.0, spent: 120.40, colorHex: "FF2D55")
        ]
        
        // Mock Subscriptions
        self.subscriptions = [
            SubscriptionData(name: "Netflix Premium", cost: 22.99, billingCycle: "Monthly", nextBilling: Date().addingTimeInterval(3600 * 24 * 12), status: "Active", category: "Entertainment"),
            SubscriptionData(name: "AWS Cloud Services", cost: 149.99, billingCycle: "Monthly", nextBilling: Date().addingTimeInterval(3600 * 24 * 3), status: "Active", category: "Infrastructure"),
            SubscriptionData(name: "Equinox Gym", cost: 250.00, billingCycle: "Monthly", nextBilling: Date().addingTimeInterval(3600 * 24 * 15), status: "Active", category: "Health & Fitness"),
            SubscriptionData(name: "Spotify Family", cost: 16.99, billingCycle: "Monthly", nextBilling: Date().addingTimeInterval(3600 * 24 * 18), status: "Active", category: "Entertainment"),
            SubscriptionData(name: "Github Copilot", cost: 10.00, billingCycle: "Monthly", nextBilling: Date().addingTimeInterval(3600 * 24 * 22), status: "Active", category: "Developer Tools")
        ]
        
        // AI Messages
        self.aiMessages = [
            AIMessage(sender: .ai, text: "Welcome to Aura, \(self.userName). I've analyzed your cash flows and transaction histories. You're in strong shape, but I detected a few opportunities to optimize your subscriptions and hit your vacation savings goal 3 weeks early."),
            AIMessage(sender: .ai, text: "For instance: You are spending $149.99/mo on AWS Cloud Services, which has increased by 15% from last month. I also noticed you have duplicate streaming plans. Let me know if you'd like to audit these!")
        ]
        
        recalculateRings()
    }
    
    public func recalculateRings() {
        let totalAllocated = envelopes.reduce(0.0) { $0 + $1.allocated }
        let totalSpent = envelopes.reduce(0.0) { $0 + $1.spent }
        budgetRingProgress = totalAllocated > 0 ? min(totalSpent / totalAllocated, 1.0) : 0.0
        
        // Recalculate health score
        let savingsRate = 1.0 - (totalSpent / 5000.0) // Assume 5000 income
        savingsRingProgress = max(min(savingsRate, 1.0), 0.0)
        
        let activeSubsCount = subscriptions.filter { $0.status == "Active" }.count
        let subScoreDeduction = max(0, activeSubsCount - 3) * 3
        
        financialHealthScore = Int(85 + (savingsRate * 15) - Double(subScoreDeduction))
        financialHealthScore = max(10, min(financialHealthScore, 100))
    }
    
    public func addTransaction(merchant: String, amount: Double, category: String) {
        let newTx = TransactionData(merchant: merchant, amount: amount, category: category, date: Date())
        transactions.insert(newTx, at: 0)
        
        // Update envelope if matching
        if let idx = envelopes.firstIndex(where: { $0.name.lowercased() == category.lowercased() }) {
            envelopes[idx].spent += amount
        }
        
        recalculateRings()
    }
    
    public func updateEnvelopeAllocation(name: String, newAllocation: Double) {
        if let idx = envelopes.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) {
            envelopes[idx].allocated = newAllocation
        }
        recalculateRings()
    }
    
    public func toggleSubscriptionStatus(id: UUID) {
        if let idx = subscriptions.firstIndex(where: { $0.id == id }) {
            let currentStatus = subscriptions[idx].status
            subscriptions[idx].status = currentStatus == "Active" ? "Paused" : "Active"
            
            // Log it in AI Coach
            let actionText = subscriptions[idx].status == "Paused" ? "paused" : "resumed"
            aiMessages.append(AIMessage(sender: .user, text: "Please \(actionText) my \(subscriptions[idx].name) subscription."))
            aiMessages.append(AIMessage(sender: .ai, text: "I've \(actionText) the recurring \(subscriptions[idx].name) charge of $\(String(format: "%.2f", subscriptions[idx].cost)) for you. This will save you $\(String(format: "%.2f", subscriptions[idx].cost)) on your next billing cycle!"))
        }
        recalculateRings()
    }
    
    public func simulateAISuggestion(text: String) {
        aiMessages.append(AIMessage(sender: .ai, text: text))
    }
    
    public func sendMessage(_ text: String) {
        aiMessages.append(AIMessage(sender: .user, text: text))
        
        // Custom simple trigger response
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let response: String
            let lower = text.lowercased()
            if lower.contains("aws") || lower.contains("infrastructure") {
                response = "Your AWS instances are running at 22% average utilization. By setting up auto-stopping rules for staging environments, we can reduce this bill from $149.99/mo to $85.00/mo."
            } else if lower.contains("subscription") || lower.contains("netflix") || lower.contains("spotify") {
                response = "I detected 5 active subscriptions costing you $449.97/mo. Canceling Github Copilot and Netflix (or downgrading to Standard) could save you $300/year."
            } else if lower.contains("budget") || lower.contains("envelope") {
                response = "You have spent 68% of your total budget. Your Dining Out envelope is currently at $185.50 / $300.00. I recommend pacing your restaurant visits to once a week for the rest of the month."
            } else {
                response = "Based on your Aura health profile, maintaining a 42% savings rate puts you on target to reach your primary 'Vacation' goal by August. Let me know if you'd like to adjust your envelope distributions!"
            }
            self.aiMessages.append(AIMessage(sender: .ai, text: response))
        }
    }
}

public struct TransactionData: Identifiable {
    public let id = UUID()
    public let merchant: String
    public let amount: Double
    public let category: String
    public let date: Date
    public let isRecurring: Bool
    
    init(merchant: String, amount: Double, category: String, date: Date, isRecurring: Bool = false) {
        self.merchant = merchant
        self.amount = amount
        self.category = category
        self.date = date
        self.isRecurring = isRecurring
    }
}

public struct EnvelopeData: Identifiable {
    public let id = UUID()
    public let name: String
    public var allocated: Double
    public var spent: Double
    public let colorHex: String
    
    init(name: String, allocated: Double, spent: Double, colorHex: String) {
        self.name = name
        self.allocated = allocated
        self.spent = spent
        self.colorHex = colorHex
    }
}

public struct SubscriptionData: Identifiable {
    public let id = UUID()
    public let name: String
    public let cost: Double
    public let billingCycle: String
    public let nextBilling: Date
    public var status: String
    public let category: String
    
    init(name: String, cost: Double, billingCycle: String, nextBilling: Date, status: String, category: String) {
        self.name = name
        self.cost = cost
        self.billingCycle = billingCycle
        self.nextBilling = nextBilling
        self.status = status
        self.category = category
    }
}

public enum MessageSender {
    case user
    case ai
}

public struct AIMessage: Identifiable {
    public let id = UUID()
    public let sender: MessageSender
    public let text: String
    public let timestamp = Date()
}
