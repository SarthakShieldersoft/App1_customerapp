//
//  CardPopupView.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class LOCErrorPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var creditReportButtonView: NextButtonView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet var bgButton: UIButton!
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(message: String, errorCode: String? = nil, showTicket: Bool, enableDismissOnTouch: Bool = false) {
        buttonView.isHidden = !showTicket
        buttonView.setProperties(nextBtnTitle: "Create Ticket", delegate: self, tag: 1001)
        buttonView.updateWidthConstraint(multiplier: 0.7)

        if let errorCode = errorCode, errorCode.uppercased() == "LOC_050" {
            if CommonHandler.shared().checkPCREnabled() {
                creditReportButtonView.isHidden = false

                self.creditReportButtonView.setProperties(nextBtnTitle: "Check Your Credit Report", buttonBGColor: !self.buttonView.isHidden ? Color.MILD_GREEN : Color.DARK_RED, delegate: self, tag: 1002)
                self.creditReportButtonView.updateWidthConstraint(multiplier: 0.7)
            }
        }
        else {
            creditReportButtonView.isHidden = true
        }
        
        staticLabel1.font = CustomFont.shared().GETFONT_REGULAR(17)
        staticLabel1.text = message

        bgButton.isEnabled = enableDismissOnTouch
    }

    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        closeButtonClicked(sender)
    }
}

extension LOCErrorPopupView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == 1001 {
            self.alpha = 0

            let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
            let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())

            let vc = WebPageVC()
            vc.setData(url: ServiceUrl.MAIN_WEB_URL + "customer-service/miscellaneous?" + "auth_token=" + token + "&device_id=" + deviceId, urlType: .WEB_LINK)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if tag == 1002 {
            self.alpha = 0

            if StoredData.shared().loginDataModel?.pcr_active_subscriber == true {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
            }
            else {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRIntroVC", storyboardName: Storyboard.PCR), animated: true)
            }
        }
    }
}

