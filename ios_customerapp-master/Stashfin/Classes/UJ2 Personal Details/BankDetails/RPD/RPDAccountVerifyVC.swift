//
//  RPDAccountVerifyVC.swift
//  Stashfin
//
//  Created by Mac on 30/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

class RPDAccountVerifyVC: UIViewController {

    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var enterBankDetailsButton: UIButton!
    
    private var upiLink = ""
    private var upiID = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.ADD_BANK_ACCOUNT.rawValue
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_show_setu_page", parameters: ["action" : "page_open"])

        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        headingLabel.text = "Bank account verification"
        headingLabel.textColor = Color.DARK_BLUE

        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSMutableAttributedString(string: "Verify with UPI\n\n", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(21)]))
        attributedText.append(NSMutableAttributedString(string: "To verify your bank account, complete a payment of \("1".formatCurrency) on your UPI app - PhonePe, Google Pay etc.\n\nDon't worry, we will refund the payment of \("1".formatCurrency) within 48 hours.\n\n", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)]))
        attributedText.append(NSMutableAttributedString(string: "Please choose a UPI app that is linked to the bank account you want to verify.", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(17)]))

        descriptionLabel.attributedText = attributedText
        
        buttonView.setProperties(nextBtnTitle: "OPEN UPI APP", delegate: self)
        
        if let showManualBankFilling = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .rpd_banking, subKey: "showManualBankFilling") as? Bool, showManualBankFilling {
            enterBankDetailsButton.setTitle("Enter Bank Account Details", for: .normal)
            enterBankDetailsButton.setUnderline()
        }
        else {
            enterBankDetailsButton.isHidden = true
        }
        
        //If user has already done payment - show confirmation screen with bank details popup
        if haveSavedData() {
            CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RPDPaymentConfirmationVC", storyboardName: Storyboard.USERJ2), animated: false)
        }
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .bank_account_details)
    }
    
    private func haveSavedData() -> Bool {
        if let custID = StoredData.shared().getCustomerID() {
            let key = "\(UserDefaultKey.RPD_PAYMENT_SUCCESS)_\(custID)"
            
            if let _ = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? [String : Any] {
                return true
            }
        }
        
        return false
    }
    
    private func moveToBankDetailsScreen() {
        CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BankDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
    }
    
    @IBAction func enterBankDetailsButtonAction(_ sender: Any) {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_action", parameters: ["action" : "enter_account_details"])

        moveToBankDetailsScreen()
    }
    
    private func checkUPIApps() -> Bool {
        if UIApplication.shared.canOpen(URL(string: "upi://")!) {
            return true
        }
        return false
    }
    
    private func openUPIAppsPopup() {
        let popupView: RPDPopUp = .fromNib()
        popupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        popupView.setProperties(upiLink: self.upiLink, upiID: self.upiID)
        self.view.addSubview(popupView)
        popupView.showPopup()
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_action", parameters: ["action" : "open_upi_app"])
    }
    
    private func createSetuUPILink() {
        Webservices.shared().setuRPDVerify(success: { (responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String
            {
                if status.uppercased() == "BAV_REVERSE_PENNY_DROP_CREATED"
                {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_api", parameters: ["action" : "setu_upi_link_generation",
                                                                                                     "status" : "success"])

                    if let id = dictionary["id"] as? String, let upiLink = dictionary["upiLink"] as? String {
                        self.upiLink = upiLink
                        self.upiID = id
                        self.openUPIAppsPopup()
                    }
                }
                else {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_api", parameters: ["action" : "setu_upi_link_generation",
                                                                                                     "status" : "fail"])

                    CommonAlert.shared().showAlert(message: status)
                }
            }
            
        }, failure: { (error) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        })
    }
}

extension RPDAccountVerifyVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if checkUPIApps() {
            if self.upiLink.isEmpty || self.upiID.isEmpty {
                createSetuUPILink()
            }
            else {
                openUPIAppsPopup()
            }
        }
        else {
            CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_action", parameters: ["action" : "no_upi_app_installed"])

            CommonAlert.shared().showAlert(message: "No UPI app available on your device. Kindly enter bank account details manually", okAction: { action in
                self.moveToBankDetailsScreen()
            })
        }
    }
}
