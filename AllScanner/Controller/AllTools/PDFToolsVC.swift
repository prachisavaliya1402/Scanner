//
//  PDFToolsVC.swift
//  AllScanner
//
//  Created by prachi on 26/04/24.
//

import UIKit
import MobileCoreServices
import GoogleMobileAds
import FBAudienceNetwork

class PDFToolsVC: UIViewController {
    
    var selectedindex = 0
    var selecteedUrls = [URL]()
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?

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
                self.Pickupurls()
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btn_PDFToImage(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PDFToImageVC") as? PDFToImageVC
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    @IBAction func btn_ImagesToPDF(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ImagesToPDFVC") as? ImagesToPDFVC
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction func btn_ExcelToPDf(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ExcelToPDFVC") as? ExcelToPDFVC
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction func btn_TextToPDF(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TextToPDFVC") as? TextToPDFVC
        navigationController?.pushViewController(vc!, animated: true)
    }
    
   
    @IBAction func btn_ScanCode(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ScanqrbarcodeVc") as? ScanqrbarcodeVc
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction func btnWatermark(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 0
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    
    @IBAction func btnEsign(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 4
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    
    @IBAction func btnSplit(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 1
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnMergePDF(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "MergePDFVC") as? MergePDFVC
        self.present(vc!, animated: true)
    }
    
    @IBAction func btnProtectPDF(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 2
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnCompressPDF(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 3
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    
    func Pickupurls()
    {
        
        if selectedindex == 0
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddWaterMarkVC") as? AddWaterMarkVC
            vc?.rowpath = selecteedUrls[0]
            self.present(vc!, animated: true)
        }
        if selectedindex == 1
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SplitController") as? SplitController
            vc?.rowpath = selecteedUrls[0]
            self.present(vc!, animated: true)
        }
        if selectedindex == 2
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddPasswordVC") as? AddPasswordVC
            vc?.rowurl =  selecteedUrls[0]
            vc?.AddRemovepasswordIndex = 0
            self.present(vc!, animated: true)
        }
        if selectedindex == 3
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "CompressVC") as? CompressVC
            vc?.arrOfData.path = selecteedUrls[0]
            vc?.arrOfData.name = selecteedUrls[0].lastPathComponent
            vc?.arrOfData.modificationDate = Utility.currentTimeStamp()
            self.present(vc!, animated: true)
        }
        if selectedindex == 4
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "DigitalSignature") as? DigitalSignature
            vc?.rowpath = selecteedUrls[0]
            vc?.modalPresentationStyle = .fullScreen
            self.present(vc!, animated: true)
        }
       
    }
}
extension PDFToolsVC : UIDocumentPickerDelegate
{
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            urls.map { $0.startAccessingSecurityScopedResource() }
            selecteedUrls = urls
        if Utility.ispremium()
        {
            Pickupurls()
        }
        else
        {
            SetupFaceBookInterstitials()
        }
        
      
    }
 
}
extension PDFToolsVC : FBInterstitialAdDelegate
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
        Pickupurls()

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

extension PDFToolsVC : GADFullScreenContentDelegate
{
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("debug double navigation: super function", "didFailToPresentFullScreenContentWithError")
        print("Ad did fail to present full screen content.")
        Pickupurls()
    }
    
    /// Tells the delegate that the ad presented full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // self.counter = 0
        
    
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
      //  self.didTapButton()
        Pickupurls()
    }
}
