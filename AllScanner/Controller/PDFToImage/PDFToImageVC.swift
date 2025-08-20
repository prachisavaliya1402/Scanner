//
//  PDFToImageVC.swift
//  AllScanner
//
//  Created by prachi on 26/04/24.
//

import UIKit
import MobileCoreServices
import PDFKit
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork

class PDFToImageVC: UIViewController {
    

    @IBOutlet weak var lblFileSelected: UILabel!
    @IBOutlet weak var collectionImages: UICollectionView!
    var selectedFile = URL.init(string: "")
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    var imagesArr = [UIImage]()
    let group = DispatchGroup()
    
    var fileSelected = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionImages.delegate = self
        collectionImages.dataSource = self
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
    
    @IBAction func btnSelectPDF(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
   

    @IBAction func btnCreatePDF(_ sender: Any) {
        if fileSelected
        {
            self.imagesArr.removeAll()
            SVProgressHUD.setBackgroundColor(.black)
            SVProgressHUD.setForegroundColor(.white)
            SVProgressHUD.show(withStatus: "Fetching Images...")
            selectedFile?.startAccessingSecurityScopedResource()
            let pdfFileCount = PDFDocument.init(url: selectedFile!)?.pageCount
            var imgArr = [UIImage]()
            DispatchQueue.global(qos: .background).async {
                for k in 1...pdfFileCount! {
                    let img = Utility.drawPDFfromURL(url: self.selectedFile!, pageIndex: k)
                    if img != nil {
                        imgArr.append(img!)
                    }
                    else {
                        
                    }
                }
                
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    if imgArr.count > 0 {
                        
                      
                        self.imagesArr = imgArr
                        self.lblFileSelected.text = "We have found \(self.imagesArr.count) Images. You can share or save images to Gallery"
                    }
                    else {
                        self.showToast(message: "No Images Found", requiredAction: false) {
                            
                        }
                    }
                    
                    self.collectionImages.reloadData()
                }
            }


        }
        else
        {
            self.showToast(message: "No file selected", requiredAction: false) {
                
            }
        }
    }
    
    @IBAction func btnShareImages(_ sender: UIButton) {
        if Utility.ispremium()
        {
            let objectsToShare = imagesArr
            let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)
            
            if let presenter = activityVC.popoverPresentationController {
              presenter.sourceView = sender
              presenter.sourceRect = sender.bounds
              
            }
            
            self.present(activityVC, animated: true, completion: nil)
        }
        else
        {
            SetupFaceBookInterstitials()
        }
        
    }
    
    
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveGallary(_ sender: Any) {
        
        if Utility.ispremium()
        {
            SVProgressHUD.show(withStatus: "Saving..")
            for img in imagesArr {
                group.enter()
                UIImageWriteToSavedPhotosAlbum(img, self, #selector(saveError), nil)
                
            }
            
            group.notify(queue: .main) {
                SVProgressHUD.dismiss()
                self.showToast(message: "Images Saved Successfully", requiredAction: false) {
                    
                }
            }
        }
        else
        {
            SetupFaceBookInterstitials()
        }
        
       
    }
    
    @objc func saveError(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
            print("Save finished!")
        group.leave()
    }
    
}

extension PDFToImageVC : UIDocumentPickerDelegate
{
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        let selectedUrl = urls[0]
        selectedUrl.startAccessingSecurityScopedResource()
        
        let pdf = PDFDocument.init(url: selectedUrl)
        if pdf!.isEncrypted {
            //Encrypted file
            self.showToast(message: "Encrypted file can't be proceed", requiredAction: false) {
                
            }
        }
        else {
            fileSelected = true
            selectedFile = selectedUrl
            lblFileSelected.text = "1 File Selected"
            imagesArr.removeAll()
            collectionImages.reloadData()
        }
        
        
    }
    
}
extension PDFToImageVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
           return imagesArr.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionImages.dequeueReusableCell(withReuseIdentifier: "ImagesCollectioncell", for: indexPath) as! ImagesCollectioncell
        cell.img.image = imagesArr[indexPath.row]
        cell.img.layer.borderWidth = 1.0
        cell.img.layer.cornerRadius = 8.0
        cell.img.clipsToBounds = true
        cell.img.layer.borderColor = UIColor.black.cgColor
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionImages.frame.size.width / 4, height: collectionImages.frame.size.width / 4)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
         return 0
    }
}
extension PDFToImageVC : FBInterstitialAdDelegate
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

extension PDFToImageVC : GADFullScreenContentDelegate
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
