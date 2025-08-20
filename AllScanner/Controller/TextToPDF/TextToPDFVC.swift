//
//  TextToPDFVC.swift
//  AllScanner
//
//  Created by prachi on 27/04/24.
//

import UIKit
import MobileCoreServices
import SVProgressHUD
import SimplePDF
import PDFKit
import GoogleMobileAds
import FBAudienceNetwork

class TextToPDFVC: UIViewController , UIDocumentPickerDelegate{
    
    
    
    @IBOutlet weak var lblFileCount: UILabel!
    @IBOutlet weak var btnFontSize: UIButton!
    @IBOutlet weak var btnFontFamily: UIButton!
    @IBOutlet weak var vwopenFeatures: UIView!
    @IBOutlet weak var vwFontSize: UIView!
    @IBOutlet weak var vwFontFamily: UIView!
    @IBOutlet weak var tblViewFonts: UITableView!
    var pdfPath = URL.init(string: "")
   
    @IBOutlet weak var txtFontSize: UITextField!
    var selectedFile = URL.init(string: "")
    var pageWidth = CGFloat(595)
    var pageHeight = CGFloat(842)
    var FontSize = 25
    var selectedFontName = "TIMES NEW ROMAN"
    var fontsList:[Any] = [Any]()
    var selectedIndex = 0
    var isFileSelected = false
    var selectedcolor = UIColor.black
    
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblViewFonts.delegate = self
        tblViewFonts.dataSource = self
        GetFonts()
        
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
    
