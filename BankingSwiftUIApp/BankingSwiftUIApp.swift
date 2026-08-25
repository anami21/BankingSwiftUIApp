//
//  BankingSwiftUIAppApp.swift
//  BankingSwiftUIApp
//
//  Created by Rach's on 17/08/2026.
//

import SwiftUI
import Combine

@main
struct BankingSwiftUIApp: App {
    @StateObject private var accountManager = AccountManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(accountManager)
        }
    }
}

// MARK: - Account Manager (Observable State Management)
class AccountManager: ObservableObject {    
    // MARK: - Published Properties
    
    @Published private(set) var account: BankAccount
    @Published private(set) var errorMessage: String?
    @Published private(set) var successMessage: String?
    @Published var selectedTab: TabSelection = .overview
    
    // MARK: - Initialization
    init(account: BankAccount = BankAccount(
        accountNumber: "ACC123456",
        accountHolder: "John Doe",
        initialBalance: 2500.00
    )) {
        self.account = account
    }
    
    // MARK: - Public Methods
    
    /// Perform a deposit operation
    func deposit(_ amount: Double) -> Bool {
        do {
            try account.deposit(amount)
            DispatchQueue.main.async {
                self.successMessage = "Successfully deposited £\(String(format: "%.2f", amount))"
                self.clearMessagesAfterDelay()
            }
            return true
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = self.errorDescription(for: error)
                self.clearMessagesAfterDelay()
            }
            
            return false
        }
    }
    
    /// Perform a withdrawal operation
    func withdraw(_ amount: Double) -> Bool {
        do {
            try account.withdraw(amount)
            DispatchQueue.main.async {
                self.successMessage = "Successfully withdrew £\(String(format: "%.2f", amount))"
                self.clearMessagesAfterDelay()
            }
            return true
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = self.errorDescription(for: error)
                self.clearMessagesAfterDelay()
            }
            
            return false
        }
    }
    
    /// Perform a transfer operation
    func transfer(_ amount: Double, to recipientAccountNumber: String) -> Bool {
        do {
            let recipientAccount = BankAccount(
                accountNumber: recipientAccountNumber,
                accountHolder: "Recipient",
                initialBalance: 0
            )
            try account.transfer(amount: amount, to: recipientAccount)
            DispatchQueue.main.async {
                self.successMessage = "Successfully transferred $\(String(format: "%.2f", amount)) to \(recipientAccountNumber)"
                self.clearMessagesAfterDelay()
            }
            return true
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = self.errorDescription(for: error)
                self.clearMessagesAfterDelay()
            }
            return false
        }
    }
    
    /// Check if account has sufficient balance
    func hasSufficientBalance(_ amount: Double) -> Bool {
        account.hasSufficientBalance(amount)
    }
    
    /// Get formatted balance string
    var formattedBalance: String {
        String(format: "$%.2f", account.balance)
    }
    
    /// Check if account is active
    var isAccountActive: Bool {
        account.status == .active
    }
    
    // MARK: - Private Methods
    private func clearMessagesAfterDelay() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.errorMessage = nil
            self.successMessage = nil
        }
    }
    
    private func errorDescription(for error: Error) -> String {
        if let transactionError = error as? TransactionError {
            switch transactionError {
            case .insufficientFunds:
                return "Insufficient funds for this transaction"
            case .invalidAmount:
                return "Please enter a valid amount"
            case .accountClosed:
                return "This account is closed"
            case .dailyLimitExceeded:
                return "Daily withdrawal limit exceeded"
            }
        }
        return "An error occurred: \(error.localizedDescription)"
    }
}

// MARK: - Tab Selection Enum

enum TabSelection: Hashable {
    case overview
    case deposit
    case withdraw
    case transfer
    case history
}
