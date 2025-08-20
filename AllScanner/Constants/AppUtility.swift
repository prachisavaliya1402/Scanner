//
//  AppUtility.swift
//  AllScanner
//
//  Created by prachi on 07/08/23.
//

import Foundation
import WeScan
import PDFGenerator
import PDFKit
import Reachability
import PDFKit
import Toast_Swift

class Utility
{
    
    class func checkInternet() -> Bool {
        let networkReachability: Reachability = Reachability.forInternetConnection();
        let networkStatus : NetworkStatus = networkReachability.currentReachabilityStatus();
        if (networkStatus.rawValue == 0) {
            return false;
        } else {
            return true;
        }
    }
    
    class func popBack(_ nb: Int, vc:UIViewController) {
        if let viewControllers: [UIViewController] = vc.navigationController?.viewControllers {
            guard viewControllers.count < nb else {
                vc.navigationController?.popToViewController(viewControllers[viewControllers.count - nb], animated: true)
                return
            }
        }
    }
   
    class func ispremium() -> Bool
    {
        if testing
        {
            return true
        }
        else
        {
            if let expiresDate = Usedefault.string(forKey: expiredate)
            {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                    let expire = formatter.date(from: expiresDate)
                    if Date() > expire!
                    {
                        return false
                    }
                    else
                    {
                        return true
                    }
               
            }
            else
            {
                return false
            }
        }
      
    }
   
    class func generatePdfThumbnail(for documentUrl: URL, atPage pageIndex: Int, collectiondata: UICollectionView) -> UIImage? {
        var size = CGSize.init()
        size = CGSize(width: (collectiondata.frame.size.width / 2) - 5 , height: ((collectiondata.frame.size.width / 2) + 50) - 5)
        let thumbnailSize = size
        let pdfDocument = PDFDocument(url: documentUrl)
        let pdfDocumentPage = pdfDocument?.page(at: pageIndex)
        return pdfDocumentPage?.thumbnail(of: thumbnailSize, for: PDFDisplayBox.trimBox)
    }
    
    class func createPDFFromImage(image: [UIImage], isSubmenu: Bool, folderName:String, vc:UIViewController , completion: (Bool) -> ())
    {
        URL.createFolder(name: folderName)
        for i in 0..<image.count
        {
           
            let pdfData = NSMutableData()
            let imgView = UIImageView.init(image: image[i])
            let imageRect = CGRect(x: 0, y: 0, width: image[i].size.width, height: image[i].size.height)
            UIGraphicsBeginPDFContextToData(pdfData, imageRect, nil)
            UIGraphicsBeginPDFPage()
            let context = UIGraphicsGetCurrentContext()
            imgView.layer.render(in: context!)
            UIGraphicsEndPDFContext()
            var name = ""
            let date = Date()
            let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
            if isSubmenu {
                name = "\(APPNAME_KEY)/\(folderName)/"+"\(formate)\(i).pdf"
            } else {
                name = "\(APPNAME_KEY)/"+"\(formate)\(i).pdf"
         }
            let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last
            let path = dir?.appendingPathComponent(name)
            do {
                try pdfData.write(to: path!, options: NSData.WritingOptions.atomic)
                print("PDF Saved")
                vc.view.makeToast("PDF Saved")
                if i == image.count - 1
                {
                    completion(true)
                }
            } catch {
                print(error.localizedDescription)
                completion(false)
            }
        }
        }
    //draw image from url
    class func drawPDFfromURL(url: URL, pageIndex:Int) -> UIImage? {
        guard let document = CGPDFDocument(url as CFURL) else { return nil }
        guard let page = document.page(at: pageIndex) else { return nil }

        let pageRect = page.getBoxRect(.mediaBox)
        let renderer = UIGraphicsImageRenderer(size: pageRect.size)
        let img = renderer.image { ctx in
            UIColor.white.set()
            ctx.fill(pageRect)

            ctx.cgContext.translateBy(x: 0.0, y: pageRect.size.height)
            ctx.cgContext.scaleBy(x: 1.0, y: -1.0)

            ctx.cgContext.drawPDFPage(page)
        }

