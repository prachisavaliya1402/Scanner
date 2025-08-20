//
//  SplashVC.swift
//  AllScanner
//
//  Created by prachi on 06/04/24.
//

import UIKit
import FirebaseDatabase
import FirebaseAnalytics
import Firebase
import GoogleMobileAds
import FBAudienceNetwork

class SplashVC: UIViewController {
    var is_start = UserDefaults.standard.bool(forKey: "isstart")
    var ref: DatabaseReference!
    private var fbinterstitialAd: FBInterstitialAd?
    private var interstitial: GADInterstitialAd?
    var appOpenAd: GADAppOpenAd?

    override func viewDidLoad() {
        super.viewDidLoad()
        FirebaseApp.configure()
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [self] in
            if Utility.checkInternet()
            {
                getAds()
            }
            else
            {
                testing = false
                GotoHomeScreen()
            }
        }
    }
    
    func getAds() {
        ref = Database.database().reference()
        ref.observeSingleEvent(of: .value, with: { snapshot in
            let data = snapshot.value as! [String:Any]
            
            admob_OpenAd = data["admob_adopen"] as? String ?? ""
            admob_Reward = data["admob_reward"] as? String ?? ""
            admob_Inter = data["admob_inter"] as? String ?? ""
            admob_Native = data["admob_native"] as? String ?? ""
            admob_Banner = data["admob_banner"] as? String ?? ""
           
            
            Fb_Banner = data["fb_banner"] as? String ?? ""
            Fb_Reward = data["fb_reward"] as? String ?? ""
            fb_Inter = data["fb_inter"] as? String ?? ""
            Fb_Banner = data["fb_banner"] as? String ?? ""
          
            isAppopen = data["Appopen"] as? Bool ?? false
            testing = data["testing"] as? Bool ?? false
            if Utility.ispremium()
            {
                self.GotoHomeScreen()
            }
            else
            {
                if isAppopen
                {
                    self.requestAppOpenAd(isPresent: true)
                }
                else
                {
                    self.SetupFaceBookInterstitials()
                }
               
            }
            
        })
        
      
    }
    func GotoHomeScreen()
    {
        if !is_start
        {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let navigationController = storyboard.instantiateInitialViewController() as! UINavigationController
            let rootViewController = storyboard.instantiateViewController(withIdentifier: "StartVC") as! StartVC
            navigationController.viewControllers = [rootViewController]
            sceneDelegate?.window?.rootViewController = navigationController
            sceneDelegate?.window?.makeKeyAndVisible()
        }
        else
        {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let navigationController = storyboard.instantiateInitialViewController() as! UINavigationController
            let rootViewController = storyboard.instantiateViewController(withIdentifier: "HomeVC") as! HomeVC
            navigationController.viewControllers = [rootViewController]
            sceneDelegate?.window?.rootViewController = navigationController
            sceneDelegate?.window?.makeKeyAndVisible()
        }
       
    }

    func requestAppOpenAd(isPresent: Bool = true) {
        appOpenAd = nil
        GADAppOpenAd.load(withAdUnitID: admob_OpenAd, request: GADRequest(), orientation: UIInterfaceOrientation.portrait) { appOpenAdIn, error in
            if let error = error {
                print("Failed to load app open ad: \(error)")
                self.GotoHomeScreen()
                return
            }
            self.appOpenAd = appOpenAdIn
            self.appOpenAd?.fullScreenContentDelegate = self
            
            self.tryToPresentAd()
            print("Ad is ready")
        }
    }
    
    func tryToPresentAd() {
        self.appOpenAd?.present(fromRootViewController: self)
        if appOpenAd == nil
        {
               print("debug double navigation: super function", "showGoogleInterstital 2")
        }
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
                self.GotoHomeScreen()
                return
            }
            self.interstitial = loadad
            self.showGoogleInter()
        })
    }

}
extension SplashVC : FBInterstitialAdDelegate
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
        GotoHomeScreen()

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

extension SplashVC : GADFullScreenContentDelegate
{
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("debug double navigation: super function", "didFailToPresentFullScreenContentWithError")
        print("Ad did fail to present full screen content.")
        GotoHomeScreen()
    }
    
    /// Tells the delegate that the ad presented full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // self.counter = 0
        
    
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
      //  self.didTapButton()
        GotoHomeScreen()
    }
}
