//
//  PremiumVC.swift
//  AllScanner
//
//  Created by prachi on 06/04/24.
//

import UIKit
import SVProgressHUD
import SwiftyStoreKit

class PremiumVC: UIViewController {
    
    
    @IBOutlet weak var vwRound: UIView!
    @IBOutlet weak var vwWeekly: UIView!
    @IBOutlet weak var vwMonthly: UIView!
    @IBOutlet weak var vwYearly: UIView!
    
    @IBOutlet weak var lblWeekly: UILabel!
    @IBOutlet weak var lblMonthly: UILabel!
    @IBOutlet weak var lbl3monthtrial: UILabel!
    @IBOutlet weak var lblyearly: UILabel!
    @IBOutlet weak var lblyearlytrial: UILabel!
    
    @IBOutlet weak var btnPurchase: UIButton!
    var selectedIndex = 0
    
    let sharedsecret = "91fcbf50db8e44249eeb07dfc0b97f5c"
    

    override func viewDidLoad() {
        super.viewDidLoad()
            retrieveProductInfo()
    }
    
    func retrieveProductInfo() {
        SVProgressHUD.show()
        SwiftyStoreKit.retrieveProductsInfo([weeksub,monthlySub,yearlySub]) { result in
            if result.retrievedProducts.count > 0 {
                    for id in result.retrievedProducts{
                    let product = id
                    print("id......",product.productIdentifier)
                  
                        if product.productIdentifier == monthlySub{
                            
                            self.lblMonthly.text = "\(product.localizedPrice!)/Monthly"
                            SVProgressHUD.dismiss()
                        }
                        if product.productIdentifier == yearlySub{
                            self.lblyearly.text = "\(product.localizedPrice!)/Yearly"
                            SVProgressHUD.dismiss()
                        }
                        if product.productIdentifier == weeksub{
                            self.lblWeekly.text = "\(product.localizedPrice!)/Weekly"
                            SVProgressHUD.dismiss()
                        }
                }
            }
            else if let invalidProductId = result.invalidProductIDs.first {
                print("Invalid product identifier: \(invalidProductId)")
                SVProgressHUD.dismiss()
            }
            else {
                 print("Error: \(result.error)")
                    SVProgressHUD.dismiss()
            }
        }
    }
    
    
    
    override func viewDidLayoutSubviews() {
        setupview()
        vwRound.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
        self.vwWeekly.layer.cornerRadius = 8.0
        self.vwWeekly.clipsToBounds = true
        self.vwMonthly.layer.cornerRadius = 8.0
        self.vwMonthly.clipsToBounds = true
        self.vwYearly.layer.cornerRadius = 8.0
        self.vwYearly.clipsToBounds = true
        self.btnPurchase.layer.cornerRadius = 10.0
        self.btnPurchase.clipsToBounds = true
    }
    
    func setupview()
    {
        if selectedIndex == 0
        {
            vwWeekly.backgroundColor = UIColor(named: "EnableButtonColor")
            lblWeekly.textColor = .white
            vwMonthly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lbl3monthtrial.textColor = UIColor(named: "EnableButtonColor")
            lblMonthly.textColor = UIColor(named: "EnableButtonColor")
            vwYearly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lblyearlytrial.textColor = UIColor(named: "EnableButtonColor")
            lblyearly.textColor = UIColor(named: "EnableButtonColor")
            
            
        }
        else if selectedIndex == 1
        {
            vwMonthly.backgroundColor = UIColor(named: "EnableButtonColor")
            lblMonthly.textColor = .white
            lbl3monthtrial.textColor = .white
            vwWeekly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lblWeekly.textColor = UIColor(named: "EnableButtonColor")
            vwYearly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lblyearlytrial.textColor = UIColor(named: "EnableButtonColor")
            lblyearly.textColor = UIColor(named: "EnableButtonColor")
        }
        else
        {
            vwYearly.backgroundColor = UIColor(named: "EnableButtonColor")
            lblyearly.textColor = .white
            lblyearlytrial.textColor = .white
            vwWeekly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lblWeekly.textColor = UIColor(named: "EnableButtonColor")
            vwMonthly.backgroundColor = UIColor(displayP3Red: 238.0/255.0, green: 238.0/255.0, blue: 253.0/255.0, alpha: 1.0)
            lbl3monthtrial.textColor = UIColor(named: "EnableButtonColor")
            lblMonthly.textColor = UIColor(named: "EnableButtonColor")
        }
    }
    
    @IBAction func btnWeekly(_ sender: Any) {
        selectedIndex = 0
        setupview()
    }
    
    @IBAction func btnMOnthly(_ sender: Any) {
        selectedIndex = 1
        setupview()
        
    }
    
    @IBAction func btnYearly(_ sender: Any) {
        selectedIndex = 2
        setupview()
        
    }
    
    
    @IBAction func btnPrivacy(_ sender: Any) {
        guard let url = URL(string: privacypolicy) else { return }
        UIApplication.shared.open(url)
    }
    
    
    @IBAction func btnTerms(_ sender: Any) {
        guard let url = URL(string: termscondition) else { return }
        UIApplication.shared.open(url)
    }
    
