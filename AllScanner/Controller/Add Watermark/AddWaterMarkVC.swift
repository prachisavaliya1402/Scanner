//
//  AddWaterMarkVC.swift
//  AllScanner
//
//  Created by prachi on 14/03/24.
//

import UIKit
import SVProgressHUD
import PDFKit
import PDFGenerator
import GoogleMobileAds
import FBAudienceNetwork


class AddWaterMarkVC: UIViewController {
    
    
    @IBOutlet weak var txtWaterMark: UITextField!
    @IBOutlet weak var vwMain: UIView!
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    var rowpath : URL?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        vwMain.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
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
    
    
    func AddWaterMark()
    {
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
                    
                    let waterLbl = UILabel()
                        waterLbl.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
                    waterLbl.textAlignment = .center
                    waterLbl.frame = imgView.frame
                    waterLbl.text = self.txtWaterMark.text
                        waterLbl.transform = CGAffineTransform.init(rotationAngle: CGFloat(CGFloat.pi)/4.0)
                    
                        waterLbl.font = UIFont.init(name: "Inter-Bold", size: 64)
                    
                    imgView.addSubview(waterLbl)
                        pageViews.append(imgView)
                        
                    }
                    let current = Utility.currentTimeStamp()
                    
                    
                    let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(self.rowpath!.lastPathComponent.split(separator: ".")[0])_Watermarked_\(current).pdf")
                    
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
                else {
                    self.showToast(message: "No Pages Found", requiredAction: false) {
                        
                    }
                }
                
            }
        }
            
    }
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnContiue(_ sender: Any) {
        if Utility.ispremium()
        {
            AddWaterMark()
        }
        else
        {
           SetupFaceBookInterstitials()
        }
       
    }
    

}
extension AddWaterMarkVC : FBInterstitialAdDelegate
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

extension AddWaterMarkVC : GADFullScreenContentDelegate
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
