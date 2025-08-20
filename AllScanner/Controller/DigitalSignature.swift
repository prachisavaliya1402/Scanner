//
//  DigitalSignature.swift
//  AllScanner
//
//  Created by prachi on 28/03/24.
//

import UIKit
import PDFKit
import PDFGenerator
import SVProgressHUD
import UberSignature
import GoogleMobileAds
import FBAudienceNetwork

class DigitalSignature: UIViewController {
    
    var rowpath : URL?
    
    @IBOutlet weak var SignatureView: UIView!
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    
    private let signatureViewController = SignatureDrawingViewController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        SignatureView.backgroundColor = UIColor.white
       
        signatureViewController.delegate = self
        addChild(signatureViewController)
        SignatureView.addSubview(signatureViewController.view)
        signatureViewController.didMove(toParent: self)
        // Do any additional setup after loading the view.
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
    
    
    
    @IBAction func btnContinue(_ sender: Any) {
        if Utility.ispremium()
        {
            AddSignatureinpdf()
        }
        else
        {
            SetupFaceBookInterstitials()
        }
       
    }
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    func AddSignatureinpdf()
    {
        let obj = SignatureView.asImage()!
        let pdfFileCount = PDFDocument.init(url: rowpath!)?.pageCount
        var imgArr = [UIImage]()
        DispatchQueue.global(qos: .background).async {
            for k in 1...pdfFileCount! {
                let img = Utility.drawPDFfromURL(url: self.rowpath!, pageIndex: k)
                if img != nil {
                    imgArr.append(img!)
                }
                else {
                    
                }
            }
            
            DispatchQueue.main.async {
                if imgArr.count > 0 {
                    var pageViews = [UIImageView]()
                    for img in imgArr {
                        let imgView = UIImageView.init(frame: CGRect.init(x: 0, y: 0, width: img.size.width, height: img.size.height))
                        imgView.image = img
                        let sig = UIImageView()
                        sig.image = obj
                        let rect = CGRect(x: img.size.width - 200 - 10, y: img.size.height - 50, width: 200, height: 35)
                        sig.frame = rect
                        imgView.addSubview(sig)
                        pageViews.append(imgView)
                
                    }
                    let current = Utility.currentTimeStamp()
                    let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(self.rowpath!.lastPathComponent.split(separator: ".")[0])_AddSignature_\(current).pdf")
                    
                    self.rowpath = dst
                    do {
                    try PDFGenerator.generate(pageViews, to: dst, dpi: .custom(0))
                        
                        Utility.saveHistory(url: dst, status: "Created")
                
                    SVProgressHUD.dismiss()
                    
                    self.showToast(message: "PDF Created", requiredAction: true) {
                        //Open PDF
    //                        self.performSegue(withIdentifier: "viewSegue", sender: nil)
                        }
                        self.dismiss(animated: true) {
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                        }

                    }
                    catch {
                        
                    }
                        
                }
                
            }
            
            
            
            
            
        }
        
        
    }
}
extension DigitalSignature: SignatureDrawingViewControllerDelegate{
    func signatureDrawingViewControllerIsEmptyDidChange(controller: SignatureDrawingViewController, isEmpty: Bool) {
        
    }
}
extension DigitalSignature : FBInterstitialAdDelegate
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

extension DigitalSignature : GADFullScreenContentDelegate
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
