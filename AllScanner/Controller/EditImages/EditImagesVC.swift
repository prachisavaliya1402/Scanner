//
//  EditImagesVC.swift
//  AllScanner
//
//  Created by prachi on 14/08/23.
//

import UIKit
import PixelEditor
import PixelEngine
import GoogleMobileAds
import FBAudienceNetwork

class EditImagesVC: UIViewController {
        
    @IBOutlet weak var collectionImages: UICollectionView!
    @IBOutlet weak var lblPageNo: UILabel!
    @IBOutlet weak var btnscanMore: UIButton!
    @IBOutlet weak var btnSavePDF: UIButton!
    
    @IBOutlet weak var adContainer: UIView!
    @IBOutlet weak var adContainerHeight: NSLayoutConstraint!
    
    private var rotationAngle = Measurement<UnitAngle>(value: 0, unit: .degrees)
    private var adView: FBAdView?
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    
    var multiImages = [UIImage]()
    var withoutCroppedImages = [UIImage]()
    var folderName:String = String()
    var isSubMenu:Bool = Bool()
    
    var reloaddelegate : reloadFunc?
    
    var isEditScan : Bool = Bool()
    
    var indexrow : Int = 0
    var selectedindex : Int = 0
    
    var selecttype : Int = 0
    
    var DiscardDelegate : ScanMoreDelegateProtocol?
    
 override func viewDidLoad() {
        super.viewDidLoad()
     if !Utility.ispremium()
     {
         SetupFaceBookBanner()
     }
    
       btnscanMore.setTitle("Discard", for: .normal)
        setupView()
    }
    
    func setupView()
    {
        self.collectionImages.register(UINib(nibName: CollectionviewIdentifiers.DisplayImagesCell, bundle: nil), forCellWithReuseIdentifier: CollectionviewIdentifiers.DisplayImagesCell)
        self.collectionImages.delegate = self
        self.collectionImages.dataSource = self
        lblPageNo.layer.cornerRadius = 10.0
        lblPageNo.clipsToBounds = true
    }
    
    func SetupFaceBookBanner()
    {
        let adView = FBAdView(placementID: Fb_Banner, adSize: kFBAdSizeHeight90Banner, rootViewController: self)
         adView.frame = CGRect(x: 0, y: 0, width: 320, height: 90)
         adView.delegate = self
        adView.loadAd()
         self.adView = adView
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
                self.SavePDF()
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        if isEditScan
        {
            Utility.popBack(2, vc: self)
        }
        else
        {
            Utility.popBack(3, vc: self)
        }
    }
    
    
    @IBAction func btn_ActionScanMore(_ sender: Any) {
        if isEditScan
        {
            self.DiscardDelegate?.DiscardScanImage()
            Utility.popBack(3, vc: self)
        }
        else
        {
            self.DiscardDelegate?.DiscardScanImage()
            Utility.popBack(3, vc: self)
        }
    }
    
    func SavePDF()
    {
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        if self.folderName == ""
        {
            self.folderName =  "i_scanner \(formate)"
        }
    Utility.createPDFFromImage(image: multiImages, isSubmenu: true, folderName: self.folderName, vc: self) { status in
    if status
    {
        self.reloaddelegate?.refreshData()
        self.navigationController?.popToRootViewController(animated: true)
    }
}
    }
    
    
    @IBAction func btn_ActionSavePDF(_ sender: Any) {
        if Utility.ispremium()
        {
            SavePDF()
        }
        else
        {
            SetupFaceBookInterstitials()
        }
      
    }
    
}


//MARK:- UIButton Action
extension EditImagesVC
{

