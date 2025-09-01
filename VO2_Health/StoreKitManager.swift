import Foundation
import StoreKit

// MARK: - StoreKit Manager for In-App Purchases
@MainActor
class StoreKitManager: ObservableObject {
    @Published var isLoading = false
    @Published var purchaseStatus: PurchaseStatus?
    
    private var products: [Product] = []
    private var updateListenerTask: Task<Void, Error>?
    
    enum PurchaseStatus {
        case success(String)
        case failure(String)
    }
    
    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Load Products
    private func loadProducts() async {
        isLoading = true
        
        do {
            let productIdentifiers = [
                "vo2health.premium.monthly",
                "vo2health.premium.yearly"
            ]
            
            products = try await Product.products(for: productIdentifiers)
            isLoading = false
        } catch {
            print("Failed to load products: \(error)")
            isLoading = false
        }
    }
    
    // MARK: - Purchase Monthly Subscription
    func purchaseMonthlySubscription() async {
        guard let product = products.first(where: { $0.id == "vo2health.premium.monthly" }) else {
            purchaseStatus = .failure("Produkt ikke tilgjengelig")
            return
        }
        
        await purchase(product)
    }
    
    // MARK: - Purchase Yearly Subscription
    func purchaseYearlySubscription() async {
        guard let product = products.first(where: { $0.id == "vo2health.premium.yearly" }) else {
            purchaseStatus = .failure("Produkt ikke tilgjengelig")
            return
        }
        
        await purchase(product)
    }
    
    // MARK: - Purchase Helper
    private func purchase(_ product: Product) async {
        isLoading = true
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                // Verify the transaction
                switch verification {
                case .verified(let transaction):
                    // Handle successful purchase
                    await transaction.finish()
                    purchaseStatus = .success("Takk for kjøpet! Du har nå Premium tilgang.")
                    
                    // Update user's premium status
                    await updatePremiumStatus(isPremium: true)
                    
                case .unverified(_, let error):
                    purchaseStatus = .failure("Verifisering feilet: \(error.localizedDescription)")
                }
                
            case .userCancelled:
                purchaseStatus = .failure("Kjøp avbrutt")
                
            case .pending:
                purchaseStatus = .failure("Kjøp venter på godkjenning")
                
            @unknown default:
                purchaseStatus = .failure("Ukjent feil")
            }
            
        } catch {
            purchaseStatus = .failure("Kjøp feilet: \(error.localizedDescription)")
        }
        
        isLoading = false
    }
    
    // MARK: - Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                await self.handleTransactionResult(result)
            }
        }
    }
    
    private func handleTransactionResult(_ result: VerificationResult<Transaction>) async {
        switch result {
        case .verified(let transaction):
            await transaction.finish()
            await updatePremiumStatus(isPremium: true)
            
        case .unverified(_, let error):
            print("Transaction verification failed: \(error)")
        }
    }
    
    // MARK: - Update Premium Status
    private func updatePremiumStatus(isPremium: Bool) async {
        // This will be updated when we implement Firebase
        // For now, we'll use UserDefaults
        UserDefaults.standard.set(isPremium, forKey: "isPremiumUser")
        
        // Post notification for other views to update
        NotificationCenter.default.post(name: .premiumStatusChanged, object: nil)
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let premiumStatusChanged = Notification.Name("premiumStatusChanged")
}
