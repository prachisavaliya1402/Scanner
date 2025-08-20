//
//  HomeVC.swift
//  AllScanner
//
//  Created by Apple on 23/07/23.
//

import UIKit
import PDFKit
import PDFGenerator
import SVProgressHUD
import MobileCoreServices
import PDFKit
import GoogleMobileAds
import FBAudienceNetwork


protocol reloadFunc {
    func refreshData()
}

class HomeVC: UIViewController {
    
    
    @IBOutlet weak var tblocFiles: UITableView!
    @IBOutlet weak var btncamera: UIButton!
    @IBOutlet weak var imgNodata: UIImageView!
    
    
    var arrOfData = [Files].init()
    var pdfPath = URL.init(string: "")
    var pageWidth = CGFloat(595)
    var pageHeight = CGFloat(842)
    
    var selectedindex = 0
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    var selecteedUrls = [URL]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        SetupTable()
        NotificationCenter.default.addObserver(self, selector: #selector(self.openRenameFile), name: Notification.Name("Notificationopenrenamefile"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.DeleteFile(_:)), name: Notification.Name("Notificationdeletefile"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.AddWaterMark(_:)), name: Notification.Name("Notificationopenwatermarkfile"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.refreshfiles(_:)), name: Notification.Name("Notificationrefreshfiles"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.SplitPdf(_:)), name: Notification.Name("Notificationopensplitfile"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.AddPassword(_:)), name: Notification.Name("Notificationopenaddpassword"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.CompressPDF(_:)), name: Notification.Name("Notificationopencompress"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.MergePDF(_:)), name: Notification.Name("Notificationopenmerge"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.AddDigitalSignature(_:)), name: Notification.Name("Notificationdigitalsignature"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.OpenPremiumScreen(_:)), name: Notification.Name("NotificationopenPremium"), object: nil)
        if !Utility.ispremium()
        {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [self] in
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
                self.present(vc!, animated: true)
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
                self.Pickupurls()
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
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
    
    
    @IBAction func btnPremium(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
        self.present(vc!, animated: true)

    }
    
    
    @IBAction func btnAllFiles(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PDFToolsVC") as? PDFToolsVC
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        
        getPDFFiles()
    }
    
    @objc func OpenPremiumScreen(_ notification: NSNotification)
    {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PremiumVC") as? PremiumVC
        self.present(vc!, animated: true)
    }
    
    @objc func DeleteFile(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "DeleteController") as? DeleteController
            let result = arrOfData.filter { files in
                files.path == path
            }
            if result.count > 0
            {
                vc?.arrOfData = result[0]
            }
            self.present(vc!, animated: true)
        }
    }
    
