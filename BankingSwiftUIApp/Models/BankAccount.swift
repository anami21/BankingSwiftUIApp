//
//  BankAccount.swift
//  BankingSwiftUIApp
//
//  Created by Rach's on 17/08/2026.
//

import Foundation

// MARK: - Error Types

enum TransactionError: Error, Equatable, LocalizedError {
    case insufficientFunds
    case invalidAmount
    case accountClosed
    case dailyLimitExceeded
    
    var errorDescription: String? {
        switch self {
        case .insufficientFunds:
            return "Insufficient funds for this transaction"
        case .invalidAmount:
            return "Please enter a valid amount (must be greater than 0)"
        case .accountClosed:
            return "This account is closed or frozen"
        case .dailyLimitExceeded:
            return "Daily withdrawal limit exceeded"
        }
    }
}

// MARK: - Account Status

enum accountStatus: Equatable {
    case active
    case frozen
    case closed
}

// MARK: - Transaction Model

struct Transaction: Identifiable {
    let id: String
    let amount: Double
    let type: TransactionType
    let timestmap: Date
    let description: String
    
    enum TransactionType: Equatable {
        case deposit
        case withdrawal
        case transfer
    }
}

// MARK: - BankAccount Model

class BankAccount{
    // MARK: - Properties (Private with getter access)
    
    private(set) var balance: Double
    private(set) var accountNumber: String
    private(set) var accountHolder: String
    private(set) var status: accountStatus
    private(set) var transactions: [Transaction] = []
    private(set) var dailyWithdrawalLimit: Double = 5000.0
    private(set) var dailyWithdrawnAmount: Double = 0.0
    private var dailyWithdrawalDate: Date = Date()
    
    // MARK: - Initialization
    
    init(accountNumber: String = "ACC000000", accountHolder: String = "User", initialBalance: Double = 0.0) {
        
        assert(initialBalance >= 0, "Initial balance cannot be negative")
        
        self.accountNumber = accountNumber
        self.accountHolder = accountHolder
        self.balance = initialBalance
        self.status = .active
    }
    
    // MARK: - Public Methods

    /// Deposit money into the account
    func deposit(_ amount: Double) throws {
        guard status == .active else {
            throw TransactionError.accountClosed
        }
        
        guard amount > 0 else {
            throw TransactionError.invalidAmount
        }
        
        balance += amount
        
        let transaction = Transaction(id: UUID().uuidString, amount: amount, type: .deposit, timestmap: Date(), description: "Deposit of \(String(format: "%.2f", amount))")
        transactions.append(transaction)
    }
    
    /// Withdraw money from the account
    func withdraw(_ amount: Double) throws {
        guard status == .active else {
            throw TransactionError.accountClosed
        }
        
        guard amount > 0 else {
            throw TransactionError.invalidAmount
        }
        
        guard balance >= amount else {
            throw TransactionError.insufficientFunds
        }
        
        resetDailyLimitIfNeeded()
        
        guard dailyWithdrawnAmount + amount <= dailyWithdrawalLimit else {
            throw TransactionError.dailyLimitExceeded
        }
        
        balance -= amount
        dailyWithdrawnAmount += amount
        
        let transaction = Transaction(id: UUID().uuidString, amount: amount, type: .withdrawal, timestmap: Date(), description: "Withdrawal of \(String(format: "%.2f", amount))")
        transactions.append(transaction)
        
        /// Transfer money to another account
        func transfer(amount: Double, to recipientAccount: BankAccount) throws {
            try withdraw(amount)
            try recipientAccount.deposit(amount)
            
            if var lastTransaction = transactions.last {
                lastTransaction = Transaction(id: lastTransaction.id, amount: lastTransaction.amount, type: .transfer, timestmap: lastTransaction.timestmap, description: "Transfer to \(recipientAccount.accountNumber)")
                transactions[transactions.count - 1] = lastTransaction
            }
        }
        
        /// Check if account has sufficient balance
        func hasSufficientBalance(_ amount: Double) -> Bool {
            return balance >= amount && amount
             > 0
        }
        
        /// Get transactions of a specific type
        func getTransactionType(ofType type: Transaction.TransactionType) -> [Transaction] {
            return transactions.filter { $0.type == type }
        }
        
        ///Close the account
        func closeAccount() {
            status = .closed
        }
        
        ///Freeze the Account
        func freezeAccount() {
            status = .frozen
        }
        
        ///Set daily withdrawal limit
        func setDailyWithdrawalLimit(_ limit: Double) throws {
            guard limit > 0 else {
                throw TransactionError.invalidAmount
            }
            dailyWithdrawalLimit = limit
        }
    }
    
    // MARK: - Private Methods
    private func resetDailyLimitIfNeeded() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastWithdrawalDay = calendar.startOfDay(for: dailyWithdrawalDate)
        
        if today > lastWithdrawalDay {
            dailyWithdrawnAmount = 0.0
            dailyWithdrawalDate = Date()
        }
    }
}

// MARK: - Testing Helpers
extension BankAccount {
    /// Reset account to initial state (useful for testing)
    func resetFortesting(newBalance: Double = 0) {
        balance = newBalance
        transactions = []
        dailyWithdrawnAmount = 0.0
        status = .active
    }
}
