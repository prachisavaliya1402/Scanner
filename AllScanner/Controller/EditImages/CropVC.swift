//
//  CropVC.swift
//  AllScanner
//
//  Created by prachi on 15/08/23.
//

import UIKit
import WeScan
import AVKit

protocol CropImageProtocolDelegate
{
    func getCropImages(cropimage:UIImage ,row:Int)
}

class CropVC: UIViewController {
    
    
    @IBOutlet weak var imgCrop: UIImageView!
    var zoomGestureController: ZoomGestureController! = nil
    var quad : Quadrilateral?
    private var previousPanPosition: CGPoint?
    private var closestCorner: CornerPosition?
    
    var cropdelegate : CropImageProtocolDelegate?
    
    lazy var quadView: QuadrilateralView = {
        let quadView = QuadrilateralView()
        quadView.editable = true
        quadView.translatesAutoresizingMaskIntoConstraints = false
        return quadView
    }()
    
    var quadViewWidthConstraint = NSLayoutConstraint()
    var quadViewHeightConstraint = NSLayoutConstraint()
    
    var cropimages = UIImage()
    var croppedimages = UIImage()
    var index : Int?

    override func viewDidLoad() {
        super.viewDidLoad()

        if cropimages != nil
        {
                self.quad = EditScanViewController.defaultQuad(forImage: cropimages)
                quadimage = quad
          
        }
        SetupQuadViewConstraint()
        self.quad = quadimage
        self.imgCrop.image = cropimages
        self.adjustQuadViewConstraints()
        self.displayQuad()
        if quadView.quad != nil
        {
            guard let img = Utility.Scannedimage(image: cropimages, quadview: quadView.quad!, quadsize: CGSize(width: quadViewWidthConstraint.constant, height:  quadViewHeightConstraint.constant), index: 0) else {
                        return
                    }
                   croppedimages = img
        }
        let touchDown = UILongPressGestureRecognizer(target: self, action: #selector(handle(pan:)))
        touchDown.minimumPressDuration = 0
        imgCrop.addGestureRecognizer(touchDown)
    }
    
    override func viewDidLayoutSubviews() {
       
    }
    
    @objc public func handle(pan: UIGestureRecognizer) {
        guard let drawnQuad = quadView.quad else {
            return
        }
        guard pan.state != .ended else {
            self.previousPanPosition = nil
            self.closestCorner = nil
            quadView.resetHighlightedCornerViews()
            return
        }
        
        let position = pan.location(in: quadView)
        let previousPanPosition = self.previousPanPosition ?? position
        let closestCorner = self.closestCorner ?? position.closestCornerFrom(quad: drawnQuad)
        
        let offset = CGAffineTransform(translationX: position.x - previousPanPosition.x, y: position.y - previousPanPosition.y)
        let cornerView = quadView.cornerViewForCornerPosition(position: closestCorner)
        let draggedCornerViewCenter = cornerView.center.applying(offset)
        
        quadView.moveCorner(cornerView: cornerView, atPoint: draggedCornerViewCenter)
        self.previousPanPosition = position
        self.closestCorner = closestCorner
        let scale = cropimages.size.width / quadView.bounds.size.width
        let scaledDraggedCornerViewCenter = CGPoint(x: draggedCornerViewCenter.x * scale, y: draggedCornerViewCenter.y * scale)
        guard let zoomedImage = cropimages.scaledImage(atPoint: scaledDraggedCornerViewCenter, scaleFactor: 2.5, targetSize: quadView.bounds.size) else {
            return
        }
        quadView.highlightCornerAtPosition(position: closestCorner, with: zoomedImage)
        guard let img = Utility.Scannedimage(image: cropimages, quadview: self.quadView.quad!, quadsize: quadView.frame.size, index: 0) else {
            return
        }
            croppedImages = img
    }
    
    func displayQuad() {
        let imageSize = cropimages.size
        let imageFrame = CGRect(origin: quadView.frame.origin, size: CGSize(width: quadViewWidthConstraint.constant, height: quadViewHeightConstraint.constant))
        let scaleTransform = CGAffineTransform.scaleTransform(forSize: imageSize, aspectFillInSize: imageFrame.size)
        let transforms = [scaleTransform]
        let transformedQuad = (quadimage?.applyTransforms(transforms))!
        quadView.drawQuadrilateral(quad: transformedQuad, animated: false)
        print(quadView)
       
        }
    func adjustQuadViewConstraints() {
        let frame = AVMakeRect(aspectRatio: cropimages.size, insideRect: imgCrop.bounds)
        quadViewWidthConstraint.constant = frame.size.width
        quadViewHeightConstraint.constant = frame.size.height
    }
    func SetupQuadViewConstraint()
    {
        self.imgCrop.addSubview(self.quadView)
        quadViewWidthConstraint = quadView.widthAnchor.constraint(equalToConstant: 0.0)
        quadViewHeightConstraint = quadView.heightAnchor.constraint(equalToConstant: 0.0)
        let quadViewConstraints = [
            quadView.centerXAnchor.constraint(equalTo: self.imgCrop.centerXAnchor),
            quadView.centerYAnchor.constraint(equalTo:  self.imgCrop.centerYAnchor),
            quadViewWidthConstraint,
            quadViewHeightConstraint
        ]
            NSLayoutConstraint.activate(quadViewConstraints)
    }
    


    @IBAction func btnDismiss(_ sender: Any) {
        self.dismiss(animated: true)
        
    }
    
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: true)
        
        
    }
    
    @IBAction func btnSave(_ sender: Any) {
        self.cropdelegate?.getCropImages(cropimage: croppedimages, row: index ?? 0)
        self.dismiss(animated: true)
    }
    
}

