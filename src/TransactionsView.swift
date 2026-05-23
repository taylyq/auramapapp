import SwiftUI

struct TransactionsView: View {
    @EnvironmentObject var state: AppState
    @State private var showingAddTransaction = false
    @State private var newMerchant = ""
    @State private var newAmountString = ""
    @State private var selectedCategory = "Dining Out"
    @State private var searchText = ""
    
    let categories = ["Dining Out", "Utilities", "Groceries", "Entertainment", "Transport", "Health & Fitness", "Housing"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Section: Envelopes (Budgeting Goals)
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Budget Envelopes")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Spacer()
                    Text("Spent / Allocated")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Horizontal scroll of envelopes
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(state.envelopes) { env in
                            EnvelopeCard(envelope: env)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 20)
            .background(Color.auraBgDark)
            
            Divider().background(Color.white.opacity(0.08))
            
            // Middle Toolbar: Search & Add
            HStack(spacing: 12) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search merchants, categories...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.auraCardDark)
                .cornerRadius(8)
                
                Spacer()
                
                Button(action: { showingAddTransaction = true }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Transaction")
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.auraGreen)
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.auraBgDark)
            
            // Bottom Section: Transactions list
            List {
                let filtered = state.transactions.filter { tx in
                    searchText.isEmpty ||
                    tx.merchant.localizedCaseInsensitiveContains(searchText) ||
                    tx.category.localizedCaseInsensitiveContains(searchText)
                }
                
                if filtered.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 36))
                            .foregroundColor(.secondary)
                        Text("No transactions found")
                            .font(.headline)
                        Text("Try adjusting your search criteria")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(filtered) { tx in
                        TransactionRow(tx: tx)
                            .listRowBackground(Color.auraCardDark)
                            .cornerRadius(12)
                            .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.plain)
            .padding(.horizontal, 16)
            .background(Color.auraBgDark)
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddTransactionSheet(
                isPresented: $showingAddTransaction,
                merchant: $newMerchant,
                amountString: $newAmountString,
                category: $selectedCategory,
                categories: categories,
                onSubmit: {
                    if let amt = Double(newAmountString), !newMerchant.isEmpty {
                        state.addTransaction(merchant: newMerchant, amount: amt, category: selectedCategory)
                        newMerchant = ""
                        newAmountString = ""
                    }
                }
            )
        }
    }
}

// Subviews
struct EnvelopeCard: View {
    @EnvironmentObject var state: AppState
    let envelope: EnvelopeData
    @State private var editingAllocation = false
    @State private var allocationInput = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(envelope.name)
                    .font(.subheadline)
                    .fontWeight(.bold)
                Spacer()
                Circle()
                    .fill(Color(hex: envelope.colorHex))
                    .frame(width: 10, height: 10)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(String(format: "$%.2f", envelope.spent))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                HStack(spacing: 2) {
                    Text("of")
                    Text(String(format: "$%.0f", envelope.allocated))
                        .fontWeight(.semibold)
                    Text("spent")
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    let progress = envelope.allocated > 0 ? min(envelope.spent / envelope.allocated, 1.0) : 0.0
                    Capsule()
                        .fill(progress >= 1.0 ? Color.auraRed : Color(hex: envelope.colorHex))
                        .frame(width: geo.size.width * CGFloat(progress), height: 6)
                }
            }
            .frame(height: 6)
            
            // Quick adjust actions
            HStack {
                Button(action: {
                    state.updateEnvelopeAllocation(name: envelope.name, newAllocation: envelope.allocated + 50)
                }) {
                    Text("+$50")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                if envelope.spent > envelope.allocated {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.auraRed)
                        .font(.caption2)
                }
            }
        }
        .padding()
        .background(Color.auraCardDark)
        .cornerRadius(14)
        .frame(width: 160)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(envelope.spent > envelope.allocated ? Color.auraRed.opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
    }
}

struct AddTransactionSheet: View {
    @Binding var isPresented: Bool
    @Binding var merchant: String
    @Binding var amountString: String
    @Binding var category: String
    let categories: [String]
    let onSubmit: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("New Transaction")
                    .font(.headline)
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 10)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Merchant Name")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("e.g. Whole Foods, Starbucks", text: $merchant)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Amount ($)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("0.00", text: $amountString)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Category Envelope")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Picker("", selection: $category) {
                    ForEach(categories, id: \.self) { cat in
                        Text(cat).tag(cat)
                    }
                }
                .pickerStyle(.menu)
            }
            
            Button(action: {
                onSubmit()
                isPresented = false
            }) {
                Text("Save Transaction")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.auraGreen)
                    .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .disabled(merchant.isEmpty || amountString.isEmpty)
        }
        .padding(24)
        .frame(width: 320)
        .background(Color.auraCardDark)
    }
}