    func GetFonts()
    {
        if let path = Bundle.main.path(forResource: "Fonts", ofType: "json") {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                let jsonResult = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves)
                if let jsonResult = jsonResult as? Dictionary<String, AnyObject>, let fonts = jsonResult["Fonts"] as? [Any] {
                    fontsList = fonts
                    tblViewFonts.reloadData()
                }
            } catch let error as Error {
                print("Failed",error.localizedDescription)
            }
        } else{
            print("")
        }
    }
    

    @IBAction func btnSelectTextFile(_ sender: Any) {
        let documentsPicker = UIDocumentPickerViewController(documentTypes: ["public.text"], in: .open)
        documentsPicker.delegate = self
        documentsPicker.allowsMultipleSelection = false
        documentsPicker.modalPresentationStyle = .fullScreen
        self.present(documentsPicker, animated: true, completion: nil)
    }
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        
        //Refresh Everything on selecting new fil
        
        isFileSelected = true
        let selectedUrl = urls[0]
        selectedFile = selectedUrl
        
        lblFileCount.text = "1 File Selected"
    }
    
    @IBAction func btnCreatePDF(_ sender: Any) {
        if Utility.ispremium()
        {
            if selectedFile != nil {
                CreatePDFs(fileUrl: selectedFile!)
            }
            else
            {
                self.showToast(message: "Text File Not Selected", requiredAction: false) {
                    
                }
            }
        }
        else
        {
            SetupFaceBookInterstitials()
        }
        
    }
    
    @IBAction func btnFontSize(_ sender: Any) {
        if isFileSelected
        {
            vwopenFeatures.isHidden = false
            vwFontFamily.isHidden = true
            vwFontSize.isHidden = false
        }
        else
        {
            self.showToast(message: "Text File Not Selected", requiredAction: false) {
                
            }
        }
       
        
    }
    
    @IBAction func btnFontFamily(_ sender: Any) {
        
        if isFileSelected
        {
            vwopenFeatures.isHidden = false
            vwFontFamily.isHidden = false
            vwFontSize.isHidden = true
        }
        else
        {
            self.showToast(message: "Text File Not Selected", requiredAction: false) {
                
            }
        }
       
    }
    
    
    func CreatePDFs(fileUrl: URL)
    {
        SVProgressHUD.setBackgroundColor(.black)
        SVProgressHUD.setForegroundColor(UIColor.white)
        SVProgressHUD.show(withStatus: "Creating PDF...")
        DispatchQueue.global(qos: .background).async {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                do
                {
                    let content = try String.init(contentsOfFile: fileUrl.path, encoding: .utf8)
                    let current = Utility.currentTimeStamp()
                    let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(fileUrl.lastPathComponent.split(separator: ".")[0])_Text_to_PDF_\(current).pdf")
                    let paperSize = CGSize(width: self.pageWidth, height: self.pageHeight)
                    let pdf = SimplePDF(pageSize: paperSize, pageMargin: 30.0)
                
                
                    pdf.addText(content, font: UIFont(name: self.selectedFontName, size: CGFloat(self.FontSize))!, textColor: self.selectedcolor)
                    let pdfData = pdf.generatePDFdata()
                    do
                    {
                        try! pdfData.write(to: dst, options: .atomicWrite)
                        Utility.saveHistory(url: dst, status: "Created")
                            self.pdfPath = dst
                            self.isFileSelected = false
                            self.showToast(message: "PDF Created", requiredAction: true) {
                           
                        }
                        self.isFileSelected = false
                        self.lblFileCount.text = "0 File Selected"
                    }
                    catch
                    {
                        
                    }
                }
                catch
                {
                    SVProgressHUD.dismiss()
                    self.showToast(message: "you don’t have permission to view it", requiredAction: false) {
                        
                    }
                }
               
                
            }
        }
    }
   
    
    @IBAction func btnFontColor(_ sender: Any) {
        if isFileSelected
        {
            let picker = UIColorPickerViewController()

            // Setting the Initial Color of the Picker
            picker.selectedColor = .black
            // Setting Delegate
            picker.delegate = self

            // Presenting the Color Picker
            self.present(picker, animated: true, completion: nil)
        }
        else
        {
            self.showToast(message: "Text File Not Selected", requiredAction: false) {
                
            }
        }
       
    }
    
    @IBAction func btnCancel(_ sender: Any) {
        vwopenFeatures.isHidden = true
    }
    
    @IBAction func btnFontFamilyDone(_ sender: Any) {
        btnFontFamily.setTitle("Font Family: \(selectedFontName)", for: .normal)
        vwopenFeatures.isHidden = true
    }
    
    @IBAction func btnFontSizeDone(_ sender: Any) {
        
        if FontSize <= 8
        {
            self.showToast(message: "Font Size Should be More than 8", requiredAction: false) {
                
            }
        }
        else
        {
            FontSize = Int(self.txtFontSize.text!) ?? 0
            btnFontSize.setTitle("Font Size: \(FontSize)", for: .normal)
            vwopenFeatures.isHidden = true
        }
    }
    
    
    @IBAction func btn_SetFontFamilyDEfault(_ sender: UIButton) {
        if sender.isSelected
        {
            let dic = fontsList[selectedIndex] as! [String: Any]
            selectedFontName = dic["PostScript"] as! String
        }
        else
        {
            selectedFontName = "TIMES NEW ROMAN"
        }
        
    }
    
    @IBAction func btn_SetFontSizeDefault(_ sender: UIButton) {
        if !sender.isSelected
        {
            sender.isSelected = true
            FontSize = 25
            txtFontSize.text = "25"
        }
        else
        {
            sender.isSelected = false
            if txtFontSize.text != ""
            {
                FontSize = Int(self.txtFontSize.text!) ?? 0
            }
            else
            {
                FontSize = 25
            }
            
        }
        
        
    }
    
    
    
}
extension TextToPDFVC : UITableViewDelegate, UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return fontsList.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FontFamilyCell", for: indexPath) as! FontFamilyCell
        let dic = fontsList[indexPath.row] as! [String: Any]
        let fontName = dic["PostScript"] as! String
        cell.lblFontName.text = fontName
        if indexPath.row == selectedIndex
        {
            cell.btnSelectFont.isSelected = true
        }
        else
        {
            cell.btnSelectFont.isSelected = false
        }
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60.0
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let dic = fontsList[indexPath.row] as! [String: Any]
        selectedIndex = indexPath.row
        selectedFontName = dic["PostScript"] as! String
        self.tblViewFonts.reloadData()
    }
}

extension TextToPDFVC: UIColorPickerViewControllerDelegate {
    
    //  Called once you have finished picking the color.
    func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
        selectedcolor = viewController.selectedColor
        
    }
    
    //  Called on every color selection done in the picker.
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        selectedcolor = viewController.selectedColor
    }
}
extension TextToPDFVC : FBInterstitialAdDelegate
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

extension TextToPDFVC : GADFullScreenContentDelegate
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
