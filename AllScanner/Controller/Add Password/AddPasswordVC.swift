//
//  AddPasswordVC.swift
//  AllScanner
//
//  Created by prachi on 16/03/24.
//

import UIKit
import PDFKit
import PDFGenerator
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork

class AddPasswordVC: UIViewController {
    
    
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var txtConfirmPassword: UITextField!
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    
    var rowurl : URL?
    var pass = String()
    var AddRemovepasswordIndex = 0
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
            
    }
    
    
    func SetupFaceBookInterstitials()
    {
            let interstitialAd = FBInterstitialAd(placementID: fb_Inter)
            interstitialAd.delegate = self
            interstitialAd.load()
            self.fbinterstitialAd = interstitialAd
    }
    
    func loadInterstitialads() {
        let request = GADRequest()
        GADInterstitialAd.load(withAdUnitID: admob_Inter, request: request, completionHandler: { loadad, error in
           
            if let error = error {
                print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
                self.present(vc!, animated: true)
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
    }
    
    
    @IBAction func btnProtect(_ sender: Any) {
        if txtPassword.text == ""
        {
            self.showToast(message: "Please Enter Password", requiredAction: false) {
                return
            }
        }
        else if txtConfirmPassword.text == ""
        {
            self.showToast(message: "Please Enter Password", requiredAction: false) {
                return
            }
        }
        else if txtConfirmPassword.text != txtPassword.text
        {
            self.showToast(message: "password and Confirm Password does not match", requiredAction: false) {
                return
            }
        }
       else
        {
            pass = txtPassword.text ?? ""
            if pass.count > 0
            {
                if AddRemovepasswordIndex == 0
                {
                    if Utility.ispremium()
                    {
                        AddPassword()
                    }
                    else
                    {
                       SetupFaceBookInterstitials()
                    }
                    
                }
                else
                {
                    do{
                        let data = try Data.init(contentsOf: rowurl!)
                        let finalData = try PDFHelpers.removePassword(data: data, existingPDFPassword: pass)
                        let name = rowurl!.lastPathComponent.split(separator: ".")[0]
                        let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(UUID.init()).pdf")
                        if finalData != nil {
                            try finalData!.write(to: dst)
                            Utility.saveHistory(url: dst, status: "Decrypted")
                            
                          
                            rowurl = dst
                            
                            self.showToast(message: "Password Removed", requiredAction: true) {
                                self.dismiss(animated: true) {
                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                                }
                            }
                        }
                        else {
                            self.showToast(message: "Please Enter Correct Password", requiredAction: false) {
                            }
                        }
                    }
                    catch{
                        
                    }
                }
            }
            
        }
        
    }
    
    
    func AddPassword()
    {
        let url = rowurl
        if let pdfDocument = PDFDocument(url: url!) {
            let name = rowurl!.lastPathComponent.split(separator: ".")[0]
            let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(UUID.init()).pdf")
            pdfDocument.write(to: dst, withOptions: [PDFDocumentWriteOption.userPasswordOption : pass,
                                                                 PDFDocumentWriteOption.ownerPasswordOption : pass])

            
            // get encrypted pdf
            guard let encryptedPDFDoc = PDFDocument(url: dst) else {
                self.showToast(message: "PDF File is already Encrypted", requiredAction: false) {
                    
                }
                return
            }

            print(encryptedPDFDoc.isEncrypted) // true
            print(encryptedPDFDoc.isLocked) // true

            rowurl = dst
            
            Utility.saveHistory(url: dst, status: "Encrypted")
            
            self.showToast(message: "Password Added", requiredAction: true) {
               
            }
            self.dismiss(animated: true) {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
            }
        }
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.dismiss(animated: true)
    }
    

}


open class PDFHelpers {
    
    class open func unlock(data: Data, password: String) -> CGPDFDocument? {
        if let pdf = CGPDFDocument(CGDataProvider(data: data as CFData)!) {
            guard pdf.isEncrypted == true else { return pdf }
            guard pdf.unlockWithPassword("") == false else { return pdf }
            
            if let cPasswordString = password.cString(using: String.Encoding.utf8) {
                if pdf.unlockWithPassword(cPasswordString) {
                    return pdf
                }
            }
        }
        return nil
    }
    
    class open func removePassword(data: Data, existingPDFPassword: String) throws -> Data? {
        
        if let pdf = unlock(data: data, password: existingPDFPassword) {
            
            if !pdf.isEncrypted {
                return nil
            }
            else {
            
            let data = NSMutableData()
            
            autoreleasepool {
                let pageCount = pdf.numberOfPages
                UIGraphicsBeginPDFContextToData(data, .zero, nil)
                
                for index in 1...pageCount {
                    
                    let page = pdf.page(at: index)
                    let pageRect = page?.getBoxRect(CGPDFBox.mediaBox)
                    
                    
                    UIGraphicsBeginPDFPageWithInfo(pageRect!, nil)
                    let ctx = UIGraphicsGetCurrentContext()
                    ctx?.interpolationQuality = .high
                    // Draw existing page
                    ctx!.saveGState()
                    ctx!.scaleBy(x: 1, y: -1)
                    ctx!.translateBy(x: 0, y: -(pageRect?.size.height)!)
                    ctx!.drawPDFPage(page!)
                    ctx!.restoreGState()
                    
                }
                
                UIGraphicsEndPDFContext()
            }
            return data as Data
            
        }
        }
        return nil
    }
}
extension AddPasswordVC : FBInterstitialAdDelegate
{
    func interstitialAd(_ interstitialAd: FBInterstitialAd, didFailWithError error: Error) {
        print("Interstitial ad failed to load with error: \(error.localizedDescription)")
        loadInterstitialads()
    }
    
    func interstitialAdDidLoad(_ interstitialAd: FBInterstitialAd) {
      guard interstitialAd.isAdValid else {
        return
      }
      print("Ad is loaded and ready to be displayed")
      interstitialAd.show(fromRootViewController: self)
    }
    
    func interstitialAdDidClose(_ interstitialAd: FBInterstitialAd) {
        print("debug double navigation: super function", "interstitialAdDidClose")
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
        self.present(vc!, animated: true)

    }
    
    func showGoogleInter()
    
    {
        interstitial?.fullScreenContentDelegate = self
        interstitial?.present(fromRootViewController: self)
        if interstitial == nil {
            print("debug double navigation: super function", "showGoogleInterstital 2")
          
        }
    }
    
    
    
}

extension AddPasswordVC : GADFullScreenContentDelegate
{
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("debug double navigation: super function", "didFailToPresentFullScreenContentWithError")
        print("Ad did fail to present full screen content.")
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
        self.present(vc!, animated: true)
    }
    
    /// Tells the delegate that the ad presented full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // self.counter = 0
        
    
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
      //  self.didTapButton()
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
        self.present(vc!, animated: true)
    }
}
