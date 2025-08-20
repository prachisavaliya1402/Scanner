//
//  StartVC.swift
//  AllScanner
//
//  Created by prachi on 06/04/24.
//

import UIKit

class StartVC: UIViewController {
    
    
    @IBOutlet weak var collectionStart: UICollectionView!
    
    @IBOutlet weak var btnSkip: UIButton!
    @IBOutlet weak var btnNext: UIButton!
    
    var currentcell = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UserDefaults.standard.setValue(true, forKey: "isstart")
        SetuptableCell()
    }
    
    override func viewDidLayoutSubviews() {
        btnNext.layer.cornerRadius = btnNext.frame.size.height / 2
        btnNext.clipsToBounds = true
        btnSkip.layer.cornerRadius = btnSkip.frame.size.height / 2
        btnSkip.clipsToBounds = true    }
    
    func SetuptableCell()
    {
        self.collectionStart.register(UINib(nibName: "StartCollectionCell", bundle: nil), forCellWithReuseIdentifier: "StartCollectionCell")
        self.collectionStart.delegate = self
        self.collectionStart.dataSource = self
    }
    
    
    @IBAction func btnSkip(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let navigationController = storyboard.instantiateInitialViewController() as! UINavigationController
        let rootViewController = storyboard.instantiateViewController(withIdentifier: "HomeVC") as! HomeVC
        navigationController.viewControllers = [rootViewController]
        sceneDelegate?.window?.rootViewController = navigationController
        sceneDelegate?.window?.makeKeyAndVisible()
    }
    
    
    @IBAction func btnNext(_ sender: Any) {
        if currentcell == 2
        {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let navigationController = storyboard.instantiateInitialViewController() as! UINavigationController
            let rootViewController = storyboard.instantiateViewController(withIdentifier: "HomeVC") as! HomeVC
            navigationController.viewControllers = [rootViewController]
            sceneDelegate?.window?.rootViewController = navigationController
            sceneDelegate?.window?.makeKeyAndVisible()
        }
        else
        {
            let contentOffset = collectionStart.contentOffset;
     
            let cellSize = CGSize(width:self.collectionStart.frame.size.width, height: self.collectionStart.frame.size.height)

            collectionStart.scrollRectToVisible(CGRect(x:contentOffset.x + cellSize.width, y: contentOffset.y, width:cellSize.width, height:cellSize.height), animated: true);

        }
        
       
    }
    


}

extension StartVC : UICollectionViewDelegate, UICollectionViewDataSource,UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 3
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StartCollectionCell", for: indexPath) as! StartCollectionCell
        currentcell = indexPath.row
        if indexPath.row == 0
        {
            cell.lblName.text = "Scan all your documents quickly and easily"
        }
        else if indexPath.row == 1
        {
            cell.lblName.text = "You can also edit and customize scan results"
        }
        else
        {
            cell.lblName.text = "Organize your documents with ProScan now!"
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionStart.frame.size.width, height: collectionStart.frame.size.height)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}
