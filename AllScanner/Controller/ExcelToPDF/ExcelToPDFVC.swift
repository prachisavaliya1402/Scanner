//
//  ExcelToPDFVC.swift
//  AllScanner
//
//  Created by prachi on 26/04/24.
//

import UIKit
import MobileCoreServices
import SimplePDF
import PDFKit
import WebKit
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork

class ExcelToPDFVC: UIViewController, UIDocumentPickerDelegate, WKNavigationDelegate {
    
    
    @IBOutlet weak var btnExcel: UIButton!
    @IBOutlet weak var lblFIleSelected: UILabel!
    
    var pageWidth = CGFloat(595)
    var pageHeight = CGFloat(842)
    let optionsArr = ["Set Password"]
    let optionImageArr = ["passwordprotect"]
    var fileselected = false
    var pdfPath = URL.init(string: "")
    var selectedFile = URL.init(string: "")
    
    let webView = WKWebView()
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    override func viewDidLoad() {
        super.viewDidLoad()
     
    }
    
    @IBAction func btnback(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btn_SelectExcel(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypeSpreadsheet] as! [String], in: .open)
        documentsPicker.delegate = self
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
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
        
    
    @IBAction func btnCreatePDF(_ sender: Any) {
        if Utility.ispremium()
        {
            if selectedFile != nil {
                DispatchQueue.main.async {
                    self.createPDF(fileUrl: self.selectedFile!)
                }
            }
            else
            {
                self.showToast(message: "No file selected", requiredAction: false) {
                    
                }
            }
        }
       else
        {
           SetupFaceBookInterstitials()
       }
        
    }
    func createPDF(fileUrl: URL) {
        fileUrl.startAccessingSecurityScopedResource()

        webView.frame = CGRect.init(x: 0, y: 0, width: pageWidth, height: pageHeight)
        webView.navigationDelegate = self
        webView.loadFileURL(fileUrl, allowingReadAccessTo: fileUrl)
        webView.isHidden = true
        self.view.addSubview(webView)

    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        fileselected = true
        let selectedUrl = urls[0]
        selectedFile = selectedUrl
        lblFIleSelected.text = "EXCEL FILE : \(selectedUrl.lastPathComponent.uppercased())"
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.removeFromSuperview()
//        let dst = getDocumentsDirectory().appendingPathComponent("\(UUID.init()).pdf")
        
        SVProgressHUD.setBackgroundColor(.black)
        SVProgressHUD.setForegroundColor(UIColor.white)
        SVProgressHUD.show(withStatus: "Creating PDF...")
        
        let current = Utility.currentTimeStamp()
        let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(selectedFile!.lastPathComponent.split(separator: ".")[0])_Excel_to_PDF_\(current).pdf")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let render = UIPrintPageRenderer()
                render.addPrintFormatter(webView.viewPrintFormatter(), startingAtPageAt: 0)
            
                let page = CGRect(x: 0, y: 40, width: webView.frame.size.width, height: webView.frame.size.height - 80) // take the size of the webView
                let printable = page.insetBy(dx: 0, dy: 0)
                render.setValue(NSValue(cgRect: page), forKey: "paperRect")
                render.setValue(NSValue(cgRect: printable), forKey: "printableRect")

                // 4. Create PDF context and draw
                let pdfData = NSMutableData()
                UIGraphicsBeginPDFContextToData(pdfData, CGRect.zero, nil)
                for i in 1...render.numberOfPages {

                    UIGraphicsBeginPDFPage();
                    let bounds = UIGraphicsGetPDFContextBounds()
                    render.drawPage(at: i - 1, in: bounds)
                }
                UIGraphicsEndPDFContext();
                let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]

                print(documentsPath)

            
            
            pdfData.write(toFile: dst.path, atomically: true)
            self.fileselected = false
            self.lblFIleSelected.text = "No File Selected"
            
            self.pdfPath = dst
                
                Utility.saveHistory(url: dst, status: "Created")
            
                self.showToast(message: "PDF Created", requiredAction: true) {
              
                }
                
                SVProgressHUD.dismiss()
            
            
        }
    }
   
    
}
extension ExcelToPDFVC : FBInterstitialAdDelegate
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

extension ExcelToPDFVC : GADFullScreenContentDelegate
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