    @IBAction func btnrestorePurchase(_ sender: Any) {
        SVProgressHUD.show(withStatus: "Restoring...")
        SwiftyStoreKit.restorePurchases(atomically: true) { results in
            SVProgressHUD.dismiss()
            if results.restoreFailedPurchases.count > 0 {
                print("Restore Failed: \(results.restoreFailedPurchases)")
                SVProgressHUD.dismiss()
            }
            else if results.restoredPurchases.count > 0 {
                SVProgressHUD.dismiss()
                print("Restore Success: \(results.restoredPurchases)")
                SVProgressHUD.showSuccess(withStatus: "Restore Successfully.....")
                self.verifySubscriptions()
              
            }
            else {
                SVProgressHUD.dismiss()
                print("Nothing to Restore")
                SVProgressHUD.showSuccess(withStatus: "Nothing to Restore")
                Usedefault.removeObject(forKey: expiredate)
            }
        }
    }
    
    
    @IBAction func btnpurchase(_ sender: Any) {
        var idStr = String()
        
        if selectedIndex == 0{
            idStr = weeksub
        }
        else if selectedIndex == 1
        {
            idStr = monthlySub
        }
        else {
            idStr = yearlySub
        }
        print("id...",idStr)
        SVProgressHUD.show(withStatus: "Purchasing...")
        
        SwiftyStoreKit.purchaseProduct(idStr, quantity: 1, atomically: true) { result in
            
            SVProgressHUD.dismiss()
            
            switch result {
            case .success(let purchase):
                let downloads = purchase.transaction.downloads
                if !downloads.isEmpty {
                    SwiftyStoreKit.start(downloads)
                }
                if purchase.needsFinishTransaction {
                    SwiftyStoreKit.finishTransaction(purchase.transaction)
                }
                print("Purchase Success: \(purchase.productId)")
                SVProgressHUD.showSuccess(withStatus: "Purchased Successfully!")
                self.verifySubscriptions()
                self.dismiss(animated: true, completion: nil)
            case .error(let error):
                SVProgressHUD.dismiss()
                
                switch error.code {
                case .unknown:
                    SVProgressHUD.showError(withStatus: "Unknown error. Please contact support")
                    print("Unknown error. Please contact support")
                case .clientInvalid:
                    SVProgressHUD.showError(withStatus: "Not allowed to make the payment")
                    print("Not allowed to make the payment")
                case .paymentCancelled: break
                case .paymentInvalid:
                    SVProgressHUD.showError(withStatus: "The purchase identifier was invalid")
                    print("The purchase identifier was invalid")
                case .paymentNotAllowed:
                    SVProgressHUD.showError(withStatus: "The device is not allowed to make the payment")
                    print("The device is not allowed to make the payment")
                case .storeProductNotAvailable:
                    SVProgressHUD.showError(withStatus: "The product is not available in the current storefront")
                    print("The product is not available in the current storefront")
                case .cloudServicePermissionDenied:
                    SVProgressHUD.showError(withStatus: "Access to cloud service information is not allowed")
                    print("Access to cloud service information is not allowed")
                case .cloudServiceNetworkConnectionFailed:
                    SVProgressHUD.showError(withStatus: "Could not connect to the network")
                    print("Could not connect to the network")
                case .cloudServiceRevoked:
                    SVProgressHUD.showError(withStatus: "User has revoked permission to use this cloud service")
                    print("User has revoked permission to use this cloud service")
                default: print((error as NSError).localizedDescription)
                }
            }
        }
    }
    func verifySubscriptions() {
        SVProgressHUD.show()
        verifyReceipt { result in
            SVProgressHUD.dismiss()
            switch result {
            case .success(let receipt):
                var productid: String = String()
                if self.selectedIndex == 0
                {
                    productid = weeksub
                }
                else if self.selectedIndex == 0
                {
                    productid = monthlySub
                }
                else
                {
                    productid = yearlySub
                }
                let purchaseResult = SwiftyStoreKit.verifySubscription(
                    ofType: .autoRenewable,
                    productId: productid,
                    inReceipt: receipt)
                self.alertForVerifySubscriptions(purchaseResult, productIds: [productid])
                case .error:
                switch result {
                case .success(let receipt):
                        SVProgressHUD.showSuccess(withStatus: "Receipt verified")
                case .error(let error):
                    print("Verify receipt Failed: \(error)")
                    switch error {
                    case .noReceiptData:
                        SVProgressHUD.showError(withStatus: "No receipt data. Try again.")
                    case .networkError(let error):
                        SVProgressHUD.showError(withStatus: "Network error while verifying receipt: \(error)")
                    default:
                        SVProgressHUD.showError(withStatus: "Receipt verification failed: \(error)")
                    }
                }
            }
        }
    }
    
    func verifyReceipt(completion: @escaping (VerifyReceiptResult) -> Void) {
        let appleValidator = AppleReceiptValidator(service: .production, sharedSecret: sharedsecret)
        SwiftyStoreKit.verifyReceipt(using: appleValidator, completion: completion)
    }
    
    func alertForVerifySubscriptions(_ result: VerifySubscriptionResult, productIds: Set<String>)  {
        switch result {
        case .purchased(let expiryDate, let items):
            print("\(productIds) is valid until \(expiryDate)\n\(items)\n")
            print(expiryDate)
            SVProgressHUD.showSuccess(withStatus: "Success")
            
            // return alertWithTitle("Product is purchased", message: "Product is valid until \(expiryDate)")
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let Expiredate = formatter.string(from: expiryDate)
            Usedefault.set(Expiredate, forKey: expiredate)
            print("Product is valid until \(expiredate)")
            
        case .expired(let expiryDate, let items):
            print("\(productIds) is expired since \(expiryDate)\n\(items)\n")
            SVProgressHUD.showError(withStatus: "Product Expired")
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let Expiredate = formatter.string(from: expiryDate)
            Usedefault.set(Expiredate, forKey: expiredate)
          print("Product is expired since \(expiredate))")
        case .notPurchased:
            print("\(productIds) has never been purchased")
            SVProgressHUD.showError(withStatus: "This product has never been purchased")
            print("This product has never been purchased")
            Usedefault.removeObject(forKey: expiredate)
            //   return alertWithTitle("Not purchased", message: "This product has never been purchased")
        }
    }
    
    
}
