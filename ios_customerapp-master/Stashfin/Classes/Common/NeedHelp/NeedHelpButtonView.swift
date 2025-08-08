//
//  NeedHelpButtonView.swift
//  Stashfin
//
//  Created by Mac Mini on 15/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

enum NeedHelpPage: String {
    case verify_mobile          = "verify_mobile"
    case basic_referral         = "basic_referral"
    case forgot_password        = "forgot_password"
    case fcr_recommendation     = "fcr_recommendation"
    case snooze_emi             = "snooze_emi"
    case congratulation         = "congratulation"
    case personal_professional  = "personal_professional"
    case upload_document        = "upload_document"
    case bank_account_verify    = "bank_account_verify"
    case basic_preview          = "basic_preview"
    case bank_perfios           = "bank_perfios"
    case professional_salary    = "professional_salary"
    case professional_business  = "professional_business"
    case penny_drop             = "penny_drop"
    case select_plan            = "select_plan"
    case re_upload_document     = "re_upload_document"
    case repayment_plan         = "repayment_plan"
    case referral_program       = "referral_program"
    case special_offer          = "special_offer"
    case emi_payment            = "emi_payment"
    case enach                  = "enach"
    case allow_access           = "allow_access"
    case reject                 = "reject"
    case map_pickup             = "map_pickup"
    case personal               = "personal"
    case signature              = "signature"
    case refer_earn             = "refer_earn"
    case okyc                   = "okyc"
    case bank_account_details   = "bank_account_details"
}

class NeedHelpButtonView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var helpButton: UIButton!

    private var pageName: NeedHelpPage!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("NeedHelpButtonView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(pageName: NeedHelpPage) {
        self.pageName = pageName
        
        helpButton.setButtonTextAndRightIcon(title: "Need some help?  ", image: "play_red_circle")
        helpButton.setUnderline()
    }
    
    func showHelpButton() -> Bool {
        return CommonHandler.shared().hasHelpVideoFor(page: self.pageName)
    }
    
    @IBAction func helpButtonClicked(_ sender: Any) {
        CommonHandler.shared().needHelpButtonAction(pageName: self.pageName)
    }
}
