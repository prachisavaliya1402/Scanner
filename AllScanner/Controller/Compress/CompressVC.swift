//
//  CompressVC.swift
//  AllScanner
//
//  Created by prachi on 17/03/24.
//

import UIKit
import PDFKit
import PDFGenerator
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork

class CompressVC: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var lblFileName: UILabel!
    @IBOutlet weak var imgFileImage: UIImageView!
    @IBOutlet weak var lblfileDate: UILabel!
    
    @IBOutlet weak var imgcompress1: UIImageView!
    @IBOutlet weak var imgcompress2: UIImageView!
    @IBOutlet weak var imgcompress3: UIImageView!
    
    
    var selectedFile = URL.init(string: "")
    var pdfPath = URL.init(string: "")
    var arrOfData = Files.init()
    var compressionindex : Int = 0
    
    var gOriginalSize = Int()
    var gCompressSize = Int()
    
    var percentage = 10
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    

    override func viewDidLoad() {
        super.viewDidLoad()
        selectedFile = arrOfData.path
        lblFileName.text = arrOfData.name
        lblfileDate.text = arrOfData.modificationDate
        imgFileImage.image = UIImage(named: "icn_pdf")
        GetOriginalCompressedFileSize(url: selectedFile!, pecentage: 10)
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
    
    func GetOriginalCompressedFileSize(url:URL,pecentage:Int)
    {
        DispatchQueue.global(qos: .background).async {
            var originalStr = String()
            var originalSize = Int()
            do {
                let resources = try url.resourceValues(forKeys:[.fileSizeKey])
                let fileSize = resources.fileSize
                originalSize = fileSize!
                self.gOriginalSize = fileSize!
                originalStr = Utility.converByteToHumanReadable(Int64(fileSize!))
                
            }
            catch {
                
            }
            //Compressed Size
            
            let pdfFileCount = PDFDocument.init(url: url)!.pageCount
            var imgArr = [UIImage]()
                for k in 1...pdfFileCount {
                    let img = Utility.drawPDFfromURL(url: self.selectedFile!, pageIndex: k)
                    if img != nil {
                        let data = img!.jpegData(compressionQuality: CGFloat(1-(Double(pecentage)/100)))
                        if data != nil {
                            let finalImg = UIImage.init(data: data!)
                            if finalImg != nil {
                                imgArr.append(finalImg!)
                            }
                        }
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
                        pageViews.append(imgView)
                    }
                    
//                    let dst = getDocumentsDirectory().appendingPathComponent("\(UUID.init()).pdf")
                    
                    let dst = URL.init(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("size.pdf")
                    
                    do {
                        try PDFGenerator.generate(pageViews, to: dst, dpi: .custom(0))
                        let compResources = try dst.resourceValues(forKeys:[.fileSizeKey])
                        let comfileSize = compResources.fileSize!
                        self.gCompressSize = comfileSize
                        let compStr = Utility.converByteToHumanReadable(Int64(comfileSize))
                        print(compStr)
                    }
                    catch {
                        
                    }
                }
                else {
                    
                }
    }
            
        }
    }
    
    @IBAction func btnCompression(_ sender: UIButton) {
        if sender.tag == 0
        {
            imgcompress1.image = UIImage(named: "sel_radio")
            imgcompress2.image = UIImage(named: "icn_unselctradio")
            imgcompress3.image = UIImage(named: "icn_unselctradio")
            percentage = 50
            GetOriginalCompressedFileSize(url: selectedFile!, pecentage: 50)
        }
        else if sender.tag == 1
        {
            imgcompress1.image = UIImage(named: "icn_unselctradio")
            imgcompress2.image = UIImage(named: "sel_radio")
            imgcompress3.image = UIImage(named: "icn_unselctradio")
            percentage = 25
            GetOriginalCompressedFileSize(url: selectedFile!, pecentage: 25)
        }
        else
        {
            imgcompress1.image = UIImage(named: "icn_unselctradio")
            imgcompress2.image = UIImage(named: "icn_unselctradio")
            imgcompress3.image = UIImage(named: "sel_radio")
            percentage = 10
            GetOriginalCompressedFileSize(url: selectedFile!, pecentage: 10)
        }
    }

    @IBAction func btnBack(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    @IBAction func btnCompressFile(_ sender: Any) {
        if Utility.ispremium()
        {
            compressPDF(pecentage: percentage )
        }
        else
        {
            SetupFaceBookInterstitials()
        }
        
    }
    
    func compressPDF(pecentage:Int) {
        SVProgressHUD.show()
        
        
        let pdfFileCount = PDFDocument.init(url: selectedFile!)?.pageCount
        var imgArr = [UIImage]()
        DispatchQueue.global(qos: .background).async {
            if self.gCompressSize > self.gOriginalSize {
                //Keep it
                let current = Utility.currentTimeStamp()
                let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(self.selectedFile!.lastPathComponent.split(separator: ".")[0])_Compressed_\(current).pdf")
                do {
                    let data = try Data.init(contentsOf: self.selectedFile!)
                    do {
                        try data.write(to: dst)
                        DispatchQueue.main.async {
                            Utility.saveHistory(url: dst, status: "Compressed")
                            SVProgressHUD.dismiss()
//                            self.sizeLbl.isHidden = true
//                            self.compTxtfield.text = ""
                            self.pdfPath = dst
                            self.showToast(message: "PDF Compressed", requiredAction: true) {
                                
                            }
                            self.dismiss(animated: true) {
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                            }
                        }
                    }
                    catch {
                        
                    }
                }
                catch {
                    
                    SVProgressHUD.dismiss()
                    
                    self.showToast(message: "Something Went Wrong", requiredAction: false) {
                        
                    }
                }
            }
            else {
                
                for k in 1...pdfFileCount! {
                    let img = Utility.drawPDFfromURL(url: self.selectedFile!, pageIndex: k)
                    if img != nil {
                        let data = img!.jpegData(compressionQuality: CGFloat(1-(Double(pecentage)/100)))
                        if data != nil {
                            let finalImg = UIImage.init(data: data!)
                            if finalImg != nil {
                                imgArr.append(finalImg!)
                            }
                        }
                        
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
                            
                            pageViews.append(imgView)
                        }
                        
                        //let dst = getDocumentsDirectory().appendingPathComponent("\(UUID.init()).pdf")
                        
                        let current = Utility.currentTimeStamp()
                        let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(self.selectedFile!.lastPathComponent.split(separator: ".")[0])_Compressed_\(current).pdf")
                        do {
                            try PDFGenerator.generate(pageViews, to: dst, dpi: .custom(0))
                            
                            Utility.saveHistory(url: dst, status: "Compressed")
                            SVProgressHUD.dismiss()
                            self.pdfPath = dst
                            self.showToast(message: "PDF Compressed", requiredAction: true) {
                            }
                            self.dismiss(animated: true) {
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                            }
                        }
                        catch {
                            SVProgressHUD.dismiss()
                            self.showToast(message: "Something Went Wrong", requiredAction: false) {
                            }
                        }
                    }
                    else {
                        SVProgressHUD.dismiss()
                        self.showToast(message: "No Pages Found", requiredAction: false) {
                            
                        }
                    }
                }
            }
        }
    }
    

}
extension CompressVC : FBInterstitialAdDelegate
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

extension CompressVC : GADFullScreenContentDelegate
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
