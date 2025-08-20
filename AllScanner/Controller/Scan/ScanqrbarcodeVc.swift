//
//  ScanqrbarcodeVc.swift
//  AllScanner
//
//  Created by prachi on 04/03/24.
//

import UIKit
import SimplePDF
import PDFGenerator

class ScanqrbarcodeVc: UIViewController {
    
    @IBOutlet weak var btnqrcode: UIButton!
    @IBOutlet weak var btnbarcode: UIButton!
    @IBOutlet weak var vwqr: UIView!
    @IBOutlet weak var vwbarcode: UIView!
    
    var pageWidth = CGFloat(595)
    var pageHeight = CGFloat(842)
    
    var scannerType = Int()
    
    var pdfPath = URL.init(string: "")
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(Output(noti:)), name: NSNotification.Name(rawValue: "scan"), object: nil)
    }
    @objc func Output(noti:Notification) {
        let dict = noti.userInfo as! [String:Any]
        let outputStr = dict["text"] as! String
        let img = dict["image"] as! UIImage
        createPDF(str: outputStr, img: img)
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    func createPDF(str:String, img:UIImage) {
        let current = Utility.currentTimeStamp()
        let dst = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/Qrbarcode_to_PDF_\(current).pdf")
        
        let paperSize = CGSize(width: pageWidth, height: pageHeight)
//        let pdf = SimplePDF(pageSize: paperSize, pageMargin: 0, backgrondColor: colorWithHexString(hexString: "#ffffff"))
        
        let pdf = SimplePDF.init(pageSize: paperSize, pageMarginLeft: 50, pageMarginTop: 50, pageMarginBottom: 50, pageMarginRight: 50)
        
        pdf.setContentAlignment(.center)
        pdf.addHorizontalSpace(50)
//        pdf.addHorizontalSpace(50)
        pdf.addText(str, font: UIFont.systemFont(ofSize: 20), textColor: UIColor.black)
        
        pdf.addLineSpace(50)
        pdf.addHorizontalSpace(-100)
        pdf.addImage(img)
        
        let pdfData = pdf.generatePDFdata()
        
        
        try! pdfData.write(to: dst, options: .atomicWrite)
        pdfPath = dst
        Utility.saveHistory(url: dst, status: "Created")
        print(pdfPath)
        self.showToast(message: "PDF Created", requiredAction: true) {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ViewpdfController") as? ViewpdfController
            vc?.pdfPath = self.pdfPath
            self.present(vc!, animated: true)
        }
    }
    
    @IBAction func btnQrcode(_ sender: Any) {
        let scanner = self.storyboard?.instantiateViewController(withIdentifier: "ScannerVC") as? ScannerVC
        scanner?.scannerType = 0
        navigationController?.pushViewController(scanner!, animated: true)
    }
    
    
    @IBAction func btnBarcode(_ sender: Any) {
        let scanner = self.storyboard?.instantiateViewController(withIdentifier: "ScannerVC") as? ScannerVC
        scanner?.scannerType = 1
        navigationController?.pushViewController(scanner!, animated: true)
        
    }
    
   
}