    @objc func AddDigitalSignature(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "DigitalSignature") as? DigitalSignature
            vc?.rowpath = path
            vc?.modalPresentationStyle = .fullScreen
            self.present(vc!, animated: true)
        }
    }
    
    
    @objc func MergePDF(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "MergePDFVC") as? MergePDFVC
            vc?.rowpath = path
            vc?.modalPresentationStyle = .fullScreen
            self.present(vc!, animated: true)
        }
    }
    
    @objc func CompressPDF(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "CompressVC") as? CompressVC
            let result = arrOfData.filter { files in
                files.path == path
            }
            if result.count > 0
            {
                vc?.arrOfData = result[0]
            }
            self.present(vc!, animated: true)
        }
    }
    
    @objc func AddWaterMark(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddWaterMarkVC") as? AddWaterMarkVC
            vc?.rowpath = path
            self.present(vc!, animated: true)
        }
    }
    @objc func SplitPdf(_ notification: NSNotification)
    {
        if let path = notification.userInfo?["filepath"] as? URL {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SplitController") as? SplitController
            vc?.rowpath = path
            self.present(vc!, animated: true)
        }
    }
    @objc func refreshfiles(_ notification: NSNotification)
    {
        getPDFFiles()
       
    }
    
    @IBAction func btnNext(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "AllFilesController") as? AllFilesController
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    @objc func openRenameFile(_ notification: NSNotification)
    {
        if let name = notification.userInfo?["filename"] as? String {
            if let path = notification.userInfo?["filepath"] as? URL {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "RenameController") as? RenameController
                vc?.rowpath = path
                vc?.currentFilenmae = name
                vc?.reloaddelegate = self
                self.present(vc!, animated: true)
            }
        }
    }
    
    @objc func AddPassword(_ notification: NSNotification)
    {
        if let name = notification.userInfo?["filename"] as? String {
            if let path = notification.userInfo?["filepath"] as? URL {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddPasswordVC") as? AddPasswordVC
                vc?.rowurl = path
                vc?.AddRemovepasswordIndex = 0
                self.present(vc!, animated: true)
            }
        }
    }
    
    func SetupTable()
    {
        self.tblocFiles.register(UINib(nibName: TableCellIdentifiers.homeCell, bundle: nil), forCellReuseIdentifier: TableCellIdentifiers.homeCell)
        self.tblocFiles.delegate = self
        self.tblocFiles.dataSource = self
    
        btncamera.layer.cornerRadius = btncamera.frame.size.height / 2
        btncamera.clipsToBounds = true
    }
    
    
    @IBAction func btncamera(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(identifier: ViewControllerIdentifiers.cameraVC) as? CameraVC
        vc?.reloaddelegate = self
        navigationController?.pushViewController(vc!, animated: true)
    }
   
  
    func getPDFFiles()
    {
        SVProgressHUD.show()
        self.arrOfData.removeAll()
        var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        documentsUrl.appendPathComponent("/\(APPNAME_KEY)")
        do {
            
            let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,includingPropertiesForKeys: [URLResourceKey.contentModificationDateKey],options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
            let orderedFullPaths = fileURLs.sorted(by: { (url1: URL, url2: URL) -> Bool in
                do {
                    let values1 = try url1.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
                    let values2 = try url2.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])

                    if let date1 = values1.creationDate, let date2 = values2.creationDate {
                        return date1.compare(date2) == ComparisonResult.orderedDescending
                    }
                } catch _{

                }
                return true
            })
            for fileURL in orderedFullPaths {
                var fileType = true
                let timestamp = NSDate().timeIntervalSince1970
                let date = getfileCreatedDate(theFile: fileURL.path)
                let strTime = UTCToLocal(date: "\(date)")
                if fileURL.pathExtension == "" || fileURL.pathExtension.count == 0 {
                    fileType = false
                } else {
                    fileType = true
                }
               
                let dic = Files()
                dic.id = Int(timestamp)
                dic.name = fileURL.lastPathComponent
                dic.date = Date.getFormattedDate(date: date, format: FULL_DATE)
                dic.modificationDate = strTime
                dic.isFile = fileType
                dic.numberOfPage = Utility.NoofFileIn(url: fileURL.path)
                dic.path = fileURL
                
                if fileURL.pathExtension == "jpeg" {
                    let img = UIImage(contentsOfFile: fileURL.path)
                    dic.thumbnail = img?.getThumbnail()
//                    let thumbnail = generatePdfThumbnail(for: fileURL, atPage: 0)
//                    dic.thumbnail = thumbnail
                } else {
                    var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                    documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(fileURL.lastPathComponent)")
                    do {
                        let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
                                                                                   includingPropertiesForKeys: nil,
                                                                                   options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
                        if fileURLs.count > 0
                        {
                            let thumbnail = generatePdfThumbnail(for: fileURLs[0], atPage: 0)
                            dic.thumbnail = thumbnail
                        }
                        else
                        {
                                             let thumbnail = generatePdfThumbnail(for: fileURL, atPage: 0)
                                              dic.thumbnail = thumbnail
            //                cell.ivImage.image = UIImage(named: "img_folder")
                        }
                        dic.numberOfPage = fileURLs.count
                    }
                    catch{
                         }
                   
                }
                    arrOfData.append(dic)
                }
            let folder = arrOfData.filter { $0.isFile == false }
            let files = arrOfData.filter { $0.isFile == true }
            arrOfData = folder + files
            SVProgressHUD.dismiss()
           
            //  reset()
                if arrOfData.count == 0{
                    imgNodata.isHidden = false
            }else{
                imgNodata.isHidden = true
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = FULL_DATE
                self.arrOfData = self.arrOfData.sorted(by: { dateFormatter.date(from: $0.date!)!.compare(dateFormatter.date(from: $1.date!)!) == .orderedDescending })
                self.tblocFiles.reloadData()
               
            }
           
        } catch  { print(error) }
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
    
    func generatePdfThumbnail(for documentUrl: URL, atPage pageIndex: Int) -> UIImage? {
            var size = CGSize.init()
    //        if isListView {
            size =  CGSize(width: 70.0 , height: 100.0)
    //        }
            let thumbnailSize = size
            let pdfDocument = PDFDocument(url: documentUrl)
            let pdfDocumentPage = pdfDocument?.page(at: pageIndex)
            return pdfDocumentPage?.thumbnail(of: thumbnailSize, for: PDFDisplayBox.trimBox)
        }
    
    func checkForIllegalCharacters(string: String) -> Bool {
        let invalidCharacters = CharacterSet(charactersIn: "\\/:*?\"<>|&$%#@*()")
            .union(.newlines)
            .union(.illegalCharacters)
            .union(.controlCharacters)
        
        if string.rangeOfCharacter(from: invalidCharacters) != nil {
            print ("Illegal characters detected in file name")
            // Raise an alert here
            return true
        } else {
            return false
        }
    }
    
    @IBAction func btnScanCode(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ScanqrbarcodeVc") as? ScanqrbarcodeVc
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    @objc func MoreAction(_sender: UIButton)
    {
        let rowdata = arrOfData[_sender.tag]
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SavePDFVC") as? SavePDFVC
        vc?.arrOfData = arrOfData
        vc?.buttonrow = _sender.tag
        self.present(vc!, animated: true)
    }
   
    @objc func ShareDoc(_sender: UIButton)
    {
        let rowdata = arrOfData[_sender.tag]
        if rowdata.path?.pathExtension == "pdf" || rowdata.path?.pathExtension == "jpeg"
        {
            let activityViewController = UIActivityViewController(activityItems: [rowdata.path], applicationActivities: nil)
            self.present(activityViewController, animated: true, completion: nil)
        }
        else
        {
            var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(rowdata.name!)")
            do {
                let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
                                                                           includingPropertiesForKeys: nil,
                                                                           options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
                
                var images = [UIImage]()
                var pages = [UIView]()
                let dst = Utility.getDocumentsDirectory().appendingPathComponent("Save Pdf_\(rowdata.name!).pdf")
               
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
                                self.pdfPath = dst
                                DispatchQueue.main.async {
                                    SVProgressHUD.dismiss()
                                }
                                let activityViewController = UIActivityViewController(activityItems: [dst], applicationActivities: nil)
                                self.present(activityViewController, animated: true, completion: nil)
                            }
                    }
                    
                }
                else
                {
                    let activityViewController = UIActivityViewController(activityItems: [dst], applicationActivities: nil)
                    self.present(activityViewController, animated: true, completion: nil)
                }
            } catch  { print(error) }
        }
        
    }
    
    
    @IBAction func btn_WaterMArk(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 0
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnompress(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 3
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    
    
    @IBAction func btnSignPDF(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 4
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnAddPassword(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 2
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnMergePDf(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "MergePDFVC") as? MergePDFVC
        self.present(vc!, animated: true)
    }

    
    @IBAction func btnSplitPDf(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        selectedindex = 1
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
}

extension HomeVC : UITableViewDelegate , UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrOfData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblocFiles.dequeueReusableCell(withIdentifier: TableCellIdentifiers.homeCell) as! DisplayDocTableCell
        let data = arrOfData[indexPath.row]
        cell.lblTitle.text = data.name
        cell.lblDate.text = data.modificationDate
        cell.btnShare.tag = indexPath.row
        cell.btnShare.addTarget(self, action: #selector(ShareDoc(_sender:)), for: .touchUpInside)
        cell.btnMore.tag = indexPath.row
        cell.btnMore.addTarget(self, action: #selector(MoreAction(_sender:)), for: .touchUpInside)
        if arrOfData[indexPath.row].path?.pathExtension == "pdf"
        {
            cell.imgPDF.image = UIImage(named: "icn_pdf")
            
        }
        else
        {
            cell.imgPDF.image = data.thumbnail
        }
        
        cell.lblpage.text = "\(String(describing: data.numberOfPage ?? 0))"
        
//        var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
//        documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(data.name!)")
//        do {
//            let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsUrl,
//                                                                       includingPropertiesForKeys: nil,
//                                                                       options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
//            if fileURLs.count > 0
//            {
//                let thumbnail = generatePdfThumbnail(for: fileURLs[0], atPage: 0)
//                cell.imgPDF.image = thumbnail
//            }
//            else
//            {
////                cell.ivImage.image = UIImage(named: "img_folder")
//            }
//            cell.lblpage.text = "\(fileURLs.count)"
//        }
//        catch{
//
//        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if arrOfData[indexPath.row].path?.pathExtension == "pdf"
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ViewpdfController") as? ViewpdfController
            vc?.pdfPath = arrOfData[indexPath.row].path!
            navigationController?.pushViewController(vc!, animated: true)
        }
        else
        {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ShowFolderVC") as? ShowFolderVC
            vc?.foldername = arrOfData[indexPath.row].name!
            navigationController?.pushViewController(vc!, animated: true)
        }
        
      
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 140.0
    }
}
extension HomeVC : reloadFunc
{
    func refreshData() {
            getPDFFiles()
    }
}

extension HomeVC : UIDocumentPickerDelegate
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
extension HomeVC : FBInterstitialAdDelegate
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

extension HomeVC : GADFullScreenContentDelegate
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
