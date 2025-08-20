//
//  PassportVc.swift
//  AllScanner
//
//  Created by prachi on 28/09/23.
//

import UIKit
import Photos

class PassportVc: UIViewController {
    
    @IBOutlet weak var ivImage: UIImageView!
    @IBOutlet weak var lblSize: UILabel!
    
    var passportdata : PassportSize?
    var folderName:String = String()
    var ivImg:UIImage = UIImage()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        lblSize.text = passportdata?.Size
        let w = 300.0/2.54 * ((passportdata?.Width!)!/10.0)
        let h = 300.0/2.54 * ((passportdata?.Height!)!/10.0)
        
        ivImage.image = Utility.resizeImage(image: ivImg, Width: w, Height: h)
        // Do any additional setup after loading the view.
    }
    
 
    @IBAction func btnback(_ sender: Any) {
        
    }

    @IBAction func btnShare(_ sender: Any) {
        let data = passportdata
        let w = 300.0/2.54 * ((data?.Width!)!/10.0)
        let h = 300.0/2.54 * ((data?.Height!)!/10.0)
        
        let url = Utility.shareImage(with: ivImg, size: (data?.Size!)!, Width: w, Height: h)
        let activityViewController = UIActivityViewController(activityItems: [url!], applicationActivities: nil)
        
        //avoiding to crash on iPad
        if let popoverController = activityViewController.popoverPresentationController {
            popoverController.sourceRect = CGRect(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2, width: 0, height: 0)
            popoverController.sourceView = self.view
            popoverController.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        }
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    @IBAction func btnSave(_ sender: Any) {
        let data = passportdata
        let w = 300.0/2.54 * ((data?.Width!)!/10.0)
        let h = 300.0/2.54 * ((data?.Height!)!/10.0)
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        if self.folderName == ""
        {
            self.folderName =  "i_scanner \(formate)"
        }
        let ivImage = Utility.resizeImage(image: ivImg, Width: w, Height: h)
      
        UIImageWriteToSavedPhotosAlbum(ivImg, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
       
    }
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
           if let error = error {
               // we got back an error!
               let ac = UIAlertController(title: "Save error", message: error.localizedDescription, preferredStyle: .alert)
               ac.addAction(UIAlertAction(title: "OK", style: .default))
               present(ac, animated: true)
           } else {
               let ac = UIAlertController(title: "Saved!", message: "Your altered image has been saved to your photos.", preferredStyle: .alert)
               ac.addAction(UIAlertAction(title: "ok", style: .default, handler: { action in
                   Utility.popBack(3, vc: self)
               }))
               present(ac, animated: true)
           }
       }
}
