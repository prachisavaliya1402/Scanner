//
//  CameraVC.swift
//  AllScanner
//
//  Created by Apple on 30/07/23.
//

import UIKit
import AVKit
import WeScan
import TLPhotoPicker





//draw rectangle on Screen
protocol RectangleDetectionDelegateProtocol: NSObjectProtocol {
    /// Called when the capture of a picture has started.
    func didStartCapturingPicture(for captureSessionManager: CameraVC)
    
    /// Called when a quadrilateral has been detected.
    func captureSessionManager(_ captureSessionManager: CameraVC, didDetectQuad quad: Quadrilateral?, _ imageSize: CGSize)
    
    /// Called when a picture with or without a quadrilateral has been captured.
    func captureSessionManager(_ captureSessionManager: CameraVC, didCapturePicture picture: UIImage, withQuad quad: Quadrilateral?)
    
    /// Called when an error occured with the capture session manager.
    func captureSessionManager(_ captureSessionManager: CameraVC, didFailWithError error: Error)
}

protocol ScanMoreDelegateProtocol
{
    func AddScanimage(img : UIImage)
    func DiscardScanImage()
}

class CameraVC: UIViewController  {
   
    @IBOutlet var previewView: UIView!
    @IBOutlet var actionVW: UIView!
    @IBOutlet var btnGallery: UIButton!
    @IBOutlet var btnIDCard: UIButton!
    @IBOutlet var btnSingle: UIButton!
    @IBOutlet var btnIDPhoto: UIButton!
    @IBOutlet var btnQRCode: UIButton!
    
    
    @IBOutlet weak var scanPreviewView: UIView!
    
    @IBOutlet weak var qrCodeVw: UIView!
    @IBOutlet var idCardVW: UIView!
    @IBOutlet var btnCameraClick: UIButton!
    @IBOutlet var idPhotoVW: UIView!
    @IBOutlet var btnFlash: UIButton!
    @IBOutlet var btnHDButton: UIButton!
    
    
    
    @IBOutlet weak var vwCard: UIView!
    @IBOutlet weak var vwSingle: UIView!
    @IBOutlet weak var vwIDPhoto: UIView!
    @IBOutlet weak var vwQrCode: UIView!
    

    @IBOutlet var ivImageFB: UIImageView!
    @IBOutlet var ivImageQRCode: UIImageView!
    
    @IBOutlet var qrResultVW: UIView!
    @IBOutlet var lblQRResult: UILabel!
    
    
    @IBOutlet weak var clPhotoSize: UICollectionView!
    
    
    @IBOutlet weak var imgStartCamera: UIImageView!
    @IBOutlet weak var btnCardScanStart: UIButton!
    @IBOutlet weak var btnQrCodeScan: UIButton!
    
    
    @IBOutlet weak var btnTakePicture: UIButton!
    @IBOutlet weak var imgTakePicture: UIImageView!
    
    @IBOutlet weak var btnZoomInZoomout: UIButton!
    
   
    @IBOutlet weak var imgScannedDoc: UIImageView!
    
    
    
    
    var imagePicker: ImagePicker!
    var reloaddelegate : reloadFunc?
    
    var isHD: Bool = Bool()
    var selectedImageeSizeIndex = 0
    var selectedIndex:Int = Int()
    var isSubMenu:Bool = Bool()
    var folderName: String = String()
    var session: AVCaptureSession?
    var stillImageOutput: AVCapturePhotoOutput?
    var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    let metadataOutput = AVCaptureMetadataOutput()
    var input: AVCaptureDeviceInput!
    var outputVolumeObserve: NSKeyValueObservation?
    let audioSession = AVAudioSession.sharedInstance()
    
    var bufferSize: CGSize = .zero
    var rootLayer: CALayer! = nil
    
    var isDetecting = true
    var noRectangleCount = 0
    
    var count = 0
    var issingle : Bool =  Bool()
    
   
    
    /// The minimum number of time required by `noRectangleCount` to validate that no rectangles have been found.
    let noRectangleThreshold = 3
    
