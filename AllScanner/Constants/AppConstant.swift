//
//  AppConstant.swift
//  AllScanner
//
//  Created by Apple on 22/07/23.
//

import Foundation
import UIKit
import WeScan

let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
var sceneDelegate: SceneDelegate? {
      guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let delegate = windowScene.delegate as? SceneDelegate else { return nil }
       return delegate
  }

let appDelegate:AppDelegate = UIApplication.shared.delegate as! AppDelegate

var arrOfPassportSize               = [PassportSize]()
var dataOfSize                      = [
    ["Name": "35 x 40 mm", "Size": "35 x 40 mm", "Width": 35.0, "Height": 40.0, "Icon":"profile"],
    ["Name": "35 x 45 mm", "Size": "35 x 45 mm", "Width": 35.0, "Height": 45.0, "Icon":"profile"],
    ["Name": "50 x 70 mm", "Size": "50 x 70 mm", "Width": 50.0, "Height": 70.0, "Icon":"profile"],
    ["Name": "36 x 47 mm", "Size": "36 x 47 mm", "Width": 36.0, "Height": 47.0, "Icon":"profile"],
    ["Name": "35 x 35 mm", "Size": "35 x 35 mm", "Width": 35.0, "Height": 35.0, "Icon":"profile"],
    ["Name": "50 x 50 mm", "Size": "50 x 50 mm", "Width": 50.0, "Height": 50.0, "Icon":"profile"],
    ["Name": "30 x 40 mm", "Size": "30 x 40 mm", "Width": 30.0, "Height": 40.0, "Icon":"profile"]]


var Scanimages = UIImage()
var quadimage : Quadrilateral?
var croppedImages = UIImage()

var testing = true


let FULL_DATE = "yyyy-MM-dd HH:mm:ss"
let APPNAME_KEY = "All Scanner"
let weeksub = "com.ScannerApp.PdfEditor.oneweek"
 let monthlySub = "com.ScannerApp.PdfEditor.Onemonth"
 let yearlySub = "com.ScannerApp.PdfEditor.oneyear"
let privacypolicy = "https://sites.google.com/view/parthpaghdarprivacy/"
let termscondition = "https://sites.google.com/view/hacksectermscondition/home"

let Usedefault = UserDefaults.standard
let expiredate = "Expiredate"
//Firebase Variables
var isAppopen = true
var admob_OpenAd = ""
var admob_Inter = ""
var admob_Native = ""
var admob_Reward = ""
var admob_Banner = ""
var fb_Inter = ""
var Fb_Native = ""
var Fb_Reward = ""
var Fb_Banner = ""
