//
//  SaveIDCards.swift
//  AllScanner
//
//  Created by prachi on 11/09/23.
//

import UIKit
import GoogleMobileAds
import FBAudienceNetwork

class SaveIDCards: UIViewController {
    
    @IBOutlet weak var ImgFrontCard: UIImageView!
    @IBOutlet weak var ImgBackCard: UIImageView!
    @IBOutlet weak var btnCamera: UIButton!
    @IBOutlet weak var btnGallery: UIButton!
    
    @IBOutlet weak var btnFcamera: UIButton!
    
    @IBOutlet weak var btnFgallary: UIButton!
    let frontImage = UIImage()
    let backImage = UIImage()
    
    var MultiImages = [UIImage]()
    var WithoutCropppedImage = [UIImage]()
    var selectindex : Int = 0
    
    var folderName = ""
    
    var discardDelegate : ScanMoreDelegateProtocol?
    
    var reloaddelegate : reloadFunc?
    
    @IBOutlet weak var adContainer: UIView!
    @IBOutlet weak var adContainerHeight: NSLayoutConstraint!
    private var adView: FBAdView?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !Utility.ispremium()
        {
            SetupFaceBookBanner()
        }
        if MultiImages.indices.contains(0)
        {
            ImgFrontCard.image = MultiImages[0]
            
        }
        if MultiImages.indices.contains(1)
        {
            ImgBackCard.image = MultiImages[1]
        }
    }
   
    func SetupFaceBookBanner()
    {
        let adView = FBAdView(placementID: Fb_Banner, adSize: kFBAdSizeHeight90Banner, rootViewController: self)
         adView.frame = CGRect(x: 0, y: 0, width: 320, height: 90)
         adView.delegate = self
        adView.loadAd()
         self.adView = adView
    }
    
    override func viewDidLayoutSubviews() {
        btnCamera.layer.cornerRadius = btnCamera.frame.size.height / 2
        btnCamera.clipsToBounds = true
        btnGallery.layer.cornerRadius = btnGallery.frame.size.height / 2
        btnGallery.clipsToBounds = true
        btnFcamera.layer.cornerRadius = btnFcamera.frame.size.height / 2
        btnFcamera.clipsToBounds = true
        btnFgallary.layer.cornerRadius = btnGallery.frame.size.height / 2
        btnFgallary.clipsToBounds = true
    }
    
    @IBAction func btnCamera(_ sender: UIButton) {
        selectindex = sender.tag
        let vc = UIImagePickerController()
        vc.sourceType = .camera
        vc.allowsEditing = true
        vc.delegate = self
        present(vc, animated: true)
    }
    
    @IBAction func btnGallery(_ sender: UIButton) {
        selectindex = sender.tag
        let vc = UIImagePickerController()
        vc.sourceType = .photoLibrary
        vc.allowsEditing = true
        vc.delegate = self
        present(vc, animated: true)
    }
    
    @IBAction func btnClose(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEdit(_ sender: Any) {
         let vc = self.storyboard?.instantiateViewController(withIdentifier: ViewControllerIdentifiers.editImagesVc) as? EditImagesVC
        vc?.multiImages = MultiImages
        vc?.DiscardDelegate = discardDelegate
        vc?.withoutCroppedImages = WithoutCropppedImage
        vc?.reloaddelegate = reloaddelegate
        vc?.isEditScan = true
        vc?.folderName = folderName
        navigationController?.pushViewController(vc!, animated: true)
        
    }
    
    @IBAction func btnSave(_ sender: Any) {
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        if self.folderName == ""
        {
            self.folderName =  "i_scanner \(formate)"
        }
    Utility.createPDFFromImage(image: MultiImages, isSubmenu: true, folderName: self.folderName, vc: self) { status in
    if status
    {
        self.reloaddelegate?.refreshData()
        self.navigationController?.popToRootViewController(animated: true)
    }
}
    }
    
}

extension SaveIDCards : UINavigationControllerDelegate, UIImagePickerControllerDelegate
{
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.editedImage] as? UIImage else {
               print("No image found")
               return
           }
        if selectindex == 0
        {
            ImgFrontCard.image = image
            if MultiImages.indices.contains(0)
            {
                MultiImages[0] = image
                WithoutCropppedImage[0] = image
            }
            self.dismiss(animated: true)
        }
        else
        {
            ImgBackCard.image = image
            if MultiImages.indices.contains(1)
            
            {
                MultiImages[1] = image
                WithoutCropppedImage[1] = image
            }
            self.dismiss(animated: true)
        }
        
    }
}
extension SaveIDCards : GADBannerViewDelegate
{
    
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
            print("adViewDidReceiveAd")
            // We received an ad so lets show it
            // You could even fade in the banner if you'd like
        
        }
    
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
        adContainerHeight.constant = 0.0
    }

}

extension SaveIDCards : FBAdViewDelegate
{
    func adView(_ adView: FBAdView, didFailWithError error: Error) {
        print("Ad failed to load with error: \(error.localizedDescription)")
        let frame = { () -> CGRect in
            if #available(iOS 11.0, *) {
                return view.frame.inset(by: view.safeAreaInsets)
            } else {
                return view.frame
            }
        }()
        let viewWidth = frame.size.width
        
        let bannerView = GADBannerView()
        bannerView.adUnitID = admob_Banner
        bannerView.adSize = GADAdSizeFromCGSize(CGSize(width: 320.0, height: 90.0))
        bannerView.rootViewController = self
        bannerView.frame = CGRect(x: 0, y: 0, width: bannerView.frame.width, height: bannerView.frame.height)
        print(bannerView.frame.height, "Banner Height")
//        self.bannerHeight.constant = bannerView.frame.height
        bannerView.load(GADRequest())
        bannerView.delegate = self
        self.adContainer.subviews.forEach({$0.removeFromSuperview()})
        self.adContainer.addSubview(bannerView)
    }

    func adViewDidLoad(_ adView: FBAdView) {
      print("Ad was loaded and ready to be displayed")
      showAd()
    }

    private func showAd() {
      guard let adView = adView, adView.isAdValid else {
        return
     }
        adContainer.addSubview(adView)
    }
}
