import Foundation
import StoreKit
import OSLog
import Combine
import ComposableArchitecture

final class LiveProductsService {
    private enum SubscriptionError: Error {
        case noSubscriptionLoaded
    }

    /// Holds all mutable product state so it's safe to touch from any task.
    private actor Cache {
        var tips: [Product] = []
        var subscriptions: [Product] = []

        var isLoaded: Bool { !tips.isEmpty && !subscriptions.isEmpty }

        func set(tips: [Product], subscriptions: [Product]) {
            self.tips = tips
            self.subscriptions = subscriptions
        }
    }

    private let cache = Cache()
    private var updatesTask: Task<Void, Never>?
    @Shared(.isPremiumUser) private var isPremiumUser
    private let widgetService: WidgetService

    init(widgetService: WidgetService) {
        self.widgetService = widgetService
    }

    deinit {
        updatesTask?.cancel()
    }

    private func loadInitialData() {
        Task(priority: .userInitiated) { [weak self] in
            await self?.loadProductsIfNeeded()
            await self?.refreshEntitlements()
        }
    }

    private func loadProductsIfNeeded() async {
        guard await !cache.isLoaded else { return }

        let tipsIds = BsuirProduct.TipID.allCases.map(\.rawValue)
        let subscriptionIds = BsuirProduct.SubscriptionID.allCases.map(\.rawValue)
        do {
            let products = try await Product.products(for: tipsIds + subscriptionIds)
            await cache.set(
                tips: tipsIds.compactMap { id in products.first(where: { $0.id == id }) },
                subscriptions: subscriptionIds.compactMap { id in products.first(where: { $0.id == id }) }
            )
        } catch {
            Logger.products.error("Failed to fetch products: \(error.localizedDescription)")
        }
    }

    private func listenForUpdates() {
        updatesTask?.cancel()
        updatesTask = Task(priority: .background) { [weak self] in
            for await result in Transaction.updates {
                guard case let .verified(transaction) = result else { continue }
                Logger.products.info("Received transaction update: \(transaction.productID)")
                await transaction.finish()
                await self?.refreshEntitlements()
            }
        }
    }

    /// Rebuilds premium state from scratch using the current entitlements.
    /// Safe to call at any time (launch, purchase, transaction update, app becoming active).
    private func refreshEntitlements() async {
        Logger.products.info("Start refreshing entitlements")
        await logAppEnvironment()
        defer { Logger.products.info("Finished refreshing entitlements") }

        var activeIds: Set<String> = []
        for await result in Transaction.currentEntitlements {
            guard case let .verified(transaction) = result else {
                Logger.products.error("Unverified entitlement")
                continue
            }
            Logger.products.info(
                "Entitlement: \(transaction.productID), expires: \(String(describing: transaction.expirationDate)), revoked: \(String(describing: transaction.revocationDate))"
            )

            let isActive = transaction.revocationDate == nil
                && (transaction.expirationDate ?? .distantFuture) > Date()
            if isActive { activeIds.insert(transaction.productID) }
        }

        updatePremiumState(isPremium: activeIds.contains(BsuirProduct.SubscriptionID.yearly.rawValue))
    }

    private func logAppEnvironment() async {
        do {
            let result = try await AppTransaction.shared
            switch result {
            case let .verified(appTransaction):
                Logger.products.info("App environment: \(appTransaction.environment.rawValue), bundle: \(appTransaction.bundleID)")
            case let .unverified(appTransaction, error):
                Logger.products.error("Unverified app transaction: \(appTransaction.environment.rawValue), \(error.localizedDescription)")
            }
        } catch {
            Logger.products.error("Failed to get app transaction: \(error.localizedDescription)")
        }
    }

    private func updatePremiumState(isPremium: Bool) {
        #if DEBUG
        if ProcessInfo.processInfo.environment["FORCE_PREMIUM"] == "1" {
            $isPremiumUser.withLock { $0 = true }
            return
        }
        #endif
        DispatchQueue.main.async { [$isPremiumUser, widgetService] in
            if isPremium != $isPremiumUser.wrappedValue {
                Logger.products.info("Updating isPremiumUser: \(isPremium)")
                $isPremiumUser.withLock { $0 = isPremium }
                widgetService.reloadAll()
            }
        }
    }
}

// MARK: - ProductsService

extension LiveProductsService: ProductsService {
    var tips: [Product] {
        get async {
            await loadProductsIfNeeded()
            return await cache.tips
        }
    }

    var subscription: Product {
        get async throws {
            await loadProductsIfNeeded()
            guard let subscription = await cache.subscriptions.first else {
                throw SubscriptionError.noSubscriptionLoaded
            }
            return subscription
        }
    }

    var subscriptionStatus: Product.SubscriptionInfo.Status? {
        get async {
            let result = await Transaction.currentEntitlement(for: BsuirProduct.SubscriptionID.yearly.rawValue)
            guard case let .verified(transaction) = result else { return nil }
            return await transaction.subscriptionStatus
        }
    }

    func load() {
        loadInitialData()
        listenForUpdates()
    }

    /// Call this when the app becomes active (e.g. on `scenePhase == .active`),
    /// so expirations that produce no transaction update are still picked up.
    func refresh() async {
        await refreshEntitlements()
    }

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case let .success(.verified(transaction)):
            Logger.products.info("Purchase succeed: \(transaction.productID)")
            await transaction.finish()
            await refreshEntitlements()
            return true
        case let .success(.unverified(transaction, error)):
            Logger.products.info("Purchase failed: \(transaction.productID) \(error.localizedDescription)")
            return false
        case .pending:
            Logger.products.info("Purchase pending: \(product.id)")
            return false
        case .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    func restore() async {
        #if os(watchOS)
        // AppStore.sync() may require sign-in UI, which isn't available on watchOS.
        await refreshEntitlements()
        #else
        do {
            try await AppStore.sync()
        } catch {
            Logger.products.error("Failed to restore purchases: \(error.localizedDescription)")
        }
        await refreshEntitlements()
        #endif
    }
}

// MARK: - ID

public enum BsuirProduct {
    public enum TipID: String, CaseIterable {
        case small = "com.saute.bsuir_schedule.tips.small"
        case medium = "com.saute.bsuir_schedule.tips.medium"
        case large = "com.saute.bsuir_schedule.tips.large"
    }

    public enum SubscriptionID: String, CaseIterable {
        case yearly = "com.saute.bsuir_schedule.premium_club.yearly"
    }
}

// MARK: - Helpers

private extension Logger {
    static let products = bsuirSchedule(category: "Products")
}
