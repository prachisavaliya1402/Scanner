//
//  EditScanVC.swift
//  AllScanner
//
//  Created by prachi on 07/08/23.
//

import UIKit
import WeScan
import AVKit
import GoogleMobileAds
import FBAudienceNetwork

class EditScanVC: UIViewController {
    
    @IBOutlet weak var imgScan: UIImageView!
    @IBOutlet weak var btnScanMore: UIButton!
    @IBOutlet weak var btnSavePdf: UIButton!
    @IBOutlet weak var txtScanDocname: UITextField!
    
    @IBOutlet weak var adContainer: UIView!
    @IBOutlet weak var adContainerHeight: NSLayoutConstraint!
    
    var zoomGestureController: ZoomGestureController! = nil
    var scanmoredelegate : ScanMoreDelegateProtocol?
    var MultiScannedImages = [UIImage]()
    var withoutCroppedImages = [UIImage]()
    
    var cropdelegate : CropImageProtocolDelegate?
    var quad : Quadrilateral?
    private var previousPanPosition: CGPoint?
    private var closestCorner: CornerPosition?
    
    @IBOutlet weak var vWtopCrop: UIView!
    
    var passportdata : PassportSize?
    
    var scanType : Int = 0
    
    var indexrow : Int = 0
    private var adView: FBAdView?
    
    var folderName:String = String()
    var isSubMenu:Bool = Bool()
    var reloaddelegate : reloadFunc?
    
    var isCrop : Bool = Bool()
    lazy var quadView: QuadrilateralView = {
        let quadView = QuadrilateralView()
        quadView.editable = true
        quadView.translatesAutoresizingMaskIntoConstraints = false
        return quadView
    }()
    
    var quadViewWidthConstraint = NSLayoutConstraint()
    var quadViewHeightConstraint = NSLayoutConstraint()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !Utility.ispremium()
        {
            SetupFaceBookBanner()
        }
       
        if Scanimages != nil
        {
            if quadimage != nil
            {
               
            }
            else
            {
                self.quad = EditScanViewController.defaultQuad(forImage: Scanimages)
                quadimage = quad
            }
            
        }
        SetupQuadViewConstraint()
        
