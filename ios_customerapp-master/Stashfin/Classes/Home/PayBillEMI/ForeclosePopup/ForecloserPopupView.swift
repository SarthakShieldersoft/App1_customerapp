//
//  ForecloserPopupView.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ForecloserPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var noteLabel: UILabel!
    
    func setProperties(width: CGFloat, height: CGFloat) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        titleLabel.text = "I want to prepay my dues / foreclose"
        
        textView.font = CustomFont.shared().GETFONT_REGULAR(17)
        textView.layer.cornerRadius = 10
        textView.layer.borderWidth = 1
        textView.layer.borderColor = UIColor.lightGray.cgColor
        textView.placeholder = "Let us know your reason for this request"
        
        setButtonProperties(btn: cancelButton)
        cancelButton.setTitle("CANCEL", for: .normal)
        
        setButtonProperties(btn: submitButton)
        submitButton.setTitle("SUBMIT", for: .normal)
        
        noteLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        noteLabel.text = "*Our customer support team will contact you"
    }
    
    private func setButtonProperties(btn: UIButton) {
        
        btn.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        btn.backgroundColor = .black
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 20
    }
    
    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4) {
            self.popupView.alpha = 1
            self.popupView.frame.origin.y -= 100
        }
    }
    
    @IBAction func submitButtonClicked(_ sender: UIButton) {
        textView.resignFirstResponder()
        
        if textView.text.isEmpty || textView.text.count <= 10 {
            CommonAlert.shared().showAlert(message: "Please enter at least 10 characters in reason to foreclose")
        }
        else {
            forecloseRequestService()
        }
    }
    
    @IBAction func cancelButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    private func forecloseRequestService() {
        
        let param: [String: String] = ["mode"       : "forecloseLoanRequest",
                                       "comment"    : textView.text]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            CommonAlert.shared().showAlert(message: "Your foreclose request has been submitted successfully. Our team will reach out to you shortly.", okTitle: "Ok", okAction: { (action) in
                
                self.alpha = 0
                
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC()
                }
            })
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}
