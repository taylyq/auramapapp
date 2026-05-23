const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 5050;

app.use(cors());
app.use(express.json());

// Mock database
let mockTransactions = [
  { id: "1", merchant: "AWS Cloud Services", amount: 149.99, category: "Infrastructure", date: new Date(), isRecurring: true },
  { id: "2", merchant: "Whole Foods Market", amount: 84.50, category: "Groceries", date: new Date() },
  { id: "3", merchant: "Starbucks Coffee", amount: 6.75, category: "Dining Out", date: new Date() }
];

app.get('/api/health', (req, res) => {
  res.json({ status: "healthy", service: "Aura Backend Sync Engine" });
});

app.get('/api/sync', (req, res) => {
  res.json({
    status: "success",
    message: "Synced 3 transactions from Plaid successfully",
    timestamp: new Date(),
    transactions: mockTransactions
  });
});

app.post('/api/coach', (req, res) => {
  const { query, userName } = req.body;
  const q = (query || "").toLowerCase();
  
  let reply = `Hello ${userName || 'User'}, I'm Aura, your local AI coach. I'm analyzing your spending patterns.`;
  
  if (q.includes("aws") || q.includes("infrastructure")) {
    reply = "I've inspected your cloud infrastructure bills. AWS utilization is averaging only 22%. By implementing auto-shutdown schedules for your staging environments, we can reduce this bill from $149.99/mo to $85.00/mo, saving you $780/year.";
  } else if (q.includes("subscription") || q.includes("recurring")) {
    reply = "You currently have 5 active recurring subscriptions totaling $449.97/mo. Deleting Github Copilot (if unused) or sharing Spotify/Netflix memberships will save you up to $30/month immediately.";
  } else if (q.includes("budget") || q.includes("envelope")) {
    reply = "Your overall budget envelope utilization stands at 68%. The Dining Out envelope is currently at $185.50 / $300.00. Pacings look solid, but limit restaurant visits to once more this week to hit your goal.";
  }
  
  res.json({
    reply,
    model: "Aura-Edge-Llama-3B",
    processingTimeMs: 42
  });
});

app.listen(PORT, () => {
  console.log(`Aura Backend mock running at http://localhost:${PORT}`);
});
