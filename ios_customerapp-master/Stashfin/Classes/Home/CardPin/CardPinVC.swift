//
//  CardPinVC.swift
//  Stashfin
//
//  Created by Mac Mini on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CardPinVC: UIViewController {
    
    @IBOutlet weak var otpTitleLabel: UILabel!
    @IBOutlet weak var titleDescLabel: UILabel!
    
    @IBOutlet weak var otpView: MobileSendOTPView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.CARD_PIN.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Card Pin" , showBack: true , showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        otpTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        otpTitleLabel.text = "OTP"
        
        titleDescLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleDescLabel.text = "We will send an OTP to validate your mobile number"
        titleDescLabel.textColor = .darkGray
        
        otpView.setProperties(showOtp: true, delegate: self, placeHolder: "Enter OTP", type: .OTP_BANK)
        
        showHideOTPView(show: false)
    }
    
    private func showHideOTPView(show: Bool = true, showVoiceOTP: Bool = false) {
        otpView.isHidden = !show
        otpView.setVoiceOtpButton(hide: !showVoiceOTP)
        
        self.buttonView.setProperties(nextBtnTitle: show ? "Verify" : "Generate OTP", delegate: self, tag: show ? 100 : 101)
        
        if show {
            otpView.startTimer()
        }
    }
    
    private func callSendOTPService() {
        let param = ["mode" : "sendCardPinChangeOtp"]
        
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
        
        let param: [String : String] = ["mode"    : "submitCardChangePinOtp",
                                        "otp"     : otpView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, (status.uppercased() == "OTP_MATCHED" || status.uppercased() == "OTP_VERIFIED") {
                
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                
                if let vc = st.instantiateViewController(withIdentifier: "EnterNewPinVC") as? EnterNewPinVC {
                    vc.setData(otp: self.otpView.getFieldValue())
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension CardPinVC: MobileSendOTPViewDelegate {
    func sendVoiceOtp() {
        callVoiceOTPService()
    }
    
    func sendOtp() {
        callSendOTPService()
    }
    
    func onMobileChangeResetFields() {
        
    }
}

extension CardPinVC: NextButtonDelegate {
    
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
            callSendOTPService()
        }
    }
}
