//
//  SceneDelegate.swift
//  AllScanner
//
//  Created by Apple on 22/07/23.
//

import UIKit
import GoogleMobileAds
import AppTrackingTransparency

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    var appOpenAd: GADAppOpenAd?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
       // NavigateToMainPage()
    }
    
    func requestAppOpenAd(isPresent: Bool = true) {
        appOpenAd = nil
        GADAppOpenAd.load(withAdUnitID: admob_OpenAd, request: GADRequest(), orientation: UIInterfaceOrientation.portrait) { appOpenAdIn, error in
            if let error = error {
                print("Failed to load app open ad: \(error)")
                return
            }
            self.appOpenAd = appOpenAdIn
            print("Ad is ready")
        }
    }
    
    func tryToPresentAd() {
            let ad = appOpenAd
            appOpenAd = nil

            if let ad = ad {
                let rootController = window?.rootViewController
                ad.present(fromRootViewController: rootController!)
                requestAppOpenAd()
            } else {
                requestAppOpenAd()
            }
    }
    
    func requestIDFA() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                // Tracking authorization completed. Start loading ads here.
               
            })
        }
    }
    
 

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        //if UserDefaults.standard.bool(forKey: "EnterForeground") {
           
      //  }
       
            if #available(iOS 14, *)
            {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [self] in
                   requestIDFA()
                    if !Utility.ispremium()
                    {
                        tryToPresentAd()
                    }
                    
                }
            
            }
        
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

