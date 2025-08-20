//
//  Extension+UIViewController.swift
//  AllScanner
//
//  Created by prachi on 11/09/23.
//

import Foundation
import UIKit

var viewAction: (() -> Void)?

extension UIViewController {
    func popupAlert(title: String?, message: String?, actionTitles:[String?], actions:[((UIAlertAction) -> Void)?]) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        for (index, title) in actionTitles.enumerated() {
            let action = UIAlertAction(title: title, style: .default, handler: actions[index])
            alert.addAction(action)
        }
        self.present(alert, animated: true, completion: nil)
    }
    
    func showToast(message: String, requiredAction: Bool, action: @escaping () -> Void) {
        
        let mainView = UIView()
        
        let window = UIApplication.shared.keyWindow
//            let topPadding = window?.safeAreaInsets.top
            let bottomPadding = window?.safeAreaInsets.bottom
        
        if UIDevice.current.hasNotch {
            mainView.frame = CGRect.init(x: 0, y: self.view.frame.height, width: self.view.frame.width, height: bottomPadding! + 40)
        }
        else {
            mainView.frame = CGRect.init(x: 0, y: self.view.frame.height, width: self.view.frame.width, height: 40)
        }
        
        mainView.backgroundColor = Utility.colorWithHexString(hexString: "#323232")
        
        let lbl = UILabel.init(frame: CGRect.init(x: 20, y: 0, width: self.view.frame.width - 40, height: 40))
        lbl.textColor = UIColor.white
        lbl.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        
        lbl.textAlignment = .left
        lbl.text = message
        
        mainView.addSubview(lbl)
        
        if requiredAction {
            let btn = UIButton.init(frame: CGRect.init(x: self.view.frame.width - 65, y: 0, width: 45, height: 40))
            btn.setTitleColor(UIColor.white, for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            btn.titleLabel?.textAlignment = .right
            btn.setTitle("VIEW", for: .normal)
            
        viewAction = action
        btn.addTarget(self, action: #selector(didViewPress(_:)), for: .touchUpInside)
            
            mainView.addSubview(btn)
            
        }
        
        self.view.addSubview(mainView)
        
       
        
        UIView.animate(withDuration: 0.5) {
            if UIDevice.current.hasNotch {
                mainView.frame = CGRect.init(x: 0, y: self.view.frame.height - (bottomPadding! + 40), width: self.view.frame.width, height: bottomPadding! + 40)
            }
            else {
                mainView.frame = CGRect.init(x: 0, y: self.view.frame.height - 40, width: self.view.frame.width, height: 40)
            }
        } completion: { (true) in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                UIView.animate(withDuration: 0.5) {
                    if UIDevice.current.hasNotch {
                        mainView.frame = CGRect.init(x: 0, y: self.view.frame.height, width: self.view.frame.width, height: bottomPadding! + 40)
                    }
                    else {
                        mainView.frame = CGRect.init(x: 0, y: self.view.frame.height, width: self.view.frame.width, height: 40)
                    }
                } completion: { (true) in
                    mainView.removeFromSuperview()
                }
            }
        }

    }
    
    @objc func didViewPress(_ sender:UIButton) {
        viewAction!()
    }
    
}
extension UIDevice {
    var hasNotch: Bool {
        if #available(iOS 11.0, *) {
            let bottom = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0
            return bottom > 0
        } else {
            // Fallback on earlier versions
            let bottom = UIApplication.shared.keyWindow?.layoutMargins.bottom ?? 0
            return bottom > 0
        }
        
    }
}
