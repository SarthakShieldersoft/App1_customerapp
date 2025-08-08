//
//  CommonAlert.swift
//  Stashfin
//
//  Created by Mac on 12/12/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation

class CommonAlert: NSObject {
    
    private static var instance: CommonAlert?
    
    static func shared() -> CommonAlert{
        if instance == nil {
            instance = CommonAlert()
        }
        return instance!
    }
    
    func showAlert(title: String? = nil, message: String, okTitle: String = "Ok", cancelTitle: String? = nil, dismissTitle: String? = nil, okAction: ((_: UIAlertAction) -> Void)? = nil, cancelAction: ((_: UIAlertAction) -> Void)? = nil) {
        
        if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
            vc.view.endEditing(true)
            
            var okHandler = okAction
            var cancelHandler = cancelAction
            
            var titleString = title
            
            if okHandler == nil { okHandler = {_ in } }
            if cancelHandler == nil { cancelHandler = {_ in } }
            
            if titleString == nil { titleString = "" }
            
            let alertView = UIAlertController(title: titleString, message: message, preferredStyle: UIAlertController.Style.alert)
            alertView.addAction(UIAlertAction(title: okTitle, style: .default, handler: okHandler))
            
            if let cancelTitleString = cancelTitle {
                alertView.addAction(UIAlertAction(title: cancelTitleString, style: .default, handler: cancelHandler))
            }
            
            if let dismissTitleString = dismissTitle {
                alertView.addAction(UIAlertAction(title: dismissTitleString, style: .default))
            }
            
            vc.present(alertView, animated: true, completion: nil)
        }
    }    
    
    func showCameraPermissionAlert() {
        CommonAlert.shared().showAlert(title: "Unable to access the camera", message: "To enable access, go to Settings > Privacy > Camera and turn on camera access for this app.", okTitle: "Ok", cancelTitle: "Cancel", okAction: { okAction in
            
            if let url = URL.init(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        })
    }
    
    func showPhotosPermissionAlert() {
        showAlert(message: "Please allow Stashfin application to access photos in privacy settings")
    }
    
    func showOfflineAlert() {
        showAlert(message: "Your internet connection seems not working. Please try when internet is working")
    }
    
    func showAlertForInvalidSession()
    {
        if StoredData.shared().isLoggedIn {
            showAlert(title: NSLocalizedString("INVALID SESSION", comment: ""), message: NSLocalizedString("Your session has been expired. Kindly login again", comment: ""), okAction: { _ in
                
                CommonHandler.shared().presentLoginViewController()
            })
        }
    }
}
