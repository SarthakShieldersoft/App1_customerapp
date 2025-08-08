//
//  PhotoManager.swift
//  Stashfin
//
//  Created by Mac on 07/01/20.
//  Copyright © 2020 Eqx. All rights reserved.
//
import UIKit
import Photos

protocol PhotoManagerDelegate {
    func didFinishPickingImage(image: UIImage)
}

class PhotoManager: NSObject {
    
    var delegate: PhotoManagerDelegate?
    var isCroppingAllowed: Bool = true
    var isCircularCropping: Bool = false
    var showOverlay: Bool = false
    var baseVC: UIViewController?
    var imagePickerController: UIImagePickerController?
    
    func showImageUploadDialogWithViewController(vc: UIViewController) {
        
        self.baseVC = vc
        
        if Constants.SHOW_GALLERY_WITH_CAMERA {
            
            self.baseVC?.view.endEditing(true)
            
            let alert = UIAlertController(title: NSLocalizedString("", comment: ""), message: NSLocalizedString("Capture Photo", comment: ""), preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: NSLocalizedString("Gallery", comment: ""), style: .default, handler: { action in
                self.checkPhotoLibraryPermission(vc: self.baseVC!)
            }))
            
            alert.addAction(UIAlertAction(title: NSLocalizedString("Camera", comment: ""), style: .default, handler: { action in
                self.imageUsingCameraWith(vc: self.baseVC!)
            }))
            alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil))
            
            vc.present(alert, animated: true)
        }
        else {
            self.imageUsingCameraWith(vc: vc)
        }
    }
    
    // MARK:- Taking Image Using Photo Library
    func imageUsingPhotoLibraryWithViewController(animated:Bool) {
        CommonHandler.shared().showFloatingButton(hide: true)

        self.imagePickerController = UIImagePickerController()
        self.imagePickerController?.delegate = self
        self.imagePickerController?.sourceType = .photoLibrary
        self.baseVC?.present(self.imagePickerController!, animated: true, completion: nil)
    }
    
    // MARK:- Taking Image Using Camera
    func openCameraAnimated(animated:Bool) {
        CommonHandler.shared().showFloatingButton(hide: true)

        self.imagePickerController = UIImagePickerController()
        self.imagePickerController?.delegate = self
        self.imagePickerController?.sourceType = .camera
        
        if self.showOverlay {
            let overlayView: CameraOverlayView = .fromNib()
            overlayView.setProperties(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height, delegate: self)
            self.imagePickerController?.cameraOverlayView = overlayView
            self.imagePickerController?.allowsEditing = false //so whatever image captured is final and user will have no option to retake.
            self.imagePickerController?.showsCameraControls = false //so after capturing photo, it will directly call the imagePickerController delegate
        }
        else {
            self.imagePickerController?.allowsEditing = true
            self.imagePickerController?.showsCameraControls = true
        }
        self.baseVC?.present(self.imagePickerController!, animated: animated, completion: nil)
    }
    
    func checkPhotoLibraryPermission(vc: UIViewController) {
        
        self.baseVC = vc
        
        let status = PHPhotoLibrary.authorizationStatus()
        
        switch status {
        case .authorized:
            DispatchQueue.main.async {
                self.imageUsingPhotoLibraryWithViewController(animated: true)
            }
            
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { (authorizationStatus) in
                if authorizationStatus == .authorized {
                    DispatchQueue.main.async {
                        self.imageUsingPhotoLibraryWithViewController(animated: true)
                    }
                }
                else {
                    DispatchQueue.main.async {
                        CommonAlert.shared().showPhotosPermissionAlert()
                    }
                }
            }
            
        default:
            DispatchQueue.main.async {
                CommonAlert.shared().showPhotosPermissionAlert()
            }
        }
    }
    
    func checkCameraPermission() {
        
        let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        if authStatus == .authorized {
            DispatchQueue.global().async {
                //load your data here.
                DispatchQueue.main.async {
                    self.openCameraAnimated(animated: true)
                }
            }
        }
        else {
            AVCaptureDevice.requestAccess(for: .video) { (granted) in
                if granted {
                    DispatchQueue.global().async {
                        //load your data here.
                        DispatchQueue.main.async {
                            self.openCameraAnimated(animated: true)
                        }
                    }
                }
                else {
                    DispatchQueue.global().async {
                        //load your data here.
                        DispatchQueue.main.async {
                            CommonAlert.shared().showCameraPermissionAlert()
                        }
                    }
                }
            }
        }
    }
    
    func imageUsingCameraWith(vc: UIViewController) {
        
        self.baseVC = vc
        
        if !UIImagePickerController.isSourceTypeAvailable(.camera) {
            CommonAlert.shared().showAlert(message: NSLocalizedString("Sorry camera not available on device", comment: ""))
        }
        else {
            self.checkCameraPermission()
        }
    }
}

extension PhotoManager: CameraOverlayDelegate {
    func captureButtonAction() {
        self.imagePickerController?.takePicture()
    }
    
    func closeButtonAction() {
        self.imagePickerController?.dismiss(animated: true)
        self.imagePickerController = nil;
        
        CommonHandler.shared().showFloatingButton()
    }
}

extension PhotoManager: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        var image: UIImage?
        
        if (picker.isEditing)   { image = info[.editedImage] as? UIImage }
        else                    { image = info[.originalImage] as? UIImage }
        
        picker.dismiss(animated: false)
        
        CommonHandler.shared().showFloatingButton()

        if let image = image {
            if isCroppingAllowed {
                CommonHandler.shared().showFloatingButton(hide: true)

                let vc = CropViewController(croppingStyle: isCircularCropping ? .circular : .default, image: image)
                vc.title = "Crop Document"
                vc.delegate = self
                self.baseVC?.modalPresentationStyle = .fullScreen
                self.baseVC?.present(vc, animated: true, completion: nil)
            }
            else {
                self.delegate?.didFinishPickingImage(image: image)
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
        
        CommonHandler.shared().showFloatingButton()
    }
}

extension PhotoManager: CropViewControllerDelegate {
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        
        cropViewController.dismiss(animated: true)
        self.delegate?.didFinishPickingImage(image: image)
        
        CommonHandler.shared().showFloatingButton()
    }
}
