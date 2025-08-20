//
//  MergePDFVC.swift
//  AllScanner
//
//  Created by prachi on 22/03/24.
//

import UIKit
import MobileCoreServices
import PDFKit
import SVProgressHUD
import GoogleMobileAds
import FBAudienceNetwork



class MergePDFVC: UIViewController {
    
    
    @IBOutlet weak var lblfilecount: UILabel!
    @IBOutlet weak var tblFiles: UITableView!
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    
    var rowpath : URL?
    var Arrdata = [URL]()
    var pdfPath = URL.init(string: "")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if rowpath != nil
        {
            Arrdata.append(rowpath!)
            lblfilecount.text = "\(Arrdata.count) Selected files to be merged"
        }
        setupTable()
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
    
    
    func setupTable()
    {
        self.tblFiles.register(UINib(nibName: "MergeCell", bundle: nil), forCellReuseIdentifier: "MergeCell")
        self.tblFiles.delegate = self
        self.tblFiles.dataSource = self
        
    }
    
    @IBAction func btn_back(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnAddMore(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: [kUTTypePDF] as! [String], in: .open)
        documentsPicker.delegate = self
        documentsPicker.allowsMultipleSelection = true
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnMerge(_ sender: Any) {
        if Arrdata.count > 1 {
            //Eligible to Merge
            if checkAnyPDfIsEncrypted() {
                self.showToast(message: "Don't select encrypted PDFs", requiredAction: false) {
                    
                }
            }
            else {
                if Utility.ispremium()
                {
                    mergePDFs(Urls: Arrdata)
                }
                else
                {
                    SetupFaceBookInterstitials()
                }
               
            }
        }
        else {
                    self.showToast(message: "Select Atleast Two Files", requiredAction: false) {
                
            }
        }
    }
    
    func mergePDFs(Urls:[URL]) {
        
        SVProgressHUD.show()
        
        
        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 0.5) {
        
        do {
            
            var dataArr = [Data]()
            for url in Urls {
                let data = try Data.init(contentsOf: url)
                dataArr.append(data)
            }
           
//            let dst = getDocumentsDirectory().appendingPathComponent("\(UUID.init()).pdf")
            
            let current = Utility.currentTimeStamp()
            let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(Urls[0].lastPathComponent.split(separator: ".")[0])_Merged_\(current).pdf")
            
            let finalData = self.merge(pdfs: dataArr)
            try finalData.write(to: dst, options: .atomicWrite)
            
            DispatchQueue.main.async {
            
                Utility.saveHistory(url: dst, status: "Merged")
            
            self.pdfPath = dst
            
            //Refresh Everything
          
//            self.Arrdata.removeAll()
//            self.tableView.reloadData()
//            self.updateTableviewHeight()
           
            self.showToast(message: "PDF Merged", requiredAction: true) {
               
            }
                self.dismiss(animated: true) {
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                }
            SVProgressHUD.dismiss()
                
            }
        }
        catch {
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()
            }
        }
            
        }
    }
    func merge(pdfs:[Data]) -> Data
    {
        let out = NSMutableData()
        
            UIGraphicsBeginPDFContextToData(out, .zero, nil)
       
        
        guard let context = UIGraphicsGetCurrentContext() else {
            return out as Data
        }
        
        for pdf in pdfs {
            guard let dataProvider = CGDataProvider(data: pdf as CFData), let document = CGPDFDocument(dataProvider) else { continue }
            
            for pageNumber in 1...document.numberOfPages {
                guard let page = document.page(at: pageNumber) else { continue }
                var mediaBox = page.getBoxRect(.mediaBox)
                context.beginPage(mediaBox: &mediaBox)
                context.drawPDFPage(page)
                context.endPage()
            }
        }
        
        context.closePDF()
        UIGraphicsEndPDFContext()
        
        return out as Data
    }
    func checkAnyPDfIsEncrypted() -> Bool {
        for url in Arrdata {
            let pdf = PDFDocument.init(url: url)
            if pdf!.isEncrypted {
                return true
            }
        }
        return false
    }
    
    @objc func removeFiles(_sender: UIButton)
    {
        let Buttonrow = _sender.tag
        Arrdata.remove(at: Buttonrow)
        lblfilecount.text = "\(Arrdata.count) Selected files to be merged"
        self.tblFiles.reloadData()
    }
    
    
}

extension MergePDFVC : UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Arrdata.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblFiles.dequeueReusableCell(withIdentifier: "MergeCell", for: indexPath) as! MergeCell
        cell.lblFileName.text = Arrdata[indexPath.row].lastPathComponent
        cell.imgFiles.image = UIImage(named: "icn_pdf")
        cell.icnremove.tag = indexPath.row
        cell.icnremove.addTarget(self, action: #selector(removeFiles(_sender:)), for: .touchUpInside)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 140.0
    }
    
    
}
extension MergePDFVC : UIDocumentPickerDelegate
{
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        urls.map { $0.startAccessingSecurityScopedResource() }
        
        Arrdata.append(contentsOf: urls)
        lblfilecount.text = "\(Arrdata.count) Selected files to be merged"
        self.tblFiles.reloadData()
    }
}
extension MergePDFVC : FBInterstitialAdDelegate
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

extension MergePDFVC : GADFullScreenContentDelegate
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
