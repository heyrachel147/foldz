import Foundation

enum TransactionType: String, Codable {
    case expense = "expense"
    case transfer = "transfer"
    case income = "income"
}

struct Transaction: Identifiable, Codable, Equatable {
    let id: UUID
    var envelopeId: UUID?
    var amount: Decimal
    var type: TransactionType
    var note: String?
    var date: Date
    var transferToEnvelopeId: UUID?

    init(
        id: UUID = UUID(),
        envelopeId: UUID? = nil,
        amount: Decimal,
        type: TransactionType = .expense,
        note: String? = nil,
        date: Date = Date(),
        transferToEnvelopeId: UUID? = nil
    ) {
        self.id = id
        self.envelopeId = envelopeId
        self.amount = amount
        self.type = type
        self.note = note
        self.date = date
        self.transferToEnvelopeId = transferToEnvelopeId
    }

    var isExpense: Bool {
        type == .expense
    }

    var isTransfer: Bool {
        type == .transfer
    }

    var isIncome: Bool {
        type == .income
    }
}
