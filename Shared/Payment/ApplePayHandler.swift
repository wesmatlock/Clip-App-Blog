// ApplePayHandler.swift
// Copyright (c) 2026 Insoc

import Foundation
import PassKit

@MainActor
final class ApplePayHandler: NSObject {

    // MARK: Internal

    enum PaymentResult: Sendable {
        case success
        case userCancelled
        case failed(String)
    }

    struct PendingOrder: Sendable {
        let shirtName: String
        let priceCents: Int

        var summaryItems: [PKPaymentSummaryItem] {
            let amount = NSDecimalNumber(decimal: Decimal(priceCents) / 100)
            return [
                PKPaymentSummaryItem(label: shirtName, amount: amount),
                PKPaymentSummaryItem(label: "Metallica Tour Merch", amount: amount, type: .final)
            ]
        }
    }

    static let merchantIdentifier = "merchant.net.insoc.tourmerch.demo"

    func canMakePayments() -> Bool {
        PKPaymentAuthorizationController.canMakePayments()
    }

    func presentPayment(for order: PendingOrder) async -> PaymentResult {
        guard continuation == nil else {
            return .failed("A payment is already in progress.")
        }

        let request = PKPaymentRequest()
        request.merchantIdentifier = Self.merchantIdentifier
        request.supportedNetworks = [.visa, .masterCard, .amex, .discover]
        request.merchantCapabilities = [.threeDSecure]
        request.countryCode = "US"
        request.currencyCode = "USD"
        request.paymentSummaryItems = order.summaryItems

        let controller = PKPaymentAuthorizationController(paymentRequest: request)
        controller.delegate = self
        self.controller = controller

        let presented = await controller.present()
        guard presented else {
            self.controller = nil
            return .failed("Apple Pay sheet could not be presented.")
        }

        let result = await withTaskCancellationHandler {
            await withCheckedContinuation { (cont: CheckedContinuation<PaymentResult, Never>) in
                self.continuation = cont
            }
        } onCancel: {
            Task { @MainActor [weak self] in
                self?.resumeIfPending(.userCancelled)
            }
        }

        await controller.dismiss()
        self.controller = nil
        return result
    }

    // MARK: Private

    private var continuation: CheckedContinuation<PaymentResult, Never>?
    private var controller: PKPaymentAuthorizationController?

}

extension ApplePayHandler: PKPaymentAuthorizationControllerDelegate {

    nonisolated func paymentAuthorizationController(
        _ controller: PKPaymentAuthorizationController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {

        // Demo: every authorization succeeds.
        completion(PKPaymentAuthorizationResult(status: .success, errors: nil))
        Task { @MainActor [weak self] in
            self?.resume(with: .success)
        }
    }

    nonisolated func paymentAuthorizationControllerDidFinish(
        _ controller: PKPaymentAuthorizationController
    ) {
        Task { @MainActor [weak self] in
            self?.resumeIfPending(.userCancelled)
        }
    }

    @MainActor
    private func resume(with result: PaymentResult) {
        continuation?.resume(returning: result)
        continuation = nil
    }

    @MainActor
    private func resumeIfPending(_ result: PaymentResult) {
        guard continuation != nil else { return }
        resume(with: result)
    }
}