    let rectangleFunnel = RectangleFeaturesFunnel()
    var displayedRectangleResult: RectangleDetectorResult?
    
    private let quadView = QuadrilateralView()
    
    var Zoomin : Bool = true
    var isFlash : Bool = Bool()
    
    weak var delegate: RectangleDetectionDelegateProtocol?
    public var focusRectangle: FocusRectangleView!
    lazy var activityIndicator: UIActivityIndicatorView = {
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        return activityIndicator
    }()
        
    var MultipleSacnnedImages = [UIImage]()
    var selectedAssets = [TLPHAsset]()
    var FaceDetect: Bool = Bool()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        issingle = true
        defaultSelect(index: 2)
        for data in dataOfSize {
            let passport = PassportSize()
            passport.Name = data["Name"] as? String
            passport.Size = data["Size"] as? String
            passport.Width = data["Width"] as? Double
            passport.Height = data["Height"] as? Double
            passport.Icon = data["Icon"] as? String
            
            arrOfPassportSize.append(passport)
        }
        
        SetupCollectionView()
        previewView.isHidden = true
        self.delegate = self
        SetCamera()
        setupConstraints()
//        NotificationCenter.default.addObserver(self, selector: #selector(subjectAreaDidChange), name: Notification.Name.AVCaptureDeviceSubjectAreaDidChange, object: nil)
        
        imgScannedDoc.isHidden = true
        
        imgScannedDoc.layer.borderWidth = 2.0
        imgScannedDoc.layer.borderColor = UIColor(named: "EnableButtonColor")?.cgColor
        imgScannedDoc.layer.cornerRadius = 8.0
        imgScannedDoc.clipsToBounds = true
        
        let tapgesture = UITapGestureRecognizer(target: self, action: #selector(didTapImageView(_:)))
        tapgesture.numberOfTapsRequired = 1
        imgScannedDoc.isUserInteractionEnabled = true
        imgScannedDoc.addGestureRecognizer(tapgesture)
        self.imagePicker = ImagePicker(presentationController: self, delegate: self)
        
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    
    @objc func didTapImageView(_ sender: UITapGestureRecognizer) {
//        let date = Date()
//        let formate = Date.getFormattedDate(date: date, format: FULL_DATE)
//        if self.folderName == ""
//        {
//            self.folderName =  "i_scanner \(formate)"
//        }
//        Utility.createPDFFromImage(image: MultipleSacnnedImages, isSubmenu: true, folderName: self.folderName,vc: self)
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: ViewControllerIdentifiers.editImagesVc) as? EditImagesVC
        vc?.folderName = folderName
        vc?.multiImages = MultipleSacnnedImages
//        vc.MultiScannedImages = MultipleSacnnedImages
        vc?.withoutCroppedImages = MultipleSacnnedImages
        vc?.reloaddelegate = reloaddelegate
        vc?.isEditScan = false
        navigationController?.pushViewController(vc!, animated: true)
        
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        CaptureSession.current.isAutoScanEnabled = true
        quadView.removeQuadrilateral()
        Scanimages = UIImage()
        quadimage = nil
        croppedImages = UIImage()
        start()
    }
    
    override func viewDidAppear(_ animated: Bool) {
       videoPreviewLayer!.frame = scanPreviewView.bounds
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.session!.stopRunning()
    }
    
    
    private func setupConstraints() {
        var quadViewConstraints = [NSLayoutConstraint]()
        quadViewConstraints = [
            quadView.topAnchor.constraint(equalTo: scanPreviewView.topAnchor),
            scanPreviewView.bottomAnchor.constraint(equalTo: quadView.bottomAnchor),
            scanPreviewView.trailingAnchor.constraint(equalTo: quadView.trailingAnchor),
            quadView.leadingAnchor.constraint(equalTo: scanPreviewView.leadingAnchor)
        ]
        NSLayoutConstraint.activate(quadViewConstraints)
    }
    
