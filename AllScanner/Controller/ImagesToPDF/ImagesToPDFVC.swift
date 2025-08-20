//
//  ImagesToPDFVC.swift
//  AllScanner
//
//  Created by prachi on 26/04/24.
//

import UIKit
import TLPhotoPicker
import PixelEditor
import PixelEngine
import PDFGenerator
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork

class ImagesToPDFVC: UIViewController,TLPhotosPickerViewControllerDelegate {

    @IBOutlet weak var collectionImages: UICollectionView!
    @IBOutlet weak var stkEditImage: UIStackView!
    @IBOutlet weak var btnclose: UIButton!
    @IBOutlet weak var lblImageCOunt: UILabel!
    @IBOutlet weak var vwCompression: UIView!
    @IBOutlet weak var txtCompression: UITextField!
    var margin = ["top": 0, "bottom" : 0, "right": 0, "left": 0]
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    var contentMode = UIImageView.ContentMode.scaleAspectFit
    var pdfPath = URL.init(string: "")
    var batchImageArr = [UIImage]()
    var fileSelected = false
    var imageSelectedIndex = 0
        
        var pageWidth = CGFloat(595)
        var pageHeight = CGFloat(842)
        
        var PDFCreated = false
        
        override func viewDidLoad() {
            super.viewDidLoad()
            collectionImages.delegate = self
            collectionImages.dataSource = self
            txtCompression.layer.borderColor = UIColor.black.cgColor
            txtCompression.layer.borderWidth = 1.0
            txtCompression.layer.cornerRadius = 10.0
            btnclose.layer.cornerRadius = btnclose.frame.size.height / 2
            btnclose.clipsToBounds = true
            collectionImages.delegate = self
            collectionImages.dataSource = self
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
        
   
        
        @IBAction func btn_SelectImages(_ sender: Any) {
            let vc = TLPhotosPickerViewController()
            var configure = TLPhotosPickerConfigure()
            configure.allowedVideo = false
            configure.allowedVideoRecording = false
            vc.configure = configure
            vc.delegate = self
            self.present(vc, animated: true, completion: nil)
        }
        
        
        @IBAction func btnCreatePDF(_ sender: Any) {
            if Utility.ispremium()
            {
                SVProgressHUD.setBackgroundColor(.black)
                SVProgressHUD.setForegroundColor(UIColor.white)
                SVProgressHUD.show(withStatus: "Creating PDF...")
                var pages = [UIView]()
                for k in 0..<self.batchImageArr.count {
                    let cView = UIView(frame: CGRect(x: 0.0,y: 0, width: self.pageWidth, height: self.pageHeight))
                    cView.backgroundColor = .white
                    let topMargin = self.margin["top"]!
                    let bottomMargin = self.margin["bottom"]!
                    let rightMargin = self.margin["right"]!
                    let leftMargin = self.margin["left"]!
                    let imgView = UIImageView.init(frame: CGRect.init(x: CGFloat(leftMargin), y: CGFloat(topMargin), width: cView.frame.width - CGFloat(rightMargin + leftMargin), height: cView.frame.height - CGFloat(bottomMargin + topMargin)))
                    imgView.contentMode = self.contentMode
                    imgView.layer.borderWidth = 1.0
                    imgView.layer.borderColor = UIColor.black.cgColor
                    imgView.image = batchImageArr[k]
                    cView.addSubview(imgView)
                    let pageNumberLbl = UILabel.init(frame: CGRect.init(x: 0, y: cView.frame.height - 40, width: cView.frame.width, height: 40))
                    pageNumberLbl.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
                    pageNumberLbl.textColor = UIColor.black
                    pageNumberLbl.textAlignment = .center
                    //X number of style
                    pageNumberLbl.text = "\(k + 1)"
                    
                    
                    cView.addSubview(pageNumberLbl)
                    pages.append(cView)
                }
                let current = Utility.currentTimeStamp()
                
                let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/Images_to_PDF_\(current).pdf")
                do
                {
                    try PDFGenerator.generate(pages, to: dst, dpi: .custom(0))
                    
                    self.pdfPath = dst
                    Utility.saveHistory(url: dst, status: "Created")
                    self.showToast(message: "PDF Created", requiredAction: true) {
                        //Open PDF
                        // self.performSegue(withIdentifier: "viewSegue", sender: nil)
                    }
                    
                }
                catch (let e) {
                    SVProgressHUD.dismiss()
                    print(e)
                }
                SVProgressHUD.dismiss()
                batchImageArr.removeAll()
                collectionImages.reloadData()
                fileSelected = false
                lblImageCOunt.text = "0 Images Selected"
            }
            else
            {
                SetupFaceBookInterstitials()
            }
        }
        
        @IBAction func btnClose(_ sender: Any) {
            stkEditImage.isHidden = true
        }
    
    
    @IBAction func btnCancelCompression(_ sender: Any) {
        stkEditImage.isHidden = true
        vwCompression.isHidden = true
    }
    
        @IBAction func btnApplyCompression(_ sender: Any) {
            let value = Int(self.txtCompression.text!) ?? 0
           let newimage = UIImage.init(data: self.batchImageArr[imageSelectedIndex].jpegData(compressionQuality: CGFloat(value/100))!)!
            batchImageArr[imageSelectedIndex] = newimage
            stkEditImage.isHidden = true
            vwCompression.isHidden = true
            self.showToast(message: "Compression Added", requiredAction: false) {
                
            }
        }
    
        @IBAction func btnback(_ sender: Any) {
            navigationController?.popViewController(animated: true)
        }
        
        func dismissPhotoPicker(withTLPHAssets: [TLPHAsset]) {
            if withTLPHAssets.count > 0 {
                fileSelected = true
                PDFCreated = false
                pageWidth = CGFloat(595)
                pageHeight = CGFloat(842)
                contentMode = UIImageView.ContentMode.scaleAspectFit
               
                let images = withTLPHAssets
                for img in images {
                    batchImageArr.append(img.fullResolutionImage!)
                }
                collectionImages.reloadData()
                lblImageCOunt.text = "\(batchImageArr.count) Images Selected"
                
                self.showToast(message: "Images Added", requiredAction: false) {
                    
                }
            }
        }
    
    
    @IBAction func btnCompress(_ sender: Any) {
        vwCompression.isHidden = false
        stkEditImage.isHidden = true
    }
    
    @IBAction func btnEditImages(_ sender: Any) {
        var filters = [FilterColorCube]()
                    for k in 1...10 {
                        let filter = FilterColorCube.init(name: "Filter \(k)", identifier: "0", lutImage: UIImage.init(named: "LUT_M\(k)")!, dimension: 64)
                        filters.append(filter)
                    }
        
            let controller = PixelEditViewController.init(image: batchImageArr[imageSelectedIndex], colorCubeStorage: ColorCubeStorage.init(filters: filters))
                    
                    controller.delegate = self
                    let navigationController = UINavigationController(rootViewController: controller)
                    navigationController.navigationBar.tintColor = UIColor.black
                    navigationController.modalPresentationStyle = .overFullScreen
                    self.present(navigationController, animated: true, completion: nil)
    }
    
    
    @IBAction func btnclose(_ sender: Any) {
        stkEditImage.isHidden = true
    }
    
}
extension ImagesToPDFVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
           return batchImageArr.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionImages.dequeueReusableCell(withReuseIdentifier: "ImagesCollectioncell", for: indexPath) as! ImagesCollectioncell
        cell.img.image = batchImageArr[indexPath.row]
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
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if stkEditImage.isHidden
        {
            stkEditImage.isHidden = false
            imageSelectedIndex = indexPath.row
        }
    }
}
extension ImagesToPDFVC : PixelEditViewControllerDelegate

{
    func pixelEditViewController(_ controller: PixelEditor.PixelEditViewController, didEndEditing editingStack: PixelEngine.EditingStack) {
        let image = editingStack.makeRenderer().render(resolution: .full)
        batchImageArr[imageSelectedIndex] = image
        stkEditImage.isHidden = true
        self.collectionImages.reloadData()
        self.dismiss(animated: true)
    }
    
    func pixelEditViewControllerDidCancelEditing(in controller: PixelEditor.PixelEditViewController) {
        print("Cancel") //
        self.dismiss(animated: true, completion: nil)
    }
    
    
}
extension ImagesToPDFVC : FBInterstitialAdDelegate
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

extension ImagesToPDFVC : GADFullScreenContentDelegate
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
