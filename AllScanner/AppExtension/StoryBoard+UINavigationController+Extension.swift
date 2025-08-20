//
//  StoryBoard+UINavigationController+Extension.swift
//  Weight Scale App
//
//  Created by User4 on 04/10/21.
//

import Foundation
import UIKit

extension UIStoryboard {
    
    static func initialStoryboard(identifier:String) -> UIViewController {
        let mvcStoryboard = UIStoryboard(name: "Initial", bundle: Bundle.main)
        return mvcStoryboard.instantiateViewController(withIdentifier:identifier)
    }
    
    static func mainStoryboard(identifier:String) -> UIViewController {
        let mvcStoryboard = UIStoryboard(name: "MainFlow", bundle: Bundle.main)
        return mvcStoryboard.instantiateViewController(withIdentifier:identifier)
    }
}

extension UINavigationController {
    static func setNavigationController(forViewController:UIViewController) -> UINavigationController{
        let newNavigationController = UINavigationController()
        newNavigationController.setViewControllers([forViewController], animated: false)
        return newNavigationController
    }
}
