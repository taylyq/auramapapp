import SwiftUI

struct AuraAIView: View {
    @EnvironmentObject var state: AppState
    @State private var chatText = ""
    @State private var isThinking = false
    @State private var showGlow = true
    
    var body: some View {
        HStack(spacing: 0) {
            // Main Chat Area
            VStack(spacing: 0) {
                // Header details
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Aura AI Coach")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.auraGreen)
                                .frame(width: 6, height: 6)
                            Text("Apple Intelligence Sandbox Active")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    
                    Button(action: {
                        state.loadMockData() // reset chat
                    }) {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .font(.caption)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(Color.auraBgDark)
                
                Divider().background(Color.white.opacity(0.08))
                
                // Chat Scroll
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(state.aiMessages) { msg in
                                ChatBubble(message: msg)
                                    .id(msg.id)
                            }
                            
                            if isThinking {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(LinearGradient(colors: [.auraGreen, .auraBlue, .auraPurple], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: 8, height: 8)
                                    Text("Aura is processing locally...")
                                        .font(.caption)
                                        .italic()
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.auraCardDark)
                                .cornerRadius(12)
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 20)
                    }
                    .onChange(of: state.aiMessages.count) { _ in
                        if let last = state.aiMessages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }
                .background(Color.auraBgDark)
                
                // Chat Input box with Apple Intelligence Siri Glow Border
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        TextField("Ask Aura about your budgets, subscriptions, or savings...", text: $chatText)
                            .textFieldStyle(.plain)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .background(Color.auraCardDark)
                            .cornerRadius(8)
                            .onSubmit {
                                handleSend()
                            }
                        
                        Button(action: handleSend) {
                            Image(systemName: "sparkles")
                                .foregroundColor(.white)
                                .padding(10)
                                .background(LinearGradient(
                                    colors: [.auraGreen, .auraBlue, .auraPurple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(chatText.isEmpty)
                    }
                    .padding(8)
                    .background(Color.auraBgDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                LinearGradient(
                                    colors: showGlow ? [.auraGreen, .auraBlue, .auraPurple, .auraGreen] : [.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                            .blur(radius: 0.5)
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .padding(.top, 10)
                }
                .background(Color.auraBgDark)
            }
            
            Divider().background(Color.white.opacity(0.08))
            
            // Right Panel: AI Insights & Quick Recommendations
            VStack(alignment: .leading, spacing: 20) {
                Text("AI Recommendations")
                    .font(.headline)
                    .foregroundColor(.white)
                
                // Card 1
                RecommendationCard(
                    title: "AWS Subscription Spike",
                    description: "AWS cloud charges have risen by $22.00 over the past 30 days. Recommend optimization.",
                    tag: "Actionable",
                    color: .auraAmber
                )
                
                // Card 2
                RecommendationCard(
                    title: "Double Subscription Plan",
                    description: "You have both Netflix and Spotify Family plans. Consider sharing memberships.",
                    tag: "Audit",
                    color: .auraPurple
                )
                
                // Card 3
                RecommendationCard(
                    title: "Goal Opportunity",
                    description: "Trimming Dining Out envelope by $45 this month will secure your Vacation budget.",
                    tag: "Budget Alert",
                    color: .auraGreen
                )
                
                Spacer()
                
                // Privacy Shield indicator
                HStack(spacing: 8) {
                    Image(systemName: "shield.checkered")
                        .foregroundColor(.auraGreen)
                    Text("Your financial data is processed locally. We never store or share raw bank logs.")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .background(Color.white.opacity(0.03))
                .cornerRadius(8)
            }
            .padding(24)
            .frame(width: 280)
            .background(Color.auraCardDark)
        }
        .background(Color.auraBgDark)
    }
    
    private func handleSend() {
        guard !chatText.isEmpty else { return }
        let textToSend = chatText
        chatText = ""
        isThinking = true
        showGlow = true
        
        state.sendMessage(textToSend)
        
        // Simulating thinking finish
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            isThinking = false
        }
    }
}

struct ChatBubble: View {
    let message: AIMessage
    
    var body: some View {
        HStack {
            if message.sender == .user {
                Spacer()
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.auraBlue)
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 550, alignment: .trailing)
            } else {
                HStack(alignment: .top, spacing: 10) {
                    // Glowing logo icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [.auraGreen, .auraBlue, .auraPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 28, height: 28)
                        Image(systemName: "sparkles")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(message.text)
                            .lineSpacing(4)
                            .foregroundColor(.white.opacity(0.95))
                            .font(.body)
                        
                        Text(formattedTime(message.timestamp))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.auraCardDark)
                    .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 550, alignment: .leading)
                Spacer()
            }
        }
    }
    
    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct RecommendationCard: View {
    let title: String
    let description: String
    let tag: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(tag)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(color.opacity(0.12))
                    .cornerRadius(4)
                Spacer()
            }
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineSpacing(2)
        }
        .padding()
        .background(Color.white.opacity(0.04))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}
