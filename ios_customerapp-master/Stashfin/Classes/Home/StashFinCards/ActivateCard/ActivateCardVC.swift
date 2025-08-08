//
//  ActivateCardVC.swift
//  Stashfin
//
//  Created by Mac Mini on 20/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ActivateCardVC: UIViewController {
    
    @IBOutlet weak var cardView: CustomCardView!
    @IBOutlet weak var staticLabel: UILabel!
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var cardNumberView: CustomTextFieldView!
    @IBOutlet weak var otpView: MobileSendOTPView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var cardType: CardType!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.ACTIVATE_CARD.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Activate Card", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(cardType: CardType) {
        self.cardType = cardType
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY

        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        staticLabel.text = "We will send an OTP to validate your mobile number"
        staticLabel.textColor = .darkGray
        
        if cardType == .Physical {
            setRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.physical)
            
            cardNumberView.setProperties(placeHolder: "Enter Card Number", type: .CARD, showRightIcon: true)
        }
        else {
            setRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.virtual)

            cardNumberView.setProperties(placeHolder: "Virtual Card Number", type: .Number)
            cardNumberView.enableTextField(isEnabled: false)
            cardNumberView.setFieldValue(text: "xxxx xxxx xxxx")
        }
        
        otpView.setProperties(showOtp: true, delegate: self, placeHolder: "Enter OTP", type: .OTP_BANK)
        
        showHideOTPView(show: false)
    }
    
    private func setRespectiveCardView(model: LoanModel.CardModel.Cards.PhysicalVirtualModel?) {
        let name = "User Name".uppercased()
        let number = "XXXXXXXXXXXXXXXX"
        let expiry = "10/21"

        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: "", cardType: cardType, showCardBanner: false)
    }
    
    private func showHideOTPView(show: Bool = true, showVoiceOTP: Bool = false) {
        otpView.isHidden = !show
        otpView.setVoiceOtpButton(hide: !showVoiceOTP)
        if !otpView.isHidden, cardType == .Virtual {
            CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.VIRTUAL_CARD_OTP_ACTIVATE.rawValue
        }
        
        self.buttonView.setProperties(nextBtnTitle: show ? "Activate" : "Send OTP", delegate: self, tag: show ? 100 : 101)
        
        if show {
            staticLabel.text = "We are sending an OTP to validate your mobile number. Hang on!"
            otpView.startTimer()
        }
    }
    
    private func callSendOTPService() {
        var param = ["mode"         : "submitCardNo",
                     "cardNo"       : (cardType == .Physical ? cardNumberView.getFieldValue() : "0000000000000000"),
                     "card_type"    : (cardType == .Physical ? Constants.PHYSICAL_CARD_TYPE : Constants.VIRTUAL_CARD_TYPE)]
        
        if let entityId = StoredData.shared().cardDataModel?.new_vendor?.details?.entityId {
            param["entity_id"] = entityId
        }
        else {
            param["entity_id"] = CommonUtils.shared().getValidatedString(string:  StoredData.shared().cardDataModel?.card_details?.entityId)
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let message = dictionary["msg"] as? String {
                    CommonAlert.shared().showAlert(message: message)
                }
                
                if let showVoiceOtp = dictionary["show_voice_otp"] as? Bool {
                    self.showHideOTPView(showVoiceOTP: showVoiceOtp)
                }
                else {
                    self.showHideOTPView()
                }
            }
            
        }, failure: { (error, responseObj) in
            
            self.otpView.stopTimer()

            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callVoiceOTPService() {
        
        let param = ["mode"             : "send_voice_otp_v2",
                     "voice_otp_type"   : "card"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                
                CommonAlert.shared().showAlert(message: "Voice OTP has been sent successfully")
                self.otpView.startTimer()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callSubmitService() {
        
        var param: [String : String] = ["mode"      : "submitCardOtp",
                                        "cardNo"    : (cardType == .Physical ? cardNumberView.getFieldValue() : "0000000000000000"),
                                        "card_type" : (cardType == .Physical ? Constants.PHYSICAL_CARD_TYPE : Constants.VIRTUAL_CARD_TYPE),
                                        "otp"       : otpView.getFieldValue()]
        
        if let entityId = StoredData.shared().cardDataModel?.new_vendor?.details?.entityId {
            param["entity_id"] = entityId
        }
        else {
            param["entity_id"] = CommonUtils.shared().getValidatedString(string:  StoredData.shared().cardDataModel?.card_details?.entityId)
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, (status.uppercased() == "OTP_MATCHED" || status.uppercased() == "OTP_VERIFIED") {
                
                let popupView: ActivateCardSuccessView = .fromNib()
                popupView.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, cardType: self.cardType)
                self.view.addSubview(popupView)
                popupView.showPopup()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension ActivateCardVC: MobileSendOTPViewDelegate {
    func sendVoiceOtp() {
        callVoiceOTPService()
    }
    
    func sendOtp() {
        callSendOTPService()
    }
    
    func onMobileChangeResetFields() {
        
    }
}

extension ActivateCardVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if tag == 100 {
            //Verify Action
            //BANK OTP SHOULD BE MIN 4
            if otpView.getFieldValue().count < Constants.OTP_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_OTP)
                return
            }
            callSubmitService()
        }
        else if tag == 101 {
            //Send OTP
            if cardType == .Physical, cardNumberView.getFieldValue().count != Constants.CARD_LENGTH {
                CommonAlert.shared().showAlert(message: "Please enter valid \(Constants.CARD_LENGTH)-digit card number")
                return
            }
            callSendOTPService()
        }
    }
}
