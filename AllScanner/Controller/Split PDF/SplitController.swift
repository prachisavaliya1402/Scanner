//
//  SplitController.swift
//  AllScanner
//
//  Created by prachi on 15/03/24.
//

import UIKit
import SVProgressHUD
import PDFKit
import GoogleMobileAds
import FBAudienceNetwork

class SplitController: UIViewController {
    
    var rowpath: URL?
    
    @IBOutlet weak var txtPageNumber: UITextField!
    @IBOutlet weak var vwMain: UIView!
    var createdUrls = [URL]()
    var isCome = false
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        txtPageNumber.delegate = self
        vwMain.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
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
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    

    @IBAction func btnCOntinue(_ sender: Any) {
        if Utility.ispremium()
        {
            SplitPDF()
        }
        else
        {
            SetupFaceBookInterstitials()
        }
       
    }
    
    func SplitPDF()
    {
        if txtPageNumber.text!.count > 0 {
            let splitArr = txtPageNumber.text!.split(separator: ",")
            var finalArr = [[Int]]()
            for val in splitArr {
                var intergerArr = [Int]()
                let arr = String(val).split(separator: "-")
                
                for k in arr {
                    if Int(k) != nil {
                        intergerArr.append(Int(k)!)
                    }
                }
                
                if intergerArr.count > 0 {
                    if intergerArr.count == 1 {
                        finalArr.append(intergerArr)
                    }
                    else {
                        var temp = [Int]()
                        let sort = intergerArr.sorted()
                        let num1 = sort[0]
                        let num2 = sort[1]
                        for w in num1...num2 {
                            temp.append(w)
                        }
                        intergerArr = temp
                        finalArr.append(intergerArr)
                    }
                }
            }
            if finalArr.count > 0 {
                var shouldCreatePDF = true
        
                for partiArr in finalArr {
                    
                    if partiArr.count == 0 {
                        //Error
                        shouldCreatePDF = false
                        self.showToast(message: "Invalid Range Input", requiredAction: false) {
                            
                        }
                    }
                    else if partiArr.count == 2 {
                        if partiArr[0] > partiArr[1] {
                            //Error
                            shouldCreatePDF = false
                            self.showToast(message: "Invalid Range Input", requiredAction: false) {
                                
                            }
                        }
                        else {
                            
//                            splitPDFs(pageArr: finalArr)
//                            self.showToast(message: "Success:\(finalArr)", requiredAction: false) {
//
//                            }
                        }
                    }
                    else {
                        //Success to split
//                        splitPDFs(pageArr: finalArr)
//                        self.showToast(message: "Success:\(finalArr)", requiredAction: false) {
//
//                        }
                    }
                    
                }
                
                if shouldCreatePDF {
                    splitPDFs(pageArr: finalArr)
                }
            }
            else {
                //Error
                
                self.showToast(message: "Invalid Range Input", requiredAction: false) {
                    
                }
            }
            
            
        }
        else {
            self.showToast(message: "Please enter range", requiredAction: false) {
                
            }
        }
    }
    
    func splitPDFs(pageArr : [[Int]]) {
        
        SVProgressHUD.show(withStatus: "Splitting PDF...")
        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 0.5) {
        let pdf = PDFDocument.init(url: self.rowpath!)
        let pageCount = pdf!.pageCount
        
        for k in 0..<pageArr.count {
            
            let newPDF = PDFDocument.init()
            let partiArr = pageArr[k]
            
//            let dst = getDocumentsDirectory().appendingPathComponent("\(UUID.init()).pdf")
            
            let current = Utility.currentTimeStamp()
            let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(self.rowpath!.lastPathComponent.split(separator: ".")[0])_Splitted\(k+1)_\(current).pdf")
            for pageValue in partiArr {
                let pageIndex = pageValue - 1
            
                for k in 0..<pageCount {
                    if k == pageIndex {
                        newPDF.insert((pdf?.page(at: k))!, at: newPDF.pageCount)
                    }
                }
            }
            
            newPDF.write(to: dst)
            
            Utility.saveHistory(url: dst, status: "Splitted")
            
            self.createdUrls.append(dst)
        }
        
            DispatchQueue.main.async {
//                self.fileSelected = false
//                self.rangeTxtField.text = ""
//            
//                self.tableView.reloadData()
//                self.tableViewHeightConstant.constant = CGFloat(self.createdUrls.count * 50)
//                self.view.layoutIfNeeded()
                self.showToast(message: "PDF Splitted Successfully", requiredAction: false) {
                    
                
                }
                self.dismiss(animated: true) {
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                }
                
                SVProgressHUD.dismiss()
            }
            
            
        }
    }
    
    @IBAction func txtDidChange(_ sender: UITextField) {
        
        if txtPageNumber.text!.count > 0 {
            let lastCharacter = txtPageNumber.text!.last
            if (lastCharacter == "," || lastCharacter == "-" ) {
                if isCome {
                    txtPageNumber.text?.removeLast()
//                    isCome = false
                }
                else {
                    isCome = true
                }
            }
            else {
                isCome = false
            }
        }
    }
}

extension SplitController : UITextFieldDelegate
{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
//            let MAX_LENGTH = 2
        
            let ACCEPTABLE_NUMBERS = "0123456789,-"
//            let newLength: Int = textField.text!.count + string.count - range.length
        
            let numberOnly = NSCharacterSet.init(charactersIn: ACCEPTABLE_NUMBERS).inverted
            let strValid = string.rangeOfCharacter(from: numberOnly) == nil
        
            return (strValid)
        
        
    }
    
   
    
    
}
extension SplitController : FBInterstitialAdDelegate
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

extension SplitController : GADFullScreenContentDelegate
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
