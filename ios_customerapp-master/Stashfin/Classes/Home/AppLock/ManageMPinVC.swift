//
//  ManageMPinVC.swift
//  Stashfin
//
//  Created by Mac New on 25/07/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ManageMPinVC: UIViewController {

    @IBOutlet weak var enableDisableBV: NextButtonView!
    @IBOutlet weak var changeBV: NextButtonView!
    @IBOutlet weak var continueBV: NextButtonView!

    @IBOutlet weak var headingLabel: UILabel!

    private var fromDirectLogin = false
    
    let ENABLE_BUTTON_TAG = 10001
    let DISABLE_BUTTON_TAG = 10002
    let CHANGE_BUTTON_TAG = 10003
    let CONTINUE_BUTTON_TAG = 10004

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.view.backgroundColor = Color.LIGHTER_GRAY
        headingLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        updateView()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Manage M-PIN", showBack: false, showMenu: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(fromDirectLogin: Bool) {
        self.fromDirectLogin = fromDirectLogin
    }
    
    private func updateView(showContinue: Bool = false) {
        
        if StoredData.shared().getMPINStatus() {
            enableDisableBV.setProperties(nextBtnTitle: "DISABLE M-PIN", delegate: self, tag: DISABLE_BUTTON_TAG)
            changeBV.setProperties(nextBtnTitle: "CHANGE", buttonBGColor: .black, delegate: self, tag: CHANGE_BUTTON_TAG)
            changeBV.isHidden = false

            headingLabel.text = "Change or disable 4-digit M-PIN if you face any issue in login with M-PIN"
        }
        else {
            enableDisableBV.setProperties(nextBtnTitle: "ENABLE M-PIN", delegate: self, tag: ENABLE_BUTTON_TAG)
            changeBV.isHidden = true
            
            headingLabel.text = "Enable your 4-digit M-PIN to login to your app in a more secure and faster manner"
        }
        
        if showContinue {
            continueBV.setProperties(nextBtnTitle: "CONTINUE", buttonBGColor: .black, delegate: self, tag: CONTINUE_BUTTON_TAG)
        }
        
        continueBV.isHidden = !showContinue
    }
}

extension ManageMPinVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if tag == DISABLE_BUTTON_TAG {
            var options = ALOptions()
            options.onSuccessfulDismiss = { (mode: ALMode?) in
                if mode != nil {
                    self.updateView(showContinue: StoredData.shared().getMPINStatus())
                }
            }
            
            AppLockVC.openScreen(with: .deactive, and: options)
        }
        else if tag == ENABLE_BUTTON_TAG {
            var options = ALOptions()
            options.onSuccessfulDismiss = { (mode: ALMode?) in
                if mode != nil {
                    if self.fromDirectLogin {
                        CommonHandler.shared().navigationHandleBasedOnLoginData(fromLogin: true)
                    }
                    
                    self.updateView(showContinue: StoredData.shared().getMPINStatus())
                }
            }
            
            AppLockVC.openScreen(with: .create, and: options)
        }
        else if tag == CHANGE_BUTTON_TAG {
            var options = ALOptions()
            options.onSuccessfulDismiss = { (mode: ALMode?) in
                if mode != nil {
                    self.updateView(showContinue: true)
                }
            }

            AppLockVC.openScreen(with: .change, and: options)
        }
        else if tag == CONTINUE_BUTTON_TAG {
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                menuVC.moveToHomeVC()
            }
        }
    }
}
