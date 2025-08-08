//
//  EnterNewPinVC.swift
//  Stashfin
//
//  Created by Mac Mini on 18/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class EnterNewPinVC: UIViewController {
    
    @IBOutlet weak var staticLabel: UILabel!
    
    @IBOutlet weak var newPinView: CustomTextFieldView!
    @IBOutlet weak var confirmPinView: CustomTextFieldView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var otpValue: String!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Card Pin", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(otp: String) {
        self.otpValue = otp
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        buttonView.setProperties(nextBtnTitle: "Set PIN", delegate: self)
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Generate PIN",
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        attributedString.append(NSAttributedString(string: "\n\nEnter your new 4-digit PIN below",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        staticLabel.attributedText = attributedString
        
        newPinView.setProperties(placeHolder: "Enter New Pin", type: .PIN)
        
        confirmPinView.setProperties(placeHolder: "Confirm Pin", type: .PIN)        
    }
    
    private func callSubmitService() {
        
        let param: [String : String]  = ["mode"    : "changeCardPin",
                                         "otp"     : self.otpValue,
                                         "newPin"  : newPinView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            CommonAlert.shared().showAlert(message: "Your card PIN has been changed successfully", okAction: { (action) in
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC()
                }
            })
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension EnterNewPinVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if newPinView.getFieldValue().count != 4 || newPinView.getFieldValue() != confirmPinView.getFieldValue() {
            CommonAlert.shared().showAlert(message: "Please enter same 4-digit PIN in new PIN and confirm PIN")
        }
        else {
            callSubmitService()
        }
    }
}