    override func viewDidLayoutSubviews() {
        idCardVW.layer.cornerRadius = 8.0
        idCardVW.clipsToBounds = true
        
        idPhotoVW.layer.cornerRadius = 8.0
        idPhotoVW.clipsToBounds = true
        
        qrCodeVw.layer.cornerRadius = 8.0
        qrCodeVw.clipsToBounds = true
        
        btnCardScanStart.layer.cornerRadius = btnCardScanStart.frame.size.height / 2
        btnCardScanStart.clipsToBounds = true
        
        btnQrCodeScan.layer.cornerRadius = btnQrCodeScan.frame.size.height / 2
        
        btnTakePicture.layer.cornerRadius = btnTakePicture.frame.size.height / 2
        btnTakePicture.clipsToBounds = true
        
        imgTakePicture.layer.cornerRadius = imgTakePicture.frame.size.height / 2
        imgTakePicture.clipsToBounds = true
    }
    
    
    func SetupCollectionView()
    {
        self.clPhotoSize.delegate = self
        self.clPhotoSize.dataSource = self
    }
}

//MARK:- SetUp View
extension CameraVC
{
    func defaultSelect(index:Int)
    {
        selectedIndex = index
        switch index
        {
        case 1:
            scanPreviewView.isHidden = true
            previewView.isHidden = false
            btnIDCard.setTitleColor(UIColor(named: ColorName.enableButtonColor), for: .normal)
            btnSingle.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnIDPhoto.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnQRCode.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            session?.removeOutput(metadataOutput)
            vwCard.backgroundColor = UIColor(named: ColorName.enableButtonColor)
            vwSingle.backgroundColor = .clear
            vwIDPhoto.backgroundColor = .clear
            vwQrCode.backgroundColor = .clear
            btnGallery.isHidden = true
            idCardVW.isHidden = false
            qrCodeVw.isHidden = true
            idPhotoVW.isHidden = true
            
        case 2:
            scanPreviewView.isHidden = false
            previewView.isHidden = true
            btnIDCard.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnSingle.setTitleColor(UIColor(named: ColorName.enableButtonColor), for: .normal)
            btnIDPhoto.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnQRCode.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            session?.removeOutput(metadataOutput)
            vwCard.backgroundColor = .clear
            vwSingle.backgroundColor = UIColor(named: ColorName.enableButtonColor)
            vwIDPhoto.backgroundColor = .clear
            vwQrCode.backgroundColor = .clear
            btnGallery.isHidden = false
            idCardVW.isHidden = true
            qrCodeVw.isHidden = true
            idPhotoVW.isHidden = true
           
        case 3:
            scanPreviewView.isHidden = true
            previewView.isHidden = false
            btnIDCard.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnSingle.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnIDPhoto.setTitleColor(UIColor(named: ColorName.enableButtonColor), for: .normal)
            btnQRCode.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            session?.removeOutput(metadataOutput)
            vwCard.backgroundColor = .clear
            vwSingle.backgroundColor = .clear
            vwIDPhoto.backgroundColor = UIColor(named: ColorName.enableButtonColor)
            vwQrCode.backgroundColor = .clear
            idCardVW.isHidden = true
            qrCodeVw.isHidden = true
            idPhotoVW.isHidden = false
          
        case 4:
            scanPreviewView.isHidden = true
            previewView.isHidden = false
            btnIDCard.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnSingle.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnIDPhoto.setTitleColor(UIColor(named: ColorName.disableButtonColor), for: .normal)
            btnQRCode.setTitleColor(UIColor(named: ColorName.enableButtonColor), for: .normal)
            session?.removeOutput(metadataOutput)
            start()
            vwCard.backgroundColor = .clear
            vwSingle.backgroundColor = .clear
            vwIDPhoto.backgroundColor = .clear
            vwQrCode.backgroundColor = UIColor(named: ColorName.enableButtonColor)
            idCardVW.isHidden = true
            qrCodeVw.isHidden = false
            idPhotoVW.isHidden = true
          default:
            break
        }
    }
    
