//
//  RenameController.swift
//  AllScanner
//
//  Created by prachi on 12/03/24.
//

import UIKit
import FBAudienceNetwork
import GoogleMobileAds

class RenameController: UIViewController {
    
    
    @IBOutlet weak var vwMAin: UIView!
    @IBOutlet weak var txtRename: UITextField!
    
    var currentFilenmae : String = ""
    var rowpath: URL?
    var reloaddelegate : reloadFunc?
    
    private var rewardedVideoAd: FBRewardedVideoAd?
    private var rewardedInterstitialAd: GADRewardedInterstitialAd?
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        vwMAin.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
    }
    
    func loadGoogleRewardAd()
    {
        GADRewardedInterstitialAd.load(withAdUnitID: admob_Reward,
            request: GADRequest()) { ad, error in
              if let error = error {
                  self.RenameFile()
                return print("Failed to load rewarded interstitial ad with error: \(error.localizedDescription)")
                  
              }

              self.rewardedInterstitialAd = ad
            self.rewardedInterstitialAd?.fullScreenContentDelegate = self
            self.showGoogleReward()
            }
    }
    
    func SetupRewardAd()
    {
          let rewardedVideoAd = FBRewardedVideoAd(placementID: Fb_Reward)
          rewardedVideoAd.delegate = self
          rewardedVideoAd.load()
          self.rewardedVideoAd = rewardedVideoAd
    }
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    private func showRewardedVideoAd() {
      guard let rewardedVideoAd = rewardedVideoAd, rewardedVideoAd.isAdValid else {
        return
      }
      rewardedVideoAd.show(fromRootViewController: self)
    }
    
    func RenameFile()
    {
        do
        {
            let ext = rowpath?.pathExtension
            var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let originpath = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(currentFilenmae)")
            
            if ext != ""
            {
                let replacepath = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(txtRename.text!).\(ext!)")
                try FileManager.default.moveItem(at: originpath, to: replacepath)
                DispatchQueue.main.async {
                    self.dismiss(animated: true) {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                    }
                }
            }
            else
            {
                let replacepath = Utility.getDocumentsDirectory().appendingPathComponent("\(APPNAME_KEY)/\(txtRename.text!)")
                try FileManager.default.moveItem(at: originpath, to: replacepath)
                DispatchQueue.main.async {
                    self.dismiss(animated: true) {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nil)
                    }
                }
            }
            
        }
        catch {
            print(error)
        }

    }
    
    
    @IBAction func btnRename(_ sender: Any) {
        if Utility.ispremium()
        {
            RenameFile()
        }
        else
        {
            SetupRewardAd()
        }
    }
    

}
extension RenameController: GADFullScreenContentDelegate {

  /// Tells the delegate that the ad failed to present full screen content.
  func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
    print("Ad did fail to present full screen content.")
      RenameFile()
  }

  /// Tells the delegate that the ad will present full screen content.
  func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    print("Ad will present full screen content.")
     
  }

  /// Tells the delegate that the ad dismissed full screen content.
  func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
      RenameFile()
  }
    
    func showGoogleReward() {
      guard let rewardedInterstitialAd = rewardedInterstitialAd else {
        return print("Ad wasn't ready.")
      }

      rewardedInterstitialAd.present(fromRootViewController: self) {
        let reward = rewardedInterstitialAd.adReward
        // TODO: Reward the user!
      }
    }
}
extension RenameController : FBRewardedVideoAdDelegate
{
    func rewardedVideoAdDidLoad(_ rewardedVideoAd: FBRewardedVideoAd) {
        showRewardedVideoAd()
    }

    func rewardedVideoAd(_ rewardedVideoAd: FBRewardedVideoAd, didFailWithError error: Error) {
        loadGoogleRewardAd()
    }

    func rewardedVideoAdDidClick(_ rewardedVideoAd: FBRewardedVideoAd) {
        print("Video ad clicked")
    }

    func rewardedVideoAdDidClose(_ rewardedVideoAd: FBRewardedVideoAd) {
       print("Rewarded Video ad closed - this can be triggered by closing the application, or closing the video end card")
        RenameFile()
    }

    func rewardedVideoAdVideoComplete(_ rewardedVideoAd: FBRewardedVideoAd) {
        RenameFile()
    }
    
    
}
