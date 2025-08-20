//
//  SavePDFVC.swift
//  AllScanner
//
//  Created by prachi on 11/03/24.
//

import UIKit
import SVProgressHUD
import PDFGenerator
import MobileCoreServices
import PDFKit
import GoogleMobileAds
import FBAudienceNetwork


class SavePDFVC: UIViewController {
    

    @IBOutlet weak var vwMain: UIView!
    @IBOutlet weak var vwDismiss: UIView!
    @IBOutlet weak var vwSavePDF: UIView!
    @IBOutlet weak var vwAddwatermark: UIView!
    @IBOutlet weak var vwSignature: UIView!
    @IBOutlet weak var vwSplit: UIView!
    @IBOutlet weak var vwMerge: UIView!
    @IBOutlet weak var vwProtect: UIView!
    @IBOutlet weak var vwCompress: UIView!
    @IBOutlet weak var vwRename: UIView!
    @IBOutlet weak var vwDelete: UIView!
    
    @IBOutlet weak var vwMAinHeight: NSLayoutConstraint!
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    var arrOfData = [Files].init()
    var buttonrow : Int = 0
    var pageWidth = CGFloat(595)
    var pageHeight = CGFloat(842)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let rowdata = arrOfData[buttonrow]
        if rowdata.path?.pathExtension != "pdf" && rowdata.path?.pathExtension != "jpeg"
        {
            vwAddwatermark.isHidden = true
            vwSignature.isHidden = true
            vwSplit.isHidden = true
            vwMerge.isHidden = true
            vwProtect.isHidden = true
            vwCompress.isHidden = true
            vwMAinHeight.constant = 240
         }
        if rowdata.path?.pathExtension == "pdf"
        {
            vwMAinHeight.constant = 600
            vwAddwatermark.isHidden = false
            vwSignature.isHidden = false
            vwSplit.isHidden = false
            vwMerge.isHidden = false
            vwProtect.isHidden = false
            vwCompress.isHidden = false
            vwSavePDF.isHidden = true
        }
        