    @IBAction func btn_ActionCrop(_ sender: Any) {
        let editscan = self.storyboard?.instantiateViewController(withIdentifier: "EditScanVC") as? EditScanVC
        quadimage = nil
        Scanimages = withoutCroppedImages[indexrow]
        editscan?.cropdelegate = self
        editscan?.isCrop = true
        editscan?.indexrow = indexrow
        editscan?.modalPresentationStyle = .fullScreen
        self.present(editscan!, animated: true)
    }
    
   
    @IBAction func btn_Rotate(_ sender: Any) {
        rotationAngle.value += 90
        if rotationAngle.value == 360 {
            rotationAngle.value = 0
        }
            let newimages = multiImages[selectedindex].rotated(by: rotationAngle)
            multiImages[selectedindex] = newimages!
            self.collectionImages.reloadData()
       
    }
    
    
    @IBAction func btn_actionFilter(_ sender: Any) {
        var filters = [FilterColorCube]()
                    for k in 1...10 {
                        let filter = FilterColorCube.init(name: "Filter \(k)", identifier: "0", lutImage: UIImage.init(named: "LUT_M\(k)")!, dimension: 64)
                        filters.append(filter)
                    }
        
            let controller = PixelEditViewController.init(image: multiImages[selectedindex], colorCubeStorage: ColorCubeStorage.init(filters: filters))
                    
                    controller.delegate = self
                    let navigationController = UINavigationController(rootViewController: controller)
                    navigationController.navigationBar.tintColor = UIColor.black
                    navigationController.modalPresentationStyle = .overFullScreen
                    self.present(navigationController, animated: true, completion: nil)
    }
    
    
    @IBAction func btn_ActionDelete(_ sender: Any) {
        self.popupAlert(title: "Delete", message: "Are You sure want to delete?", actionTitles: ["ok","cancel"], actions:[
                    {action1 in
                        
                        self.multiImages.remove(at: self.indexrow)
                        self.withoutCroppedImages.remove(at: self.indexrow)
                        self.collectionImages.reloadData()
                        
                        //action for first btn click
                    },
                    {action2 in
                        //action for third btn click
                    }, nil])
    }
    
}

extension EditImagesVC : UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return multiImages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CollectionviewIdentifiers.DisplayImagesCell, for: indexPath) as! DisplayImagesCollectionCell
        selectedindex = indexPath.row
        cell.imgScan.image = multiImages[indexPath.row]
      //  lblPageNo.text = "Page \(indexPath.row+1)/\(multiImages.count)"
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionImages.frame.size.width, height: collectionImages.frame.size.height)
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
         indexrow = Int(scrollView.contentOffset.x) / Int(scrollView.frame.width)
          lblPageNo.text = "Page \((Int(scrollView.contentOffset.x) / Int(scrollView.frame.width)) + 1)/\(multiImages.count)"
    }
}
extension EditImagesVC : CropImageProtocolDelegate
{
    func getCropImages(cropimage: UIImage, row: Int) {
        multiImages[row] = cropimage
        self.collectionImages.reloadData()
    }
}
extension EditImagesVC : PixelEditViewControllerDelegate

{
    func pixelEditViewController(_ controller: PixelEditor.PixelEditViewController, didEndEditing editingStack: PixelEngine.EditingStack) {
        let image = editingStack.makeRenderer().render(resolution: .full)
        multiImages[selectedindex] = image
        self.collectionImages.reloadData()
        self.dismiss(animated: true)
    }
    
    func pixelEditViewControllerDidCancelEditing(in controller: PixelEditor.PixelEditViewController) {
        print("Cancel") //
        self.dismiss(animated: true, completion: nil)
    }
    
    
}
extension EditImagesVC : GADBannerViewDelegate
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

extension EditImagesVC : FBAdViewDelegate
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
extension EditImagesVC : FBInterstitialAdDelegate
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
       SavePDF()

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

extension EditImagesVC : GADFullScreenContentDelegate
{
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("debug double navigation: super function", "didFailToPresentFullScreenContentWithError")
        print("Ad did fail to present full screen content.")
        SavePDF()
    }
    
    /// Tells the delegate that the ad presented full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // self.counter = 0
        
    
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
      //  self.didTapButton()
        SavePDF()
    }
}