        if isCrop
        {
            vWtopCrop.isHidden = false
            btnScanMore.setTitle("Cancel", for: .normal)
            btnSavePdf.setTitle("Crop", for: .normal)
        }
        else
        {
            vWtopCrop.isHidden = true
            if scanType == 1
            {
                if MultiScannedImages.count == 0
                {
                    btnScanMore.setTitle("Back Page", for: .normal)
                }
                else
                {
                    btnScanMore.setTitle("Discard", for: .normal)
                }
                
            }
            if scanType == 3
            {
                btnScanMore.setTitle("Cancel", for: .normal)
            }
            
            btnSavePdf.setTitle("Next", for: .normal)
        }
    }
    override func viewDidLayoutSubviews() {
        self.quad = quadimage
        self.imgScan.image = Scanimages
        self.adjustQuadViewConstraints()
        self.displayQuad()
        if quadView.quad != nil
        {
            guard let img = Utility.Scannedimage(image: Scanimages, quadview: quadView.quad!, quadsize: CGSize(width: quadViewWidthConstraint.constant, height:  quadViewHeightConstraint.constant), index: 0) else {
                        return
                    }
                   croppedImages = img
        }
        let touchDown = UILongPressGestureRecognizer(target: self, action: #selector(handle(pan:)))
        touchDown.minimumPressDuration = 0
        imgScan.addGestureRecognizer(touchDown)
    }
    
    func SetupFaceBookBanner()
    {
        let adView = FBAdView(placementID: Fb_Banner, adSize: kFBAdSizeHeight90Banner, rootViewController: self)
         adView.frame = CGRect(x: 0, y: 0, width: 320, height: 90)
         adView.delegate = self
        adView.loadAd()
         self.adView = adView
    }
    
    
    @objc public func handle(pan: UIGestureRecognizer) {
        guard let drawnQuad = quadView.quad else {
            return
        }
        guard pan.state != .ended else {
            self.previousPanPosition = nil
            self.closestCorner = nil
            quadView.resetHighlightedCornerViews()
            return
        }
        
        let position = pan.location(in: quadView)
        let previousPanPosition = self.previousPanPosition ?? position
        let closestCorner = self.closestCorner ?? position.closestCornerFrom(quad: drawnQuad)
        
        let offset = CGAffineTransform(translationX: position.x - previousPanPosition.x, y: position.y - previousPanPosition.y)
        let cornerView = quadView.cornerViewForCornerPosition(position: closestCorner)
        let draggedCornerViewCenter = cornerView.center.applying(offset)
        
        quadView.moveCorner(cornerView: cornerView, atPoint: draggedCornerViewCenter)
        self.previousPanPosition = position
        self.closestCorner = closestCorner
        let scale = Scanimages.size.width / quadView.bounds.size.width
        let scaledDraggedCornerViewCenter = CGPoint(x: draggedCornerViewCenter.x * scale, y: draggedCornerViewCenter.y * scale)
        guard let zoomedImage = Scanimages.scaledImage(atPoint: scaledDraggedCornerViewCenter, scaleFactor: 2.5, targetSize: quadView.bounds.size) else {
            return
        }
        quadView.highlightCornerAtPosition(position: closestCorner, with: zoomedImage)
        guard let img = Utility.Scannedimage(image: Scanimages, quadview: self.quadView.quad!, quadsize: quadView.frame.size, index: 0) else {
            return
        }
            croppedImages = img
    }
    
    
    func displayQuad() {
        let imageSize = Scanimages.size
        let imageFrame = CGRect(origin: quadView.frame.origin, size: CGSize(width: quadViewWidthConstraint.constant, height: quadViewHeightConstraint.constant))
        let scaleTransform = CGAffineTransform.scaleTransform(forSize: imageSize, aspectFillInSize: imageFrame.size)
        let transforms = [scaleTransform]
        let transformedQuad = (quadimage?.applyTransforms(transforms))!
        quadView.drawQuadrilateral(quad: transformedQuad, animated: false)
        print(quadView)
       
        }
    func adjustQuadViewConstraints() {
        let frame = AVMakeRect(aspectRatio: Scanimages.size, insideRect: imgScan.bounds)
        quadViewWidthConstraint.constant = frame.size.width
        quadViewHeightConstraint.constant = frame.size.height
    }
    func SetupQuadViewConstraint()
    {
        self.imgScan.addSubview(self.quadView)
        quadViewWidthConstraint = quadView.widthAnchor.constraint(equalToConstant: 0.0)
        quadViewHeightConstraint = quadView.heightAnchor.constraint(equalToConstant: 0.0)
        let quadViewConstraints = [
            quadView.centerXAnchor.constraint(equalTo: self.imgScan.centerXAnchor),
            quadView.centerYAnchor.constraint(equalTo:  self.imgScan.centerYAnchor),
            quadViewWidthConstraint,
            quadViewHeightConstraint
        ]
            NSLayoutConstraint.activate(quadViewConstraints)
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
       
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnScanMore(_ sender: Any) {
        if isCrop
        {
            self.dismiss(animated: true, completion: nil)
        }
        else
        {
            if btnScanMore.title(for: .normal) == "Discard"
            {
                    MultiScannedImages.removeAll()
                    withoutCroppedImages.removeAll()
                    self.scanmoredelegate?.DiscardScanImage()
                    self.navigationController?.popViewController(animated: true)
            }
            else
            {
              if scanType == 1 || scanType == 2
                {
                  self.scanmoredelegate?.AddScanimage(img: croppedImages)
                  self.navigationController?.popViewController(animated: true)
                }
                else  if scanType == 3
                {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
       
}
   
    
    
    @IBAction func btnSavePdf(_ sender: Any) {
        if isCrop
        {
            self.cropdelegate?.getCropImages(cropimage: croppedImages, row: indexrow)
            self.dismiss(animated: true)
        }
        else
        {
            if scanType == 1
            {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SaveIDCards") as? SaveIDCards
                withoutCroppedImages.append(Scanimages)
                MultiScannedImages.append(croppedImages)
                vc?.discardDelegate = scanmoredelegate
                vc?.MultiImages = MultiScannedImages
                vc?.WithoutCropppedImage = withoutCroppedImages
                vc?.reloaddelegate = reloaddelegate
                vc?.folderName = folderName
                navigationController?.pushViewController(vc!, animated: true)
            }
            else if scanType == 3
            {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "PassportVc") as? PassportVc
                vc?.ivImg = croppedImages
                vc?.passportdata = passportdata
                navigationController?.pushViewController(vc!, animated: true)
            }
            else
            {
                withoutCroppedImages.append(Scanimages)
                MultiScannedImages.append(croppedImages)
                let vc = self.storyboard?.instantiateViewController(withIdentifier: ViewControllerIdentifiers.editImagesVc) as? EditImagesVC
                vc?.folderName = folderName
                vc?.DiscardDelegate = scanmoredelegate
                vc?.multiImages = MultiScannedImages
                vc?.withoutCroppedImages = withoutCroppedImages
                vc?.reloaddelegate = reloaddelegate
                vc?.isEditScan = true
                navigationController?.pushViewController(vc!, animated: true)
            }
            
           
        }
        
    }
}

extension EditScanVC : GADBannerViewDelegate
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

extension EditScanVC : FBAdViewDelegate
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