        if rowdata.path?.pathExtension == "jpeg"
        {
            vwMAinHeight.constant = 240
            vwAddwatermark.isHidden = true
            vwSignature.isHidden = true
            vwSplit.isHidden = true
            vwMerge.isHidden = true
            vwProtect.isHidden = true
            vwCompress.isHidden = true
            vwSavePDF.isHidden = true
            
        }
        
        
        
        
            vwMain.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
            let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture))
            swipeDown.direction = .down
            self.vwDismiss.addGestureRecognizer(swipeDown)
    }
    
    
    @IBAction func btn_DigitalSignature(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationdigitalsignature"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btn_AddWaterMark(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopenwatermarkfile"), object: nil, userInfo: nameDataDict)
        }
    }
    

    @objc func respondToSwipeGesture(gesture: UIGestureRecognizer) {

        if let swipeGesture = gesture as? UISwipeGestureRecognizer {
            switch swipeGesture.direction {
            case .right:
                print("Swiped right")
            case .down:
                self.dismiss(animated: true)
            case .left:
                print("Swiped left")
            case .up:
                print("Swiped up")
            default:
                break
            }
        }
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
                self.dismiss(animated: true) { [self] in
                   
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "NotificationopenPremium"), object: nil, userInfo: nil)
                }
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
    }
    
    func Checkfileexist() -> Bool
    {
        let rowdata = arrOfData[buttonrow]
        if rowdata.path?.pathExtension != "pdf" || rowdata.path?.pathExtension != "jpeg"
        {
            var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(rowdata.name!)")
            do {
                let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
                                                                           includingPropertiesForKeys: nil,
                                                                           options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
                var images = [UIImage]()
                var pages = [UIView]()
                let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(rowdata.name!).pdf")
                
                if !FileManager.default.fileExists(atPath: dst.absoluteString) {
                    return true
                }
                else
                {
                    return false
                }
                
            } catch  {
                print(error)
            }
        }
        return false
    }
        
        func CreatePDF()
        {
            SVProgressHUD.show()
            let rowdata = arrOfData[buttonrow]
            if rowdata.path?.pathExtension != "pdf" || rowdata.path?.pathExtension != "jpeg"
            {
                var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(rowdata.name!)")
                do {
                    let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
                                                                               includingPropertiesForKeys: nil,
                                                                               options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
                    
                    var images = [UIImage]()
                    var pages = [UIView]()
                    let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(rowdata.name!).pdf")
                    if !FileManager.default.fileExists(atPath: dst.absoluteString) {
                        for fileURL in fileURLs {
                            DispatchQueue.main.async {
                                SVProgressHUD.show(withStatus: "Creating PDF...")
                            }
                            let image = Utility.convertPDFPageToImage(page: 1, path: fileURL.path)
                            let cView = UIView(frame: CGRect(x: 0.0,y: 0, width: self.pageWidth, height: self.pageHeight))
                            cView.backgroundColor = .white
                            let imgView = UIImageView.init(frame: CGRect.init(x: CGFloat(0), y: CGFloat(0), width: cView.frame.width - CGFloat(0 + 0), height: cView.frame.height - CGFloat(0 + 0)))
                            imgView.contentMode = .scaleAspectFit
                            imgView.layer.borderWidth = 1.0
                            imgView.image = image
                            cView.addSubview(imgView)
                            let pageNumberLbl = UILabel.init(frame: CGRect.init(x: 0, y: cView.frame.height - 40, width: cView.frame.width, height: 40))
                            pageNumberLbl.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
                            pageNumberLbl.textColor = UIColor.black
                            pageNumberLbl.textAlignment = .center
                            cView.addSubview(pageNumberLbl)
                            pages.append(cView)
                            if pages.count == fileURLs.count
                            {
                                let date = Date()
                                let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
                                try PDFGenerator.generate(pages, to: dst, dpi: .custom(0))
                                DispatchQueue.main.async {
                                    SVProgressHUD.dismiss()
                                }
                                let NEWPATH = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(rowdata.name!).pdf")
                                do
                                {
                                    try FileManager.default.moveItem(atPath: dst.path, toPath: NEWPATH.path)
                                    SVProgressHUD.dismiss()
                                    DispatchQueue.main.async {
                                        self.dismiss(animated: true) {
                                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                                        }
                                    }
                                    

                                }
                                catch  { print(error) }
                            }
                        }
                    }
                    else
                    {
                        let date = Date()
                        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
                        let NEWPATH = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(rowdata.name!).pdf")
                        do
                        {
                            try FileManager.default.moveItem(atPath: dst.path, toPath: NEWPATH.path)
                            SVProgressHUD.dismiss()
                            DispatchQueue.main.async {
                                self.dismiss(animated: true) {
                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                                }
                            }
                        }
                        catch  { print(error) }
                    }
                } catch  { print(error) }
            }
        }
    
    
    @IBAction func btnActionMargePDF(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopenmerge"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btnSavePDF(_ sender: Any) {
        if Utility.ispremium()
        {
            CreatePDF()
        }
        else
        {
            
            SetupFaceBookInterstitials()
        }
        
    }
    
    @IBAction func btnRename(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopenrenamefile"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btnCompressPDF(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopencompress"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btnAddPassword(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopenaddpassword"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btnAddWatermark(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopenwatermarkfile"), object: nil, userInfo: nameDataDict)
        }
    }
    
    @IBAction func btnSplitPDf(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationopensplitfile"), object: nil, userInfo: nameDataDict)
        }
    }
    
    
    @IBAction func btnDelete(_ sender: Any) {
        self.dismiss(animated: true) { [self] in
            let nameDataDict:[String: Any] = ["filename": arrOfData[buttonrow].name!,"filepath": arrOfData[buttonrow].path!]
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationdeletefile"), object: nil, userInfo: nameDataDict)
        }
        
       
    }
    
    
}
extension SavePDFVC : FBInterstitialAdDelegate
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
        self.dismiss(animated: true) { [self] in
           
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "NotificationopenPremium"), object: nil, userInfo: nil)
        }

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

extension SavePDFVC : GADFullScreenContentDelegate
{
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("debug double navigation: super function", "didFailToPresentFullScreenContentWithError")
        print("Ad did fail to present full screen content.")
        self.dismiss(animated: true) { [self] in
           
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "NotificationopenPremium"), object: nil, userInfo: nil)
        }
    }
    
    /// Tells the delegate that the ad presented full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // self.counter = 0
        
    
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
      //  self.didTapButton()
        self.dismiss(animated: true) { [self] in
           
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "NotificationopenPremium"), object: nil, userInfo: nil)
        }
    }
}