        return img
    }

    
    class func saveImage(with image: UIImage, isSubmenu: Bool, size:String, folderName:String, Width:Double, Height:Double) -> URL? {
        let ivImage = self.resizeImage(image: image, Width: Width, Height: Height)
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        var name = ""
        if isSubmenu {
            name = "\(APPNAME_KEY)/\(folderName)/"+"\(size) \(formate).jpeg"
            
        } else {
            name = "\(APPNAME_KEY)/"+"\(size) \(formate).jpeg"
        }
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last
        let path = dir?.appendingPathComponent(name)
        do {
            let imgData = ivImage.jpegData(compressionQuality: 0.1)
            try imgData!.write(to: path!, options: NSData.WritingOptions.atomic)
            return path
        } catch {
            print("error catched")
            return nil
        }
    }
    
    class func currentTimeStamp() -> String {
        return String(Int(Date().timeIntervalSince1970))
    }
    
    class func resizeImage(image: UIImage, Width:Double, Height:Double) -> UIImage {
        let W = 300.0/2.54 * (Width/10.0)
        let H = 300.0/2.54 * (Height/10.0)
        
        let newSize = CGSize(width: W,  height: H)
        let rect = CGRect(x: 0.0, y: 0.0, width: W, height: H)
    
        // Actually do the resizing to the rect using the ImageContext stuff
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage!
    }
    class func shareImage(with image: UIImage, size:String, Width:Double, Height:Double) -> URL? {
        let ivImage = self.resizeImage(image: image, Width: Width, Height: Height)
        let date = Date()
        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
        let name = "\(size) \(formate).jpg"
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last
        let path = dir?.appendingPathComponent(name)
        do {
            let imgData = ivImage.jpegData(compressionQuality: 0.1)
            try imgData!.write(to: path!, options: NSData.WritingOptions.atomic)
            return path
        } catch {
            print("error catched")
            return nil
        }
    }
    class  func NoofFileIn(url: String) -> Int? {
         do {
             let contents = try FileManager.default.contentsOfDirectory(atPath: url)
             return contents.count
         } catch let _ {
             return nil
         }
     }
    
    class func convertPDFPageToImage(page:Int, path:String) -> UIImage? {
        do {
            let pdfdata = try NSData(contentsOfFile: path, options: NSData.ReadingOptions.init(rawValue: 0))
            
            let pdfData = pdfdata as CFData
            let provider:CGDataProvider = CGDataProvider(data: pdfData)!
            let pdfDoc:CGPDFDocument = CGPDFDocument(provider)!
            let pdfPage:CGPDFPage = pdfDoc.page(at: page)!
            var pageRect:CGRect = pdfPage.getBoxRect(.mediaBox)
            pageRect.size = CGSize(width:pageRect.size.width, height:pageRect.size.height)
            
            UIGraphicsBeginImageContext(pageRect.size)
            let context:CGContext = UIGraphicsGetCurrentContext()!
            context.saveGState()
            context.translateBy(x: 0.0, y: pageRect.size.height)
            context.scaleBy(x: 1.0, y: -1.0)
            context.concatenate(pdfPage.getDrawingTransform(.mediaBox, rect: pageRect, rotate: 0, preserveAspectRatio: true))
            context.drawPDFPage(pdfPage)
            context.restoreGState()
            let pdfImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!
            UIGraphicsEndImageContext()
            return pdfImage
        }
        catch {
            return nil
        }
    }
    