    //Set CameraView
    func SetCamera()
    {
        session = AVCaptureSession()
        session!.sessionPreset = AVCaptureSession.Preset.photo
        let inputDevice = AVCaptureDevice.default(for: AVMediaType.video)
        let error: NSError?
        
        do {
            input = try AVCaptureDeviceInput(device: inputDevice!)
        } catch let error1 as NSError {
            error = error1
            input = nil
            print(error!.localizedDescription)
            self.delegate?.captureSessionManager(self, didFailWithError: error as! Error)
        }
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.alwaysDiscardsLateVideoFrames = true
        defer {
            session!.commitConfiguration()
        }
        stillImageOutput = AVCapturePhotoOutput()
        guard let deviceInput = try? AVCaptureDeviceInput(device: inputDevice!),
              session!.canAddInput(deviceInput),
              session!.canAddOutput(stillImageOutput!),
              session!.canAddOutput(videoOutput) else {
                let error = ImageScannerControllerError.inputDevice
            delegate?.captureSessionManager(self, didFailWithError: error)
                return
        }
        session!.addInput(deviceInput)
        session!.addOutput(stillImageOutput!)
        session!.addOutput(videoOutput)
        
        videoPreviewLayer = AVCaptureVideoPreviewLayer(session: session!)
        videoPreviewLayer!.videoGravity =  AVLayerVideoGravity.resizeAspectFill
        videoPreviewLayer!.connection?.videoOrientation = AVCaptureVideoOrientation.portrait
        scanPreviewView.layer.addSublayer(videoPreviewLayer!)
        quadView.translatesAutoresizingMaskIntoConstraints = false
        quadView.editable = false
        scanPreviewView.addSubview(quadView)
        
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "video_ouput_queue"))
    }
    
    // set focusview on camera
    @objc private func subjectAreaDidChange() {
        /// Reset the focus and exposure back to automatic
        do {
            try CaptureSession.current.resetFocusToAuto()
        } catch {
            let error = ImageScannerControllerError.inputDevice
            delegate?.captureSessionManager(self, didFailWithError: error as! Error)
            return
        }
        /// Remove the focus rectangle if one exists
        removeFocusRectangleIfNeeded(focusRectangle, animated: true)
    }
    
    func removeFocusRectangleIfNeeded(_ focusRectangle: FocusRectangleView?, animated: Bool) {
        guard let focusRectangle = focusRectangle else { return }
        if animated {
            UIView.animate(withDuration: 0.3, delay: 1.0, animations: {
                focusRectangle.alpha = 0.0
            }, completion: { (_) in
                focusRectangle.removeFromSuperview()
            })
        } else {
            focusRectangle.removeFromSuperview()
        }
    }
    
    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        
//        guard  let touch = touches.first else { return }
//        let touchPoint = touch.location(in: view)
//        let convertedTouchPoint: CGPoint = videoPreviewLayer!.captureDevicePointConverted(fromLayerPoint: touchPoint)
//        removeFocusRectangleIfNeeded(focusRectangle, animated: false)
//        focusRectangle = FocusRectangleView(touchPoint: touchPoint)
//        scanPreviewView.addSubview(focusRectangle)
//        do {
//            try CaptureSession.current.setFocusPointToTapPoint(convertedTouchPoint)
//        } catch {
//            let error = ImageScannerControllerError.inputDevice
//            self.delegate?.captureSessionManager(self, didFailWithError: error as Error)
//            return
//        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "outputVolume"{
            if count == 0 {
                count += 1
                let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
                settings.flashMode = isFlash ? .on : .off
                self.stillImageOutput!.capturePhoto(with: settings, delegate: self)
            }
        }
    }
    // Capture Photo
    internal func capturePhoto() {
//        DispatchQueue.main.async {
//            self.lbltimer.isHidden = false
//            self.lbltimer.text = "3"
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//            self.lbltimer.text = "2"
//
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//                self.lbltimer.text = "1"
//
//                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    let captureConnection = self.stillImageOutput!.connections.first { (connection) -> Bool in
                        return connection.inputPorts.first(where: { (port) -> Bool in
                            port.mediaType == .video
                        }) != nil
                    }
                    guard let connection = captureConnection, connection.isEnabled, connection.isActive else {
                        let error = ImageScannerControllerError.capture
                        self.delegate?.captureSessionManager(self, didFailWithError: error)
                        return
                    }
                    let photoSettings = AVCapturePhotoSettings()
                    // photoSettings.isHighResolutionPhotoEnabled = true
                    photoSettings.flashMode = self.isFlash ? .on : .off
                    self.stillImageOutput!.capturePhoto(with: photoSettings, delegate: self)
                }
