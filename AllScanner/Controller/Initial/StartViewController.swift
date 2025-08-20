//
//  StartViewController.swift
//  AllScanner
//
//  Created by Apple on 22/07/23.
//

import UIKit

class StartViewController: UIViewController {
    
    
    @IBOutlet weak var clPageView: UICollectionView!
    @IBOutlet weak var pagecontrol: UIPageControl!
    @IBOutlet weak var btnSkip: UIButton!
    @IBOutlet weak var btnNext: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    func setup()
    {
            self.clPageView.delegate = self
            self.clPageView.dataSource = self
            pagecontrol.hidesForSinglePage = true
    }
    
    override func viewDidLayoutSubviews() {
        btnNext.layer.cornerRadius = btnNext.frame.size.height / 2
        btnNext.clipsToBounds = true
        btnSkip.layer.cornerRadius = btnSkip.frame.size.height / 2
        btnSkip.clipsToBounds = true
    }
    
    @IBAction func btnSkip(_ sender: Any) {
        
    }
    
    @IBAction func btnNext(_ sender: Any) {
        let visibleItems: NSArray = self.clPageView.indexPathsForVisibleItems as NSArray
           let currentItem: IndexPath = visibleItems.object(at: 0) as! IndexPath
           let nextItem: IndexPath = IndexPath(item: currentItem.item + 1, section: 0)
                  if nextItem.row < 3 {
               self.clPageView.scrollToItem(at: nextItem, at: .left, animated: true)
                    
           }
    }
}
//MARK:- CollectionView Delegate and CollectionView Datasource
extension StartViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 3
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StartCell", for: indexPath) as! StartCell
        cell.imgstart.image = UIImage(named: "img_pageview")
        if indexPath.row == 0
        {
            cell.lbltitle.text = "Scan all your documents quickly and easily"
        }else if indexPath.row == 1
        {
            cell.lbltitle.text = "You can also edit and customize scan results"
        }
        else
        {
            cell.lbltitle.text = "Organize your documents with ProScan now!"
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellwidth = collectionView.frame.size.width
        let cellheight = collectionView.frame.size.height
        return CGSize(width: cellwidth, height: cellheight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        self.pagecontrol.currentPage = indexPath.row
    
    }
}
extension UIImage {
   class func outlinedEllipse(size: CGSize, color: UIColor, lineWidth: CGFloat = 1.0) -> UIImage? {
       UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
       guard let context = UIGraphicsGetCurrentContext() else {
           return nil
       }
       context.setStrokeColor(color.cgColor)
       context.setLineWidth(lineWidth)
       let rect = CGRect(origin: .zero, size: size).insetBy(dx: lineWidth * 0.5, dy: lineWidth * 0.5)
       context.addEllipse(in: rect)
       context.strokePath()

       let image = UIGraphicsGetImageFromCurrentImageContext()
       UIGraphicsEndImageContext()
       return image
   }
 }
