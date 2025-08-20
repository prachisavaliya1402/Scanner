//
//  ShowFolderVC.swift
//  AllScanner
//
//  Created by prachi on 02/03/24.
//

import UIKit
import PixelEditor
import PixelEngine
import GoogleMobileAds
import FBAudienceNetwork

class ShowFolderVC: UIViewController {
    
    
    @IBOutlet weak var lblFolderName: UITextField!
    @IBOutlet weak var collectionImages: UICollectionView!
   
    var foldername : String = ""
    var images = [UIImage]()
    var url : URL?
    var arrOfSubData = [Files].init()
    var isSelection = Bool()
    var arrOfTempData = [Files].init()
    var arrOfSubSelection:[Int] = [Int].init()
    
    
    @IBOutlet weak var adContainer: UIView!
    @IBOutlet weak var adContainerheigght: NSLayoutConstraint!
    
    private var adView: FBAdView?
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?   
    var selectedindex : Int = 0
    
    @IBOutlet weak var lblPage: UILabel!
    
    private var rotationAngle = Measurement<UnitAngle>(value: 0, unit: .degrees)
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupcollection()
        getData()
        if !Utility.ispremium()
        {
            SetupFaceBookBanner()
        }
        for i in arrOfSubData
        {
            if i.path!.pathExtension == "jpeg"{
                let image = UIImage.init(contentsOfFile: i.path!.path)!
                images.append(image)
                
            }else{
                let image = Utility.convertPDFPageToImage(page: 1, path: i.path!.path)
                images.append(image!)
            }
           
        }
        lblFolderName.text = foldername
        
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
    
    
    
    func setupcollection()
    {
        self.collectionImages.register(UINib(nibName: "DisplayImagesCollectionCell", bundle: nil), forCellWithReuseIdentifier: "DisplayImagesCollectionCell")
        self.collectionImages.delegate = self
        self.collectionImages.dataSource = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
    
    }
    
    func getData()
    {
        arrOfSubData.removeAll()
        var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(foldername)")
        do {
            let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
                                                                       includingPropertiesForKeys: nil,
                                                                       options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
            for fileURL in fileURLs {
                var fileType = true
                let timestamp = NSDate().timeIntervalSince1970
                let date = getfileCreatedDate(theFile: fileURL.path)
                let strTime = UTCToLocal(date: "\(date)")
                if fileURL.pathExtension == "" || fileURL.pathExtension.count == 0{
                    fileType = false
                } else {
                    fileType = true
                }
                let thumbnail = Utility.generatePdfThumbnail(for: fileURL, atPage: 0, collectiondata: collectionImages)
                let dic = Files()
                dic.id = Int(timestamp)
                dic.name = fileURL.lastPathComponent
                dic.modificationDate = strTime
                dic.isFile = fileType
                dic.date = Date.getFormattedDate(date: date, format: FULL_DATE)
                dic.numberOfPage = Utility.NoofFileIn(url: fileURL.path)
                dic.path = fileURL
                dic.thumbnail = thumbnail
                arrOfSubData.append(dic)
            }
            arrOfTempData = arrOfSubData
            reset()
            collectionImages.reloadData()
        } catch  { print(error) }
    }
    
    func reset(){
        arrOfSubSelection.removeAll()
        for _ in 0..<arrOfSubData.count {
            arrOfSubSelection.append(0)
        }
        //lblitemscount.text = "0 item(s) selected"
    }
    
    func getfileCreatedDate(theFile: String) -> Date {
        var theCreationDate = Date()
        do{
            let aFileAttributes = try FileManager.default.attributesOfItem(atPath: theFile) as [FileAttributeKey:Any]
            
            theCreationDate = aFileAttributes[FileAttributeKey.modificationDate] as! Date
        } catch let theError as Error {
            print("file not found \(theError)")
        }
        return theCreationDate
    }
    
    func UTCToLocal(date:String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        let dt = dateFormatter.date(from: date)
        dateFormatter.timeZone = TimeZone.current
        dateFormatter.dateFormat = "h:mm a"
        return dateFormatter.string(from: dt!) //"2020-03-06 10:51:08 +0000"
    }

    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnScanMore(_ sender: Any) {
        let Vc = self.storyboard?.instantiateViewController(withIdentifier: "CameraVC") as? CameraVC
        Vc?.folderName = foldername
        navigationController?.pushViewController(Vc!, animated: true)
    }
    