//            }
//
//        }
//
//    }
    
    
}

//MARK:- UIButton Action
extension CameraVC
{
    
    func ZoomIN()
    {
        do {
            try input.device.lockForConfiguration()
                } catch {
                    print(error)
                }

                input.device.videoZoomFactor = 1
                input.device.unlockForConfiguration()
        }
    
    func Zoomout()
    {
        do {
            try input.device.lockForConfiguration()
                } catch {
                    print(error)
                }

                input.device.videoZoomFactor = 2
                input.device.unlockForConfiguration()
    }
    
    @IBAction func btnZoominout(_ sender: Any) {
        if !Zoomin {
            ZoomIN()
            Zoomin = true
            btnZoomInZoomout.setImage(UIImage(named: "zoom_in"), for: .normal)
        }
        else
        {
            Zoomout()
            Zoomin = false
            btnZoomInZoomout.setImage(UIImage(named: "zoom_out"), for: .normal)
        }
    }
    
    @IBAction func btnHD(_ sender: Any) {
        if isHD
        {
            isHD = false
        }
        else
        {
            isHD = true
          
        }
    }
    
   
    @IBAction func btnFlashOnOFF(_ sender: Any) {
        if isFlash
        {
            isFlash = false
         //   toggleTorch(on: false)
            btnFlash.setImage(UIImage(named: "icn_flashoff"), for: .normal)
        }
        else
        {
            isFlash = true
           // toggleTorch(on: true)
            btnFlash.setImage(UIImage(named: "icn_flashon"), for: .normal)
        }
        
    }
    
    @IBAction func btnIdCard(_ sender: Any) {
        defaultSelect(index: 1)
    }
    
    @IBAction func btnSingle(_ sender: Any) {
        defaultSelect(index: 2)
    }
    
    @IBAction func btnIDPhoto(_ sender: Any) {
        defaultSelect(index: 3)
    }
    
  
    @IBAction func btnQrCode(_ sender: Any) {
        defaultSelect(index: 4)
    }
    
    @IBAction func btnCardScanStart(_ sender: Any) {
        idCardVW.isHidden = true
        scanPreviewView.isHidden = false
        previewView.isHidden = true
    }
    
    @IBAction func btnQrCodeStart(_ sender: Any) {
        qrCodeVw.isHidden = true
        scanPreviewView.isHidden = false
        previewView.isHidden = true
        qrCodeReader()
    }
    
    func qrCodeReader() {
        if ((session?.canAddOutput(metadataOutput)) != nil) {
            session!.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            failed()
            return
        }
    }
    
    func failed() {
        let ac = UIAlertController(title: "Scanning not supported", message: "Your device does not support scanning a code from an item. Please use a device with a camera.", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
        session = nil
    }
    
    @IBAction func btn_TakePicture(_ sender: Any) {
        previewView.isHidden = true
        capturePhoto()
    }
    
    @IBAction func btnGallary(_ sender: UIButton) {
        let viewController = TLPhotosPickerViewController()
        viewController.delegate = self
        var configure = TLPhotosPickerConfigure()
        configure.mediaType = .image
        viewController.configure = configure
        self.present(viewController, animated: true, completion: nil)
    }
    
}
extension CameraVC: UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrOfPassportSize.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CollectionviewIdentifiers.photoCell, for: indexPath) as! PhotoCell
        let data = arrOfPassportSize[indexPath.row]
        cell.lblTitle.text = data.Name
        cell.lblSubTitle.text = data.Size
        if data.Icon == "" {
            cell.mainVW.isHidden = true
        } else {
            cell.mainVW.isHidden = false
            cell.ivImage.image = UIImage(named: data.Icon!)
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let data = arrOfPassportSize[indexPath.row]
        if data.Icon != "" {
            print(data)
        }
        selectedImageeSizeIndex = indexPath.row
        DetectFace()
    }
    
  func DetectFace()
    {
        FaceDetect = true
        idPhotoVW.isHidden = true
        scanPreviewView.isHidden = false
        previewView.isHidden = true
         
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = Double((collectionView.frame.width - 60)/3).rounded(.awayFromZero)
        let height = Double((collectionView.frame.height - 60)/3).rounded(.awayFromZero)
        return CGSize(width: width, height: height)
    }
}

