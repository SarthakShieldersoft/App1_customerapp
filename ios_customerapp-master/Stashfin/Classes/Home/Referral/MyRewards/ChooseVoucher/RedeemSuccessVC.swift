//
//  RedeemSuccessVC.swift
//  Stashfin
//
//  Created by Mac New on 08/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RedeemSuccessVC: UIViewController {
    
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    private func setupView() {
        staticLabel1.font = CustomFont.shared().GETFONT_BOLD(30)
        staticLabel1.text = "Congratulations!"
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "We have received your redemption request.", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nYour Voucher will be assigned to you with in 48 hours", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        

        fullAttributedString.append(NSAttributedString(string: "\n\nPlease visit the \"My Vouchers\" section from the 'Stashfin Rewards Club' page", attributes: [.font: CustomFont.shared().GETFONT_BOLD(20)]))
        
        staticLabel2.attributedText = fullAttributedString
        
        self.buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
    }
}

extension RedeemSuccessVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC()
        }
        else {
            Webservices.shared().fetchLoginData { isSuccess in
                if isSuccess {
                    CommonHandler.shared().navigationHandleBasedOnLoginData()
                }
            }
        }
    }
}


