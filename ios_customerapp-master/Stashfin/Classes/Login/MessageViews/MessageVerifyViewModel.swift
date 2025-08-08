//
//  MessageVerifyModel.swift
//  Stashfin
//
//  Created by Kethan on 25/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

protocol MessageActionProtocol: AnyObject {
    func resend()
    func continueWithOTP()
    func onSuccess(dataModel: LoginModelClasses.UserModel?)
    func onShowError()
    func changeNumberAction()
    func raiseTicketAction()
}

import Foundation
import Bond

class MessageVerifyViewModel {
    let count = Observable<Int>(0)
    var reverseOtpModel: LoginModelClasses.UserModel?
    let canContinue = Observable(false)
    
    func checkOTPStatus(phone: String, token: String) {
        var param = [String: String]()
        param["mode"]       = "validate_reverse_otp"
        param["phone"]      = phone
        param["device_id"]  = CommonUtils.shared().getDeviceID()
        param["source"]     = CommonUtils.shared().getSourceOS()
        param["token"]      = token
        
#if SENTINEL
        param["app_type"] = "army"
#endif
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, success: { [weak self] (header, responseObj) in
            guard let `self` = self else { return }
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoginModelClasses.UserModel.self) { [weak self] data in
                    
                    if data.token_recived == true {
                        self?.reverseOtpModel = data
                        self?.canContinue.value = true
                    }
                }
            }
            
        }, failure: { error, responseObj in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { _ in
            
        })
    }
    
}