//Session Start and Stop
extension CameraVC{
    //Start Session
    func start() {
        let authorizationStatus = AVCaptureDevice.authorizationStatus(for: AVMediaType.video)
        
        switch authorizationStatus {
        case .authorized:
            /* starting capture session */
                DispatchQueue.global(qos: .background).async {
                    self.session?.startRunning()
                }
            isDetecting = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: AVMediaType.video, completionHandler: { (_) in
                DispatchQueue.main.async { [weak self] in
                    self?.start()
                }
            })
        default:
            let error = ImageScannerControllerError.authorization
            self.delegate?.captureSessionManager(self, didFailWithError: error)
        }
    }
    
    //Session Stop
    func stop() {
        session!.stopRunning()
    }
    
}
// Delegate method for Draw Rectangle on object
extension CameraVC: RectangleDetectionDelegateProtocol {
    func didStartCapturingPicture(for captureSessionManager: CameraVC) {
        activityIndicator.startAnimating()
        session!.stopRunning()
    }
    
    func captureSessionManager(_ captureSessionManager: CameraVC, didDetectQuad quad: Quadrilateral?, _ imageSize: CGSize) {
        guard let quad = quad else {
            // If no quad has been detected, we remove the currently displayed on on the quadView.
            quadView.removeQuadrilateral()
            return
        }
        let portraitImageSize = CGSize(width: imageSize.height, height: imageSize.width)
        let scaleTransform = CGAffineTransform.scaleTransform(forSize: portraitImageSize, aspectFillInSize: quadView.bounds.size)
        let scaledImageSize = imageSize.applying(scaleTransform)
        let rotationTransform = CGAffineTransform(rotationAngle: CGFloat.pi / 2.0)
        let imageBounds = CGRect(origin: .zero, size: scaledImageSize).applying(rotationTransform)
        let translationTransform = CGAffineTransform.translateTransform(fromCenterOfRect: imageBounds, toCenterOfRect: quadView.bounds)
        let transforms = [scaleTransform, rotationTransform, translationTransform]
        let transformedQuad = quad.applyTransforms(transforms)
        quadView.drawQuadrilateral(quad: transformedQuad, animated: true)
    }
    
