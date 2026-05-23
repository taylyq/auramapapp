import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedTier = 1 // 0: manual, 1: Premium, 2: Pro
    @State private var isPurchasing = false
    @State private var purchaseCompleted = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Close Button header
            HStack {
                Spacer()
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 16)
            .padding(.horizontal, 16)
            
            ScrollView {
                VStack(spacing: 20) {
                    // Logo + Title
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [.auraGreen, .auraBlue, .auraPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 60, height: 60)
                            .blur(radius: 8)
                        
                        Circle()
                            .fill(LinearGradient(
                                colors: [.auraGreen, .auraBlue, .auraPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "crown.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 6) {
                        Text("Unlock Aura Intelligence")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                        
                        Text("Upgrade to premium to access Plaid automation and our local Edge AI coach.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    
                    // Features list
                    VStack(alignment: .leading, spacing: 12) {
                        PaywallFeatureRow(icon: "bolt.fill", title: "Instant Bank Sync", desc: "Securely link credit cards and wallets in 1-click via Plaid.")
                        PaywallFeatureRow(icon: "sparkles", title: "Local Edge-AI Coach", desc: "Privacy-first, offline financial suggestions powered by Aura AI.")
                        PaywallFeatureRow(icon: "envelope.badge.shield", title: "Unlimited Envelope Budgets", desc: "Create unlimited categorizations and envelope spending goals.")
                        PaywallFeatureRow(icon: "icloud.and.arrow.down.fill", title: "iCloud Syncing (SwiftData)", desc: "Synchronize logs instantly across Mac, iPhone, and iPad.")
                    }
                    .padding()
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    
                    // Subscription Tiers selector
                    VStack(spacing: 12) {
                        SubscriptionTierCard(
                            index: 1,
                            title: "Aura Premium",
                            price: "$9.99 / Month",
                            description: "Automated Plaid sync & unlimited envelopes.",
                            isSelected: selectedTier == 1,
                            onSelect: { selectedTier = 1 }
                        )
                        
                        SubscriptionTierCard(
                            index: 2,
                            title: "Aura Pro AI (Recommended)",
                            price: "$19.99 / Month",
                            description: "All premium features + Apple Intelligence AI Coach.",
                            isSelected: selectedTier == 2,
                            onSelect: { selectedTier = 2 }
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Purchase Button
                    VStack(spacing: 12) {
                        if purchaseCompleted {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.auraGreen)
                                Text("Upgrade Successful!")
                                    .fontWeight(.bold)
                                    .foregroundColor(.auraGreen)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.auraGreen.opacity(0.12))
                            .cornerRadius(12)
                        } else {
                            Button(action: handlePurchase) {
                                ZStack {
                                    if isPurchasing {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Subscribe Now")
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(
                                    colors: [.auraGreen, .auraBlue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                            .disabled(isPurchasing)
                        }
                        
                        Text("Restore Purchases  •  Terms of Service  •  Privacy Policy")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                .padding(.bottom, 24)
            }
        }
        .frame(width: 420, height: 600)
        .background(Color.auraBgDark)
    }
    
    private func handlePurchase() {
        isPurchasing = true
        
        // Simulating Apple App Store purchase spinner
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            isPurchasing = false
            purchaseCompleted = true
            state.isPremium = true
            
            // Unlocked logs saved in keychain
            _ = KeychainHelper.shared.saveString("pro_membership_active", service: "co.aura-finance.aura", account: state.userEmail)
            
            // AI registers purchase
            state.simulateAISuggestion(text: "Aura Pro AI has successfully activated. I'm currently modeling your historical balances to build your optimized vacation budget plan.")
            
            // Close after brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

struct PaywallFeatureRow: View {
    let icon: String
    let title: String
    let desc: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.auraGreen)
                .font(.system(size: 16))
                .frame(width: 20)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(nil)
            }
        }
    }
}

struct SubscriptionTierCard: View {
    let index: Int
    let title: String
    let price: String
    let description: String
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                // Radio button
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.auraGreen : Color.secondary, lineWidth: 2)
                        .frame(width: 18, height: 18)
                    
                    if isSelected {
                        Circle()
                            .fill(Color.auraGreen)
                            .frame(width: 10, height: 10)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        if index == 2 {
                            Text("POPULAR")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.auraGreen)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.auraGreen.opacity(0.12))
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(description)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(price)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding()
            .background(isSelected ? Color.white.opacity(0.06) : Color.white.opacity(0.02))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.auraGreen.opacity(0.5) : Color.white.opacity(0.05), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