    class func Scannedimage(image: UIImage, quadview: Quadrilateral, quadsize: CGSize, index:Int) -> UIImage?
 {
    let quad = quadview
    let ciImage = CIImage(image: image)
    let cgOrientation = CGImagePropertyOrientation(image.imageOrientation)
    let orientedImage = ciImage?.oriented(forExifOrientation: Int32(cgOrientation.rawValue))
    let scaledQuad = quad.scale(quadsize, image.size)
    //        Cropped Image
    var cartesianScaledQuad = scaledQuad.toCartesian(withHeight: (image.size.height))
    cartesianScaledQuad.reorganize()
    let filteredImage = orientedImage!.applyingFilter("CIPerspectiveCorrection", parameters: [
        "inputTopLeft": CIVector(cgPoint: cartesianScaledQuad.bottomLeft),
        "inputTopRight": CIVector(cgPoint: cartesianScaledQuad.bottomRight),
        "inputBottomLeft": CIVector(cgPoint: cartesianScaledQuad.topLeft),
        "inputBottomRight": CIVector(cgPoint: cartesianScaledQuad.topRight)
        ])
    let croppedImage = UIImage.from(ciImage: filteredImage)
    // Enhanced Image
    let enhancedImage = filteredImage.applyingAdaptiveThreshold()?.withFixedOrientation()
    let enhancedScan = enhancedImage.flatMap { ImageScannerScan(image: $0) }
    let results = ImageScannerResults(detectedRectangle: scaledQuad, originalScan: ImageScannerScan(image: image), croppedScan: ImageScannerScan(image: croppedImage), enhancedScan: enhancedScan!)
    return results.croppedScan.image
    }
  
    class func getDocumentsDirectory() -> URL {
        
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentsDirectory = paths[0]
        return documentsDirectory
    }
    
    class func colorWithHexString(hexString: String) -> UIColor {
        var colorString = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        colorString = colorString.replacingOccurrences(of: "#", with: "").uppercased()

        print(colorString)
        let alpha: CGFloat = 1.0
        let red: CGFloat = colorComponentFrom(colorString: colorString, start: 0, length: 2)
        let green: CGFloat = colorComponentFrom(colorString: colorString, start: 2, length: 2)
        let blue: CGFloat = colorComponentFrom(colorString: colorString, start: 4, length: 2)
        let color = UIColor(red: red, green: green, blue: blue, alpha: alpha)
        return color
    }
    
   class func colorComponentFrom(colorString: String, start: Int, length: Int) -> CGFloat {

        let startIndex = colorString.index(colorString.startIndex, offsetBy: start)
        let endIndex = colorString.index(startIndex, offsetBy: length)
        let subString = colorString[startIndex..<endIndex]
        let fullHexString = length == 2 ? subString : "\(subString)\(subString)"
        var hexComponent: UInt32 = 0

        guard Scanner(string: String(fullHexString)).scanHexInt32(&hexComponent) else {
            return 0
        }
        let hexFloat: CGFloat = CGFloat(hexComponent)
        let floatValue: CGFloat = CGFloat(hexFloat / 255.0)
        print(floatValue)
        return floatValue
    }
    
    class func converByteToHumanReadable(_ bytes:Int64) -> String {
        let formatter:ByteCountFormatter = ByteCountFormatter()
        formatter.countStyle = .binary
        return formatter.string(fromByteCount: Int64(bytes))
    }

   
    class func saveHistory(url:URL, status: String) {
        if let historyArr = UserDefaults.standard.array(forKey: "history") as? [[String:Any]] {
            var tempArr = historyArr
            
            var dateStr = ""
            if url.creation != nil {
                let date = url.creation!
                let formatter = DateFormatter()
                formatter.dateFormat = "EE, MMM dd hh:mm aa"
                dateStr = formatter.string(from: date)
            }
            
            let dict = ["url": url.absoluteString, "status": status, "date": dateStr] as [String : Any]
            tempArr.insert(dict, at: 0)
            UserDefaults.standard.setValue(tempArr, forKey: "history")
            UserDefaults.standard.synchronize()
        }
        else {
            
            var dateStr = ""
            if url.creation != nil {
                let date = url.creation!
                let formatter = DateFormatter()
                formatter.dateFormat = "EE, MMM dd hh:mm aa"
                dateStr = formatter.string(from: date)
            }
            
            let dict = ["url": url.absoluteString, "status": status, "date": dateStr] as [String : Any]
            UserDefaults.standard.setValue([dict], forKey: "history")
            UserDefaults.standard.synchronize()
        }
    }
    
}