    func captureSessionManager(_ captureSessionManager: CameraVC, didCapturePicture picture: UIImage, withQuad quad: Quadrilateral?) {
        activityIndicator.stopAnimating()
        Scanimages = picture
        if quad != nil
        {
            quadimage = quad
        }
        quadView.removeQuadrilateral()
        start()
        
    
        let vc = self.storyboard?.instantiateViewController(identifier: ViewControllerIdentifiers.editScanVC) as! EditScanVC
        vc.folderName = folderName
        vc.isSubMenu = isSubMenu
        vc.reloaddelegate = reloaddelegate
        vc.passportdata = arrOfPassportSize[selectedImageeSizeIndex]
        vc.scanType = selectedIndex
        vc.scanmoredelegate = self
        vc.MultiScannedImages = MultipleSacnnedImages
        vc.withoutCroppedImages = MultipleSacnnedImages
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func captureSessionManager(_ captureSessionManager: CameraVC, didFailWithError error: Error) {
        activityIndicator.stopAnimating()
        guard let imageScannerController = navigationController as? ImageScannerController else { return }
        imageScannerController.imageScannerDelegate?.imageScannerController(imageScannerController, didFailWithError: error)
    }
}

//MARK:- Capture Photo

extension CameraVC: AVCapturePhotoCaptureDelegate, AVCaptureMetadataOutputObjectsDelegate, ImageScannerControllerDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            self.delegate?.captureSessionManager(self, didFailWithError: error)
            return
        }
        CaptureSession.current.setImageOrientation()
        isDetecting = false
        rectangleFunnel.currentAutoScanPassCount = 0
        delegate?.didStartCapturingPicture(for: self)
        guard let imageData = photo.fileDataRepresentation()
        else { return }
        let image = UIImage(data: imageData)
       // btnflash.isSelected = false
        isFlash = false
        if let imagedata = photo.fileDataRepresentation(){
            completeImageCapture(with: imagedata)
        } else {
            let error = ImageScannerControllerError.capture
            delegate?.captureSessionManager(self, didFailWithError: error)
            return
        }
    }
   
    func found(code: String) {
        let alert = UIAlertController(title: "QR Scan", message: code, preferredStyle: .alert)
        let action = UIAlertAction(title: "Cancel", style: .cancel) { _ in
           
            self.start()
          //  self.view.makeToast("Copied to Pasteboard")
        }
        let copyAction = UIAlertAction(title: "Copy", style: .default) { _ in
            let pasteboard = UIPasteboard.general
            pasteboard.string = code
            self.start()
          //  self.view.makeToast("Copied to Pasteboard")
        }
        alert.addAction(action)
        alert.addAction(copyAction)
        self.present(alert, animated: true)
    }
    
    private func completeImageCapture(with imageData: Data) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            CaptureSession.current.isEditing = true
            guard let image = UIImage(data: imageData) else {
                let error = ImageScannerControllerError.capture
                DispatchQueue.main.async {
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.delegate?.captureSessionManager(strongSelf, didFailWithError: error)
                }
                return
            }
            var angle: CGFloat = 0.0
            switch image.imageOrientation {
            case .right:
                angle = CGFloat.pi / 2
            case .up:
                angle = CGFloat.pi
            default:
                break
            }
            var quad: Quadrilateral?
            if let displayedRectangleResult = self?.displayedRectangleResult {
                quad = self?.displayRectangleResult(rectangleResult: displayedRectangleResult)
                quad = quad?.scale(displayedRectangleResult.imageSize, image.size, withRotationAngle: angle)
            }
            DispatchQueue.main.async {
                guard let strongSelf = self else {
                    return
                }
                strongSelf.delegate?.captureSessionManager(strongSelf, didCapturePicture: image, withQuad: quad)
            }
        }
    }
    
    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        session!.stopRunning()
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            found(code: stringValue)
        }
        //        dismiss(animated: true)
    }
    // MARK: - ImageScannerController Delegate Method
    func imageScannerController(_ scanner: ImageScannerController, didFailWithError error: Error) {
        scanner.dismiss(animated: true, completion: nil)
    }
    
    func imageScannerController(_ scanner: ImageScannerController, didFinishScanningWithResults results: ImageScannerResults) {
    }
    
    func imageScannerControllerDidCancel(_ scanner: ImageScannerController) {
        scanner.dismiss(animated: true, completion: nil)
    }
}

//MARK:- Detect Object
// Delegate mathod for detecty object
extension CameraVC : AVCaptureVideoDataOutputSampleBufferDelegate
{
    
    // MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard isDetecting == true else {
            return
        }
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        
        let finalImage = CIImage(cvPixelBuffer: pixelBuffer)
        let imageSize = finalImage.extent.size
        
        if #available(iOS 11.0, *) {
            VisionRectangleDetector.rectangle(forImage: finalImage) { (rectangle) in
                self.processRectangle(rectangle: rectangle, imageSize: imageSize)
            }
        } else {
            CIRectangleDetector.rectangle(forImage: finalImage) { (rectangle) in
                    self.processRectangle(rectangle: rectangle, imageSize: imageSize)
               
            }
        }
    }
    
    func processRectangle(rectangle: Quadrilateral?, imageSize: CGSize) {
        if let rectangle = rectangle {
            
            self.noRectangleCount = 0
            self.rectangleFunnel.add(rectangle, currentlyDisplayedRectangle: self.displayedRectangleResult?.rectangle) { [weak self] (result, rectangle) in
                guard let strongSelf = self else {
                    return
                }
                
                let shouldAutoScan = (result == .showAndAutoScan)
                strongSelf.displayRectangleResult(rectangleResult: RectangleDetectorResult(rectangle: rectangle, imageSize: imageSize))
                if shouldAutoScan, CaptureSession.current.isAutoScanEnabled
                {
                 //   self!.capturePhoto()
                }
            }
            
        } else {
            
            DispatchQueue.main.async { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.noRectangleCount += 1
                if strongSelf.noRectangleCount > strongSelf.noRectangleThreshold {
                    // Reset the currentAutoScanPassCount, so the threshold is restarted the next time a rectangle is found
                    strongSelf.rectangleFunnel.currentAutoScanPassCount = 0
                    
                    // Remove the currently displayed rectangle as no rectangles are being found anymore
                    strongSelf.displayedRectangleResult = nil
                    strongSelf.delegate?.captureSessionManager(strongSelf, didDetectQuad: nil, imageSize)
                }
            }
            return
        }
    }
    
    @discardableResult func displayRectangleResult(rectangleResult: RectangleDetectorResult) -> Quadrilateral {
        displayedRectangleResult = rectangleResult
        let quad = rectangleResult.rectangle.toCartesian(withHeight: rectangleResult.imageSize.height)
        DispatchQueue.main.async { [weak self] in
            guard let strongSelf = self else {
                return
            }
                strongSelf.delegate?.captureSessionManager(strongSelf, didDetectQuad: quad, rectangleResult.imageSize)
        }
        return quad
    }
    
}

extension CameraVC
{
    func getFirstSelectedImage(image  : UIImage) {
                    var detectedQuad: Quadrilateral?
                    guard let ciImage = CIImage(image: image) else { return }
                    let orientation = CGImagePropertyOrientation(image.imageOrientation)
                    let orientedImage = ciImage.oriented(forExifOrientation: Int32(orientation.rawValue))
                    if #available(iOS 11.0, *) {
                    VisionRectangleDetector.rectangle(forImage: ciImage, orientation: orientation) { (quad) in
                        detectedQuad = quad?.toCartesian(withHeight: orientedImage.extent.height)
                        if detectedQuad != nil
                        {
                            quadimage = detectedQuad
                        }
                    }
                } else {
                    detectedQuad = CIRectangleDetector.rectangle(forImage: ciImage)?.toCartesian(withHeight: orientedImage.extent.height)
                    if detectedQuad != nil
                    {
                        quadimage = detectedQuad
                    }
                }
                    Scanimages = image
                    imgScannedDoc.image = Scanimages
                    imgScannedDoc.isHidden = false
            
    }
}

extension CameraVC: ImagePickerDelegate {
    func didSelect(image: UIImage?) {
            getFirstSelectedImage(image: image!)
    }
}

extension CameraVC : ScanMoreDelegateProtocol
{
    func DiscardScanImage() {
        MultipleSacnnedImages.removeAll()
        imgScannedDoc.image = nil
       
        Scanimages = UIImage()
        imgScannedDoc.isHidden = true
        croppedImages = UIImage()
    }
    
    func AddScanimage(img: UIImage) {
            imgScannedDoc.isHidden = false
            MultipleSacnnedImages.append(img)
            imgScannedDoc.image = nil
            imgScannedDoc.image = MultipleSacnnedImages[MultipleSacnnedImages.count - 1]
        }
}

extension CameraVC : TLPhotosPickerViewControllerDelegate
{
    func shouldDismissPhotoPicker(withTLPHAssets: [TLPHAsset]) -> Bool {
        for assest in withTLPHAssets
        {
            if let image = assest.fullResolutionImage {
                MultipleSacnnedImages.append(image)
               
            }
        }
        imgScannedDoc.isHidden = false
        imgScannedDoc.image = nil
        imgScannedDoc.image = MultipleSacnnedImages[0]
        return true
    }
}
