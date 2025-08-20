//
//  DeleteController.swift
//  AllScanner
//
//  Created by prachi on 31/03/24.
//

import UIKit
import FBAudienceNetwork
import GoogleMobileAds

class DeleteController: UIViewController {
    
    
    @IBOutlet weak var vwOuter: UIView!
    @IBOutlet weak var imgfile: UIImageView!
    @IBOutlet weak var lblFileName: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    
    var arrOfData = Files.init()
    
    private var rewardedVideoAd: FBRewardedVideoAd?
    private var rewardedInterstitialAd: GADRewardedInterstitialAd?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        lblFileName.text = arrOfData.name
        lblDate.text = arrOfData.modificationDate
        if arrOfData.path?.pathExtension == "pdf"
        {
            imgfile.image = UIImage(named: "icn_pdf")
        }
        else
        {
            imgfile.image = arrOfData.thumbnail
        }
        vwOuter.roundCorners(corners: [.topLeft, .topRight], radius: 30.0)
        // Do any additional setup after loading the view.
    }
    
    func loadGoogleRewardAd()
    {
        GADRewardedInterstitialAd.load(withAdUnitID: admob_Reward,
            request: GADRequest()) { ad, error in
              if let error = error {
                  self.DeleteFile()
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
    
    private func showRewardedVideoAd() {
      guard let rewardedVideoAd = rewardedVideoAd, rewardedVideoAd.isAdValid else {
        return
      }
      rewardedVideoAd.show(fromRootViewController: self)
    }
    
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    func DeleteFile()
    {
        let rowdata = arrOfData
        var documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        documentsUrl.appendPathComponent("\(APPNAME_KEY)/\(rowdata.name!)")
        do {
            try FileManager.default.removeItem(atPath: documentsUrl.path)
            self.dismiss(animated: true) {
                let nameDataDict:[String: String] = ["filename": self.arrOfData.name!]
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Notificationrefreshfiles"), object: nil, userInfo: nameDataDict)
            }
            } catch {
                print("Could not delete file, probably read-only filesystem")
            }
    }
    
    @IBAction func btnDelete(_ sender: Any) {
        if Utility.ispremium()
        {
            DeleteFile()
        }
        else
        {
            SetupRewardAd()
        }
       
    }
    
}
extension DeleteController: GADFullScreenContentDelegate {

  /// Tells the delegate that the ad failed to present full screen content.
  func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
    print("Ad did fail to present full screen content.")
      DeleteFile()
  }

  /// Tells the delegate that the ad will present full screen content.
  func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    print("Ad will present full screen content.")
     
  }

  /// Tells the delegate that the ad dismissed full screen content.
  func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
      DeleteFile()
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
extension DeleteController : FBRewardedVideoAdDelegate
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
        DeleteFile()
    }

    func rewardedVideoAdVideoComplete(_ rewardedVideoAd: FBRewardedVideoAd) {
        DeleteFile()
    }
    
    
}
