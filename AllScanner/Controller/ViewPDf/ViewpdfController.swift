//
//  ViewpdfController.swift
//  AllScanner
//
//  Created by prachi on 05/03/24.
//

import UIKit
import WebKit

class ViewpdfController: UIViewController {
    
    
    @IBOutlet weak var vwWeb: WKWebView!
    var pdfPath = URL.init(string: "")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        vwWeb.loadFileURL(pdfPath!, allowingReadAccessTo: pdfPath!)
        // Do any additional setup after loading the view.
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
}
