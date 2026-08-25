//
//  ContentView.swift
//  BankingSwiftUIApp
//
//  Created by Rach's on 17/08/2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var accountManager: AccountManager
    
    var body: some View {
        VStack {
            TabView(selection: $accountManager.selectedTab) {
                // Overview Tab
                OverviewView()
                    .tag(TabSelection.overview)
                    .tabItem {
                        Label("Overview", systemImage: "chart.pie.fill")
                    }
                
                // Deposit Tab
                DepositView()
                    .tag(TabSelection.deposit)
                    .tabItem {
                        Label("Deposit", systemImage: "plus.circle.fill")
                    }
                
                // Withdraw Tab
                WithdrawView()
                    .tag(TabSelection.withdraw)
                    .tabItem {
                        Label("Withdraw", systemImage: "minus.circle.fill")
                    }
                
                // Transfer Tab
                TransferView()
                    .tag(TabSelection.transfer)
                    .tabItem {
                        Label("Transfer", systemImage: "arrow.left.arrow.right")
                    }
                
                // History Tab
                HistoryView()
                    .tag(TabSelection.history)
                    .tabItem {
                        Label("History", systemImage: "list.bullet")
                    }
            }
            .tint(.blue)
        }
        .padding()
    }
}

// MARK: - Overview View
struct OverviewView: View {
    @EnvironmentObject private var accountManager: AccountManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Account Status Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Account Status")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                
                                Text(accountManager.account.status == .active ? "Active" : "Inactive")
                                    .font(.headline)
                            }
                            
                            Spacer()
                            
                            Circle()
                                .fill(accountManager.isAccountActive ? Color.green : Color.red)
                                .frame(width: 12, height: 12)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    // Balance Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Current Balance")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        
                        HStack {
                            Text(accountManager.formattedBalance)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(.blue)
                            Spacer()
                        }
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.1),
                                Color.blue.opacity(0.05)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(10)
                    
                    // Account Details
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(
                            label: "Account Number",
                            value: accountManager.account.accountNumber
                        )
                        Divider()
                        DetailRow(
                            label: "Account Holder",
                            value: accountManager.account.accountHolder
                        )
                        Divider()
                        DetailRow(
                            label: "Total Transactions",
                            value: "\(accountManager.account.transactions.count)"
                        )
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    Spacer()
                    
                    // Quick Action Buttons
                    HStack(spacing: 12) {
                        QuickActionButton(
                            icon: "plus.circle.fill",
                            label: "Deposit",
                            action: {
                                accountManager.selectedTab = .deposit
                            }
                        )
                        
                        QuickActionButton(
                            icon: "minus.circle.fill",
                            label: "Withdraw",
                            action: {
                                accountManager.selectedTab = .withdraw
                            }
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Banking App")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Deposit View
struct DepositView: View {
    @EnvironmentObject private var accountManager: AccountManager
    @State private var depositAmount = ""
    
    var depositValue: Double {
        Double(depositAmount) ?? 0
    }
    
    var isValidAmount: Bool {
        depositValue > 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Info Card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(.blue)
                            Text("Enter the amount you want to deposit")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                    
                    // Current Balance Display
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Current Balance")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        Text(accountManager.formattedBalance)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.blue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    // Amount Input
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Deposit Amount", systemImage: "dollarsign.circle.fill")
                            .font(.headline)
                        
                        TextField("0.00", text: $depositAmount)
                            .keyboardType(.decimalPad)
                            .font(.title2)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Amount Preview
                    if depositValue > 0 {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("New Balance After Deposit:")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Spacer()
                                Text(String(format: "$%.2f", accountManager.account.balance + depositValue))
                                    .font(.headline)
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Deposit Button
                    Button(action: performDeposit) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Deposit \(String(format: "$%.2f", depositValue))")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValidAmount ? Color.green : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                    }
                    .disabled(!isValidAmount)
                    
                    // Status Messages
                    if let errorMessage = accountManager.errorMessage {
                        MessageView(message: errorMessage, type: .error)
                    }
                    
                    if let successMessage = accountManager.successMessage {
                        MessageView(message: successMessage, type: .success)
                    }
                }
                .padding()
            }
            .navigationTitle("Deposit Funds")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func performDeposit() {
        guard isValidAmount else { return }
        let success = accountManager.deposit(depositValue)
        if success {
            depositAmount = ""
        }
    }
}

// MARK: - Withdrawal View
struct WithdrawView: View {
    @EnvironmentObject private var accountManager: AccountManager
    @State private var withdrawAmount = ""
    
    var withdrawValue: Double {
        Double(withdrawAmount) ?? 0
    }
    
    var isValidAmount: Bool {
        withdrawValue > 0 && accountManager.hasSufficientBalance(withdrawValue)
    }
    
    var insufficientFunds: Bool {
        withdrawValue > accountManager.account.balance && withdrawValue > 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Warning if insufficient funds
                    if insufficientFunds {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange)
                                Text("Insufficient funds for this withdrawal")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    // Current Balance Display
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Available Balance")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        Text(accountManager.formattedBalance)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.blue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    // Amount Input
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Withdrawal Amount", systemImage: "dollarsign.circle.fill")
                            .font(.headline)
                        
                        TextField("0.00", text: $withdrawAmount)
                            .keyboardType(.decimalPad)
                            .font(.title2)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Quick Amount Buttons
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quick Amounts")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        
                        HStack(spacing: 10) {
                            ForEach([50.0, 100.0, 200.0, 500.0], id: \.self) { amount in
                                Button(action: {
                                    withdrawAmount = String(format: "%.2f", amount)
                                }) {
                                    Text("$\(Int(amount))")
                                        .font(.caption)
                                        .frame(maxWidth: .infinity)
                                        .padding(8)
                                        .background(Color.blue.opacity(0.2))
                                        .cornerRadius(6)
                                }
                                .foregroundStyle(.blue)
                            }
                        }
                    }
                    
                    // Amount Preview
                    if withdrawValue > 0 && !insufficientFunds {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Balance After Withdrawal:")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Spacer()
                                Text(String(format: "$%.2f", accountManager.account.balance - withdrawValue))
                                    .font(.headline)
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Withdraw Button
                    Button(action: performWithdrawal) {
                        HStack {
                            Image(systemName: "minus.circle.fill")
                            Text("Withdraw \(String(format: "$%.2f", withdrawValue))")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValidAmount ? Color.red : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                    }
                    .disabled(!isValidAmount)
                    
                    // Status Messages
                    if let errorMessage = accountManager.errorMessage {
                        MessageView(message: errorMessage, type: .error)
                    }
                    
                    if let successMessage = accountManager.successMessage {
                        MessageView(message: successMessage, type: .success)
                    }
                }
                .padding()
            }
            .navigationTitle("Withdraw Funds")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func performWithdrawal() {
        guard isValidAmount else { return }
        let success = accountManager.withdraw(withdrawValue)
        if success {
            withdrawAmount = ""
        }
    }
}

//MARK: - Transfer View
struct TransferView: View {
    @EnvironmentObject private var accountManager: AccountManager
    @State private var recipientAccount = ""
    @State private var transferAmount = ""
    
    var transferValue: Double {
        Double(transferAmount) ?? 0
    }
    
    var isValidAmount: Bool {
        transferValue > 0 &&
        accountManager.hasSufficientBalance(transferValue) &&
        !recipientAccount.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Info Card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(.blue)
                            Text("Transfer money to another account")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                    
                    // From Account Display
                    VStack(alignment: .leading, spacing: 4) {
                        Text("From Account")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        HStack {
                            Text(accountManager.account.accountNumber)
                                .font(.headline)
                            Spacer()
                            Text(accountManager.formattedBalance)
                                .font(.headline)
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    // Recipient Account Input
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Recipient Account", systemImage: "person.fill")
                            .font(.headline)
                        
                        TextField("ACC123456", text: $recipientAccount)
                            .textInputAutocapitalization(.characters)
                            .font(.body)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Transfer Amount Input
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Transfer Amount", systemImage: "dollarsign.circle.fill")
                            .font(.headline)
                        
                        TextField("0.00", text: $transferAmount)
                            .keyboardType(.decimalPad)
                            .font(.title2)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Transfer Preview
                    if transferValue > 0 && isValidAmount {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Your Balance After:")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Spacer()
                                Text(String(format: "$%.2f", accountManager.account.balance - transferValue))
                                    .font(.headline)
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Transfer Button
                    Button(action: performTransfer) {
                        HStack {
                            Image(systemName: "arrow.left.arrow.right")
                            Text("Transfer \(String(format: "$%.2f", transferValue))")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValidAmount ? Color.purple : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                    }
                    .disabled(!isValidAmount)
                    
                    // Status Messages
                    if let errorMessage = accountManager.errorMessage {
                        MessageView(message: errorMessage, type: .error)
                    }
                    
                    if let successMessage = accountManager.successMessage {
                        MessageView(message: successMessage, type: .success)
                    }
                }
                .padding()
            }
            .navigationTitle("Transfer Funds")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func performTransfer() {
        guard isValidAmount else { return }
        let trimmedRecipient = recipientAccount.trimmingCharacters(in: .whitespaces)
        let success = accountManager.transfer(transferValue, to: trimmedRecipient)
        if success {
            transferAmount = ""
            recipientAccount = ""
        }
    }
}

//MARK: - History View
struct HistoryView: View {
    @EnvironmentObject private var accountManager: AccountManager
    @State private var selectedFilter: TransactionFilter = .all
    
    enum TransactionFilter: String, CaseIterable {
        case all = "All"
        case deposits = "Deposits"
        case withdrawals = "Withdrawals"
        case transfers = "Transfers"
    }
    
    var filteredTransactions: [Transaction] {
        switch selectedFilter {
        case .all:
            return accountManager.account.transactions
        case .deposits:
            return accountManager.account.getTransactions(ofType: .deposit)
        case .withdrawals:
            return accountManager.account.getTransactions(ofType: .withdrawal)
        case .transfers:
            return accountManager.account.getTransactions(ofType: .transfer)
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Filter Buttons
                HStack(spacing: 8) {
                    ForEach(TransactionFilter.allCases, id: \.self) { filter in
                        Button(action: { selectedFilter = filter }) {
                            Text(filter.rawValue)
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(8)
                                .background(selectedFilter == filter ? Color.blue : Color(.systemGray6))
                                .foregroundStyle(selectedFilter == filter ? .white : .primary)
                                .cornerRadius(6)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                if filteredTransactions.isEmpty {
                    // Empty State
                    VStack(spacing: 12) {
                        Image(systemName: "list.bullet.indent")
                            .font(.system(size: 40))
                            .foregroundStyle(.gray)
                        Text("No Transactions")
                            .font(.headline)
                        Text("You don't have any \(selectedFilter.rawValue.lowercased()) transactions yet")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    // Transaction List
                    List(filteredTransactions.reversed(), id: \.id) { transaction in
                        TransactionRow(transaction: transaction)
                            .listRowInsets(EdgeInsets())
                    }
                    .listStyle(.plain)
                }
                
                Spacer()
            }
            .padding(.horizontal)
            .navigationTitle("Transaction History")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Helper Views
struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.gray)
            Spacer()
            Text(value)
                .font(.headline)
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(label)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)
        }
        .foregroundStyle(.blue)
    }
}

struct MessageView: View {
    enum MessageType {
        case error
        case success
        
        var color: Color {
            switch self {
            case .error: return Color.red
            case .success: return Color.green
            }
        }
        
        var icon: String {
            switch self {
            case .error: return "exclamationmark.circle.fill"
            case .success: return "checkmark.circle.fill"
            }
        }
    }
    
    let message: String
    let type: MessageType
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .foregroundStyle(.white)
            Text(message)
                .font(.caption)
                .foregroundStyle(.white)
            Spacer()
        }
        .padding()
        .background(type.color)
        .cornerRadius(8)
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var typeIcon: String {
        switch transaction.type {
        case .deposit: return "plus.circle.fill"
        case .withdrawal: return "minus.circle.fill"
        case .transfer: return "arrow.left.arrow.right"
        }
    }
    
    var typeColor: Color {
        switch transaction.type {
        case .deposit: return Color.green
        case .withdrawal: return Color.red
        case .transfer: return Color.purple
        }
    }
    
    var amountColor: Color {
        switch transaction.type {
        case .deposit: return Color.green
        case .withdrawal: return Color.red
        case .transfer: return Color.purple
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: typeIcon)
                .foregroundStyle(typeColor)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.headline)
                Text(transaction.timestamp.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            
            Spacer()
            
            Text(String(format: "%s$%.2f", transaction.type == .deposit ? "+" : "−", transaction.amount))
                .font(.headline)
                .foregroundStyle(amountColor)
        }
        .padding(.vertical, 8)
    }
}


// MARK: - Preview

#Preview {
    let manager = AccountManager()
    return ContentView()
        .environmentObject(manager)
}