    func SavePDF()
    {
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        if self.foldername == ""
        {
            self.foldername =  "i_scanner \(formate)"
        }
        var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(foldername)")
        let FILEMANAGER                         = FileManager.default
        do {
            try FILEMANAGER.removeItem(at: documentsUrl)
        } catch let error as NSError {
            print("Unable to removw file:: \(error.debugDescription)")
        }
        Utility.createPDFFromImage(image: images, isSubmenu: true, folderName: self.foldername, vc: self) { status in
            if status
            {
                print(status)
            }
        }
    }
    
    
    
    @IBAction func btnSavePdf(_ sender: Any) {
        if Utility.ispremium()
        {
            SavePDF()
        }
        else
        {
            SetupFaceBookInterstitials()
        }
       
        
    }
    @IBAction func btnCrop(_ sender: Any) {
        let editscan = self.storyboard?.instantiateViewController(withIdentifier: "EditScanVC") as? EditScanVC
        quadimage = nil
        Scanimages = images[selectedindex]
        editscan?.cropdelegate = self
        editscan?.isCrop = true
        editscan?.indexrow = selectedindex
        editscan?.modalPresentationStyle = .fullScreen
        self.present(editscan!, animated: true)
    }
    
    
    @IBAction func btnRotate(_ sender: Any) {
        rotationAngle.value += 90
        if rotationAngle.value == 360 {
            rotationAngle.value = 0
        }
            let newimages = images[selectedindex].rotated(by: rotationAngle)
            images[selectedindex] = newimages!
            self.collectionImages.reloadData()
    }
    
    @IBAction func btnFilter(_ sender: Any) {
        var filters = [FilterColorCube]()
                    for k in 1...10 {
                        let filter = FilterColorCube.init(name: "Filter \(k)", identifier: "0", lutImage: UIImage.init(named: "LUT_M\(k)")!, dimension: 64)
                        filters.append(filter)
                    }
            let controller = PixelEditViewController.init(image: images[selectedindex], colorCubeStorage: ColorCubeStorage.init(filters: filters))
            controller.delegate = self
            let navigationController = UINavigationController(rootViewController: controller)
            navigationController.navigationBar.tintColor = UIColor.black
            navigationController.modalPresentationStyle = .overFullScreen
            self.present(navigationController, animated: true, completion: nil)
    }
    
    @IBAction func btnDelete(_ sender: Any) {
        images.remove(at: selectedindex)
        collectionImages.reloadData()
    }
}

extension ShowFolderVC : UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CollectionviewIdentifiers.DisplayImagesCell, for: indexPath) as! DisplayImagesCollectionCell
        selectedindex = indexPath.row
        cell.imgScan.image = images[indexPath.row]
     //   lblPage.text = "Page \(indexPath.row+1)/\(images.count)"
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionImages.frame.size.width, height: collectionImages.frame.size.height)
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        selectedindex = Int(scrollView.contentOffset.x) / Int(scrollView.frame.width)
          lblPage.text = "Page \((Int(scrollView.contentOffset.x) / Int(scrollView.frame.width)) + 1)/\(images.count)"
    }
}

extension ShowFolderVC : CropImageProtocolDelegate
{
    func getCropImages(cropimage: UIImage, row: Int) {
        images[selectedindex] = cropimage
        self.collectionImages.reloadData()
    }
}
extension ShowFolderVC : PixelEditViewControllerDelegate

{
    func pixelEditViewController(_ controller: PixelEditor.PixelEditViewController, didEndEditing editingStack: PixelEngine.EditingStack) {
        let image = editingStack.makeRenderer().render(resolution: .full)
        images[selectedindex] = image
        self.collectionImages.reloadData()
        self.dismiss(animated: true)
    }
    
    func pixelEditViewControllerDidCancelEditing(in controller: PixelEditor.PixelEditViewController) {
            print("Cancel") //
            self.dismiss(animated: true, completion: nil)
    }
}
extension ShowFolderVC : FBAdViewDelegate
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
extension ShowFolderVC : GADBannerViewDelegate
{
    
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
            print("adViewDidReceiveAd")
            // We received an ad so lets show it
            // You could even fade in the banner if you'd like
        
        }
    
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
        adContainerheigght.constant = 0.0
    }

}
extension ShowFolderVC : FBInterstitialAdDelegate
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

extension ShowFolderVC : GADFullScreenContentDelegate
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
