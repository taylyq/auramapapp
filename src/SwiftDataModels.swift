import Foundation

public final class Transaction: Identifiable, Codable {
    public var id: UUID
    public var date: Date
    public var merchant: String
    public var amount: Double
    public var category: String
    public var isRecurring: Bool
    
    public init(id: UUID = UUID(), date: Date, merchant: String, amount: Double, category: String, isRecurring: Bool = false) {
        self.id = id
        self.date = date
        self.merchant = merchant
        self.amount = amount
        self.category = category
        self.isRecurring = isRecurring
    }
}

public final class BudgetEnvelope: Identifiable, Codable {
    public var id: UUID
    public var name: String
    public var allocatedAmount: Double
    public var spentAmount: Double
    public var colorHex: String
    
    public init(id: UUID = UUID(), name: String, allocatedAmount: Double, spentAmount: Double, colorHex: String) {
        self.id = id
        self.name = name
        self.allocatedAmount = allocatedAmount
        self.spentAmount = spentAmount
        self.colorHex = colorHex
    }
}

public final class SubscriptionItem: Identifiable, Codable {
    public var id: UUID
    public var name: String
    public var cost: Double
    public var billingCycle: String
    public var nextBillingDate: Date
    public var status: String
    public var category: String
    
    public init(id: UUID = UUID(), name: String, cost: Double, billingCycle: String, nextBillingDate: Date, status: String, category: String) {
        self.id = id
        self.name = name
        self.cost = cost
        self.billingCycle = billingCycle
        self.nextBillingDate = nextBillingDate
        self.status = status
        self.category = category
    }
}

public final class UserProfile: Codable {
    public var id: UUID
    public var name: String
    public var email: String
    public var financialHealthScore: Int
    public var isPremium: Bool
    
    public init(id: UUID = UUID(), name: String, email: String, financialHealthScore: Int, isPremium: Bool) {
        self.id = id
        self.name = name
        self.email = email
        self.financialHealthScore = financialHealthScore
        self.isPremium = isPremium
    }
}
