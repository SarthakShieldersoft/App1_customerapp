//
//  Webservices.swift
//  Stashfin
//
//  Created by Mac on 20/09/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit
import Firebase


class Webservices {
    
    public let ENABLE_SSL_PINNING = false //SK Change - true For VAPT
    
    private static var instance: Webservices?
    
    static func shared() -> Webservices {
        if instance == nil {
            instance = Webservices()
        }
        return instance!
    }
    
    private func getDefaultHeaders(urlString: String) -> [String : String] {
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        
        var contentType = "application/x-www-form-urlencoded"
        
        if urlString.contains(ServiceUrl.BASE_ROUTE_V3_API_URL) {
            contentType = "application/json"
        }
        
        return ["Accept"            : "application/json",
                "Content-Type"      : contentType,
                "auth_token"        : token,
                "device_id"         : CommonUtils.shared().getDeviceID(),
                "source"            : CommonUtils.shared().getSourceOS(),
                "version"           : "v2",
                "device_version"    : ServiceUrl.API_VERSION]
    }
    
    func POST(urlString: String, headers: [String : String]? = nil, paramaters: [String : Any]? = nil, httpMethod: String = "POST", autoHandleLoader: Bool? = nil, allowOfflineAlert: Bool = true, requestTimeOut: TimeInterval? = nil, success:@escaping (_ headerDetail: [String : String]?, _ responseObject: Any) -> Void, failure: @escaping (_ error: String?, _ responseObject: Any?) -> Void, noNetwork: @escaping (_ error: Bool?) -> Void) {
        
        if ReachabilityManager.isReachable() {
            
            self.showLoader(showLoader: autoHandleLoader)
            var postData: Data?
            
            if let paramaters = paramaters
            {
                if urlString.contains(ServiceUrl.BASE_ROUTE_V3_API_URL) {
                    CommonUtils.shared().JSONtoData(jsonObject: paramaters) { data in
                        postData = data
                    }
                }
                else {
                    var paramString = (paramaters.compactMap({(key, value) -> String in
                        let values = getEncodedValue(value: handleExceptionalCharacters(value: "\(value)"))
                        return "\(key)=\(values)"
                        
                    }) as Array).joined(separator: "&")
                    
                    
                    if urlString.contains(ServiceUrl.BASE_ROUTE_V2_API_URL) {
                        
                        let paramsChecksum = (paramaters.compactMap({(key, value) -> String in
                            return "\(key)=\(handleExceptionalCharacters(value: "\(value)"))"
                            
                        }) as Array).joined(separator: "&")
                        
                        paramString = paramString + "&checksum=\(paramsChecksum.hmac())"
                    }
                    
                    postData = paramString.data(using: .utf8)
                }
            }
            
            var requestTimeOutValue: TimeInterval
            if let timeOut = requestTimeOut {
                requestTimeOutValue = timeOut
            }
            else {
                requestTimeOutValue = 30.0
            }
            
            let request = NSMutableURLRequest(url: NSURL(string: urlString)! as URL,
                                              cachePolicy: .useProtocolCachePolicy,
                                              timeoutInterval: requestTimeOutValue)
            request.httpMethod = httpMethod
            request.httpBody = postData
            request.httpShouldHandleCookies = false
            
            if headers == nil {
                request.allHTTPHeaderFields = getDefaultHeaders(urlString: urlString)
            }
            else {
                request.allHTTPHeaderFields = headers
            }
            
            print("\n\n\nURL = \(urlString)\n\nRequest Header = \(request.allHTTPHeaderFields ?? [:])")
            print("\nRequest =======>>>>",CommonUtils.shared().dataToString(data: postData))
            
            var session = URLSession.shared
            
            if ENABLE_SSL_PINNING {
                session = URLSession(configuration: .default, delegate: NSURLSessionPinningDelegate(), delegateQueue: nil)
            }
            
            let dataTask = session.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
                if error == nil {
                    
                    if let httpResponse = response as? HTTPURLResponse, let headerDetail = httpResponse.allHeaderFields as? [String : String], httpResponse.statusCode == 200 {
                        
                        do {
                            let jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableContainers)
                            
                            if let mode = paramaters?["mode"] as? String, (mode == "login" || mode == "register_v2" || mode == "getLoginData" || mode == "validate_mpin" || mode == "validate_reverse_otp") {
                                if let dictionary = jsonObject as? [String : Any], let token = dictionary["auth_token"] as? String {
                                    CommonUtils.shared().saveData(value: token, key: UserDefaultKey.AUTH_TOKEN)
                                }
                            }
                            
                            self.hideLoader(hideLoader: autoHandleLoader)
                            
                            DispatchQueue.main.async { success(headerDetail, jsonObject) }
                            
                            print("Response =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)
                            self.logCrashalyticsData(status: String(httpResponse.statusCode), data: data, mode: paramaters?["mode"] as? String)

                            return
                        }
                        catch {}
                    }
                    else {
                        do {
                            print("Error =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)
                            self.logCrashalyticsData(status: "Failed", data: data, mode: paramaters?["mode"] as? String)

                            let jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableContainers)
                            
                            if let dictionary = jsonObject as? [String : Any] {
                                
                                if let status = dictionary["status"] as? String, status == "error", let message = dictionary["message"] as? String {
                                    
                                    self.hideLoader(hideLoader: autoHandleLoader)
                                    
                                    if message.lowercased().contains("login expire") {
                                        DispatchQueue.main.async {
                                            failure(nil, nil)
                                            CommonAlert.shared().showAlertForInvalidSession()
                                        }
                                    }
                                    else {
                                        DispatchQueue.main.async { failure(message, jsonObject) }
                                    }
                                    
                                    return
                                }
                                else if let error = dictionary["error"] as? String {
                                    self.hideLoader(hideLoader: autoHandleLoader)
                                    
                                    if error.lowercased().contains("invalid auth token") || error.lowercased().contains("login expired"){
                                        DispatchQueue.main.async {
                                            failure(nil, nil)
                                            CommonUtils.shared().saveData(value: nil, key: UserDefaultKey.AUTH_TOKEN)
                                            CommonAlert.shared().showAlertForInvalidSession()
                                        }
                                    }
                                    else {
                                        DispatchQueue.main.async { failure(error, jsonObject) }
                                    }
                                    
                                    return
                                }
                                else {
                                    self.hideLoader(hideLoader: autoHandleLoader)
                                    
                                    DispatchQueue.main.async { failure(ServiceUrl.ALERT_SERVICE_ERROR, nil) }
                                    return
                                }
                            }
                        }
                        catch {}
                    }
                }
                
                self.hideLoader(hideLoader: autoHandleLoader)
                self.logCrashalyticsData(status: "Service Error", data: data, mode: paramaters?["mode"] as? String)

                DispatchQueue.main.async { failure(ServiceUrl.ALERT_SERVICE_ERROR, nil) }
            })
            
            dataTask.resume()
        }
        else {
            if allowOfflineAlert {
                CommonAlert.shared().showOfflineAlert()
            }
            DispatchQueue.main.async { noNetwork(true) }
        }
    }
    
    func logCrashalyticsData(status: String, data: Data?, mode: String?) {
        if let data = data {
            let response = NSString(data: data, encoding: String.Encoding.utf8.rawValue)! as String
            Crashlytics.crashlytics().setCustomValue("Response Code: \(status), Response: \(response)", forKey: "Mode: \(mode ?? "")")
        }
    }
    
    /*
     URL = https://eportal.incometax.gov.in/iec/servicesapi/saveEntity

     Request Header = ["Content-Type": "application/json", "Accept": "application/json"]

     Request =======>>>> {"pan":"","createdByUser":"","updatedBy":"linkAadhaarValidationService","updatedByUser":"","preLoginFlag":"Y","serviceName":"linkAadhaarValidationService","createdBy":"linkAadhaarValidationService","aadhaarNumber":"987654345678"}

     Response =======>>>> {"header":{"formName":null},"messages":[{"code":"EF40021","type":"ERROR","desc":"Please enter valid Pan Card Number.","fieldName":null}],"errors":[],"aadhaarNumber":"98XXXXXXXX78","pan":"","preLoginFlag":"Y","createdBy":"linkAadhaarValidationService","updatedBy":"linkAadhaarValidationService","createdByUser":"","updatedByUser":"","isMigrated":"\u0000","sentFlag":"\u0000","status":"\u0000","uidaiDataMismatchFlag":"\u0000"}
     */
    
    func updateAadharPANInfo(aadharNumber: String)
    {
        if ReachabilityManager.isReachable()
        {
            if let url = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .aadhaar_pan_bind, subKey: "url") as? String, !url.isEmpty
            {
                let request = NSMutableURLRequest(url: NSURL(string: url+"saveEntity")! as URL,
                                                  cachePolicy: .useProtocolCachePolicy,
                                                  timeoutInterval: 30.0)
                request.httpMethod = "POST"
                
                var headers: [String : String] = ["Accept"         : "application/json",
                                                  "Content-Type"   : "application/json"]
                
                if let lHeaders = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .aadhaar_pan_bind, subKey: "headers") as? [String : String] {
                    //Keep the new value (value in lHeaders) if there is a duplicate key
                    headers.merge(lHeaders) {(_,new) in new}
                }
                
                request.allHTTPHeaderFields = headers

                print("\n\n\nURL = \(url+"saveEntity")\n\nRequest Header = \(request.allHTTPHeaderFields ?? [:])")

                if let body = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .aadhaar_pan_bind, subKey: "body") as? [String : Any] {
                    var paramString = CommonUtils.shared().JSONToString(jsonObject: body)
                    paramString = paramString.replacingOccurrences(of: "st_aadhar", with: aadharNumber).replacingOccurrences(of: "st_pan", with: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.pan_number))
                    
                    request.httpBody = paramString.data(using: .utf8)
                    
                    print("\nRequest =======>>>>",paramString)
                }
                
                let dataTask = URLSession.shared.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
                    if error == nil {
                        print("Response =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)

                        if let httpResponse = response as? HTTPURLResponse {
                            Webservices.shared().linkAadharPAN(status: "\(httpResponse.statusCode)", data: data)
                        }
                    }
                })
                
                dataTask.resume()
            }
        }
    }
    
    /*
     URL = https://devapi.stashfin.com/v3/link-pan-aadhar

     Request Header = ["auth_token": "3345cc5b0a94576da88ec4d00dd022bbdef0f8c575edb014a748b844f88bd631", "device_version": "225", "source": "ios", "Content-Type": "application/json", "Accept": "application/json", "device_id": "50645055442324155"]

     Request =======>>>> {"data":"{\"header\":{\"formName\":null},\"messages\":[{\"code\":\"EF40077\",\"type\":\"ERROR\",\"desc\":\"Please enter a valid 12 digit Aadhaar number.\",\"fieldName\":null}],\"errors\":[],\"aadhaarNumber\":\"98XXXXXXXX45\",\"pan\":\"HRXXXXXX2R\",\"preLoginFlag\":\"Y\",\"createdBy\":\"linkAadhaarValidationService\",\"updatedBy\":\"linkAadhaarValidationService\",\"createdByUser\":\"HRQPS7372R\",\"updatedByUser\":\"HRQPS7372R\",\"isMigrated\":\"\\u0000\",\"sentFlag\":\"\\u0000\",\"status\":\"\\u0000\",\"uidaiDataMismatchFlag\":\"\\u0000\"}","customer_id":"58905679","status_code":"200"}

     Response =======>>>> {"status":true,"results":{"success":true}}
     */
    private func linkAadharPAN(status: String, data: Data?) {
        let param: [String : Any] = ["status_code"  : status,
                                     "data"         : CommonUtils.shared().dataToString(data: data),
                                     "customer_id"  : CommonUtils.shared().getValidatedString(string: StoredData.shared().getCustomerID())]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V3_API_URL+"link-pan-aadhar", paramaters: param, autoHandleLoader: false, allowOfflineAlert: false, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func checkIFSCCode(code: String, success:@escaping (_ headerDetail: [String : String]?, _ responseObject: Any) -> Void, failure: @escaping (_ error: String?) -> Void) {
        
        if ReachabilityManager.isReachable() {
            self.showLoader(showLoader: true)
            
            let request = NSMutableURLRequest(url: NSURL(string: ServiceUrl.RAZOR_PAY_BASE_URL+code)! as URL,
                                              cachePolicy: .useProtocolCachePolicy,
                                              timeoutInterval: 30.0)
            request.httpMethod = "GET"
            request.allHTTPHeaderFields = ["Accept"        : "application/json",
                                           "Content-Type"  : "application/json"]
            
            let dataTask = URLSession.shared.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
                if error == nil {
                    
                    if let httpResponse = response as? HTTPURLResponse, let headerDetail = httpResponse.allHeaderFields as? [String : String], httpResponse.statusCode == 200 {
                        
                        do {
                            let jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableContainers)
                            
                            self.hideLoader(hideLoader: true)
                            
                            DispatchQueue.main.sync { success(headerDetail, jsonObject) }
                            
//                            print("Response =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)
                            
                            return
                        }
                        catch {}
                    }
                    else {
                        self.hideLoader(hideLoader: true)
                        
                        DispatchQueue.main.async { failure(ToastMessages.IFSC_CODE_NOT_FOUND) }
                        
//                        print("Error =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)
                    }
                }
            })
            
            dataTask.resume()
        }
        else {
            CommonAlert.shared().showOfflineAlert()
        }
    }
    
    func setuRPDVerify(id: String? = nil, httpMethod: String = "POST", autoHandleLoader: Bool? = true, success:@escaping (_ responseObject: Any) -> Void, failure: @escaping (_ error: String?) -> Void) {

        if ReachabilityManager.isReachable() {
            self.showLoader(showLoader: autoHandleLoader)
            var url = ServiceUrl.SETU_RPD_URL
            
            if let id = id {
                url += "/\(id)"
            }
            
            let request = NSMutableURLRequest(url: NSURL(string: url)! as URL,
                                              cachePolicy: .useProtocolCachePolicy,
                                              timeoutInterval: 30.0)
            request.httpMethod = httpMethod
            request.allHTTPHeaderFields = ["x-client-id"        : ServiceUrl.SETU_CLIENT_ID,
                                           "x-client-secret"    : ServiceUrl.SETU_CLIENT_SECRET]

            let dataTask = URLSession.shared.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
                if error == nil {
                    do {
                        let jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableContainers)

                        self.hideLoader(hideLoader: autoHandleLoader)

                        DispatchQueue.main.sync { success(jsonObject) }

                        print("Response =======>>>>",NSString(data: data!, encoding: String.Encoding.utf8.rawValue)! as String)

                        return
                    }
                    catch {}
                }
                
                self.hideLoader(hideLoader: autoHandleLoader)

                DispatchQueue.main.async { failure(ServiceUrl.ALERT_SERVICE_ERROR) }
            })

            dataTask.resume()
        }
        else {
            CommonAlert.shared().showOfflineAlert()
        }
    }
    
    func submitBankDetails(ifscCode: String, accountNo: String, isNew: Bool = false, metaData: [String : Any]? = nil, source: String, autoHandleLoader: Bool? = true, success:@escaping (_ responseObject: Any) -> Void) {
        var param: [String: Any] = ["mode"          : "bank_details",
                                    "ifsc_code"     : ifscCode,
                                    "account_no"    : accountNo,
                                    "is_new"        : isNew ? 1 : 0]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        if let metaData = metaData {
            param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: autoHandleLoader, success: { (header, responseObj) in
            
            /*
             ▿ 0 : 2 elements
             - key : "enach_skip"
             - value : 0
             ▿ 1 : 2 elements
             - key : "bank_id"
             - value :
             ▿ 3 : 2 elements
             - key : "ifsc_code"
             - value : ICIC0000253
             ▿ 4 : 2 elements
             - key : "enach_url"
             - value : https://dev.stashfin.com/surl/LfBOruGLlq?source=app
             ▿ 8 : 2 elements
             - key : "bank_name"
             - value : ICICI Bank
             ▿ 9 : 2 elements
             - key : "account_no"
             - value : 9999999999
             */
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    success(dictionary)
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_api", parameters: ["action"       : "sfin_update_bank_details",
                                                                                                     "status"       : "success",
                                                                                                     "source"       : source])
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_api", parameters: ["action"       : "sfin_update_bank_details",
                                                                                                     "status"       : "fail",
                                                                                                     "source"       : source])
                }
            }
            
        }, failure: { (error, responseObj) in
                        
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in

        })
    }
    
    func updateNotificationClick(notifiationID: String, type: String) {
        let param = ["mode"         : "updateNotificationStatus",
                     "id"           : notifiationID,
                     "clicked_on"   : type]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in },
             noNetwork: { (error) in })
    }
    
    private func handleExceptionalCharacters(value: String) -> String {
        return value.replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: "”", with: "\"")
    }
    
    private func getEncodedValue(value: String) -> String {
        if let encodedString = value.addingPercentEncoding(withAllowedCharacters: .alphanumerics.union(.init(charactersIn: "-._~"))) {
            return encodedString
        }
        else {
            return value
        }
    }
    
    func showLoader(showLoader: Bool? = nil) {
        if showLoader == true {
            DispatchQueue.main.async {
                UIApplication.shared.isNetworkActivityIndicatorVisible = true
                
                if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                    MRProgressOverlayView.showOverlayAdded(to: vc.view, animated: true)
                }
            }
        }
    }
    
    func hideLoader(hideLoader: Bool? = nil) {
        if hideLoader == true {
            DispatchQueue.main.async {
                UIApplication.shared.isNetworkActivityIndicatorVisible = false
                
                if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                    MRProgressOverlayView.dismissAllOverlays(for: vc.view, animated: true)
                }
            }
        }
    }
    
    func callSubmitOtpForFundTransfer(showLoader : Bool , params : [String:Any] , success : @escaping(_ isSuccess:Bool? , _ referenceId : String?) -> Void) {
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, allowOfflineAlert: false) { (header, responseObj) in
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success"{
                    let referenceId  = dictionary["reference_id"] as? String
                    if let amount  = dictionary["balance_on_card"] as? String, let dounleVal = Double(amount) {
                        StoredData.shared().setBalanceOnCard(balance: dounleVal)
                    }
                    success(true , referenceId)
                }
                else if let status = dictionary["status"] as? String , status.lowercased() == "error"{
                    success(false,nil)
                }
                else {
                    success(nil,nil)
                }
            }
        } failure: { (error, responseObj) in
            success(false, nil)
        } noNetwork: { (noNetwork) in
            success(false , nil)
        }
    }
    
    func callGetCustomerPayee(params:[String:Any] , showLoader : Bool , success : @escaping(_ parsedJson: [BenificiaryModel]?) -> Void){
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, allowOfflineAlert: false) { (header, responseObj) in
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let payeeList = dictionary["payee_list"] as? [[String : Any]], !payeeList.isEmpty {
                    CommonUtils.shared().JSONtoModel(jsonObject: payeeList, type: [BenificiaryModel].self) { data in
                        success(data)
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    success(nil)
                }
            }
            
            
        } failure: { (error, responseObj) in
            
        } noNetwork: { (noNetwork) in
            
        }
    }
    
    func serviceGetOTPForFundTransfer(showLoader:Bool, params: [String:Any] ,  successHandler : @escaping (_ isSuccess : Bool) -> Void) {
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params , autoHandleLoader: showLoader , success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    successHandler(true)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    successHandler(false)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            successHandler(false)
            
        }, noNetwork: { (noNetwork) in
            
            successHandler(false)
            
        })
    }
    
    
    
    func serviceSubmitOTPForAddBenificiary(showLoader:Bool, params: [String:Any] ,  successHandler : @escaping (_ isSuccess : Bool) -> Void){
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params , autoHandleLoader: showLoader , success: { (header, responseObj) in
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success"{
                    successHandler(true)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    successHandler(false)
                }
            }
        }, failure: { (error, responseObj) in
            if let dictionary = responseObj as? [String : Any] {
                CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                successHandler(false)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func serviceAddBenificiary(params:[String:Any] , showLoder : Bool , success : @escaping(_ payeeID: String?) -> Void) {
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params , autoHandleLoader: showLoder,success: { (header, responseObj) in
            
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let status = dictionary["status"] as? String, status.lowercased() == "success"{
                    if let payeeID = dictionary["payee_id"] as? String{
                        success(payeeID)
                    }else if let payeeID = dictionary["payee_id"] as? Int{
                        success(CommonUtils.shared().getValidatedString(string: payeeID))
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    success(nil)
                }
            }
        }, failure: { (error, responseObj) in
            if let dictionary = responseObj as? [String : Any] {
                CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                success(nil)
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func getCityFromServer(state_id : String = "0" , success: @escaping (_ isSuccess: Bool) -> Void) {
        
        let param = ["mode"     : "getCities",
                     "state_id" : state_id]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, allowOfflineAlert:false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let cityArray = dictionary["cities"] as? [[String : Any]], !cityArray.isEmpty {
                
                StoredData.shared().cityMasterArray = cityArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["city_name"]), parentKey: CommonUtils.shared().getValidatedString(string: obj["stateId"]))
                }
            }
            success(true)
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func getStateFromServer() {
        
        let param = ["mode" : "getStates"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, allowOfflineAlert:false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let stateArray = dictionary["states"] as? [[String : Any]], !stateArray.isEmpty {
                
                StoredData.shared().stateMasterArray = stateArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["state_name"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func fetchLoginData(showLoader: Bool = true, allowOfflineAlert: Bool = true, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        var param: [String: Any] = ["mode"          : "getLoginData",
                                    "device_type"   : CommonUtils.shared().getSourceOS()]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: showLoader, allowOfflineAlert: allowOfflineAlert, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoginModelClasses.UserModel.self) { data in
                    StoredData.shared().setLoginData(model: data)
                    StoredData.shared().showCardAddressPopUp = true
                    success(true)
                }
            }
            else {
                success(false)
            }
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
       
    func callElv8HomeDashboardMode(success:@escaping (_ isSuccess: Bool) -> Void){
        let param = ["mode" : "elv8_home_dashboard"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in

            if let objdict = responseObj as? [String : Any]{
                CommonUtils.shared().JSONtoModel(jsonObject: objdict, type: Elv8ModelClasses.Elv8HomeModel.self) { data in
                    StoredData.shared().setElv8HomeDashboardData(model: data)
                    success(true)
                }
            }
            else {
                success(false)
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            success(false)

        }, noNetwork: { (noNetwork) in
            success(false)

        })
    }
    
    func callCBCheckEligiblity() {
        let param = ["mode" : "cb_check_eligibility"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigationHandleBasedOnLoginData()
                        }
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func getCardDetailsFromServer(showLoader: Bool = true, success:@escaping (_ isSuccess: Bool) -> Void) {
        let param = ["mode" : "cardOverview"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoanModel.CardModel.self) { data in
                    StoredData.shared().setCardData(model: data)
                    success(true)
                }
            }
            else {
                success(false)
            }
            
        }, failure: { (error, responseObj) in
            //Case - No Card Found
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoanModel.CardModel.self) { data in
                    StoredData.shared().setCardData(model: data)
                    success(true)
                }
            }
            else {
                success(false)
            }
        },
             noNetwork: { (error) in
            
            success(false)
        })
    }
    /*
     {"signature_upload":true,"payment_status":"No request found","card_details":{"card_no":"xxxx xxxx xxxx 3322","cvv":"xxx","iin_number":"xxxx","expiry_month":"10","expiry_year":"2023","name":"Test Test","locked_status":"UL","need_otp_verification":false,"card_registered":true,"card_vendor":"m2p_federal","vendor_code":"m2p_federal"},"cards":{"virtual":{"id":"2994","kitNo":"934857449494","card_no":"xxxxxxxxxxxxxxxx","cvv":"xxx","expiry_month":"xx","expiry_year":"xxxx","lockStatus":"UL","card_type":"V","registered":false,"vendor_id":"2","otp_verified":true,"can_customer_unlock":"1","card_id":null,"vendor":"m2p","card_bank":"federal","card_network":"master","vendor_code":"m2p_federal"},"physical":{"id":"2987","kitNo":"000001783349","card_no":"0000007833493322","cvv":"xxx","expiry_month":"10","expiry_year":"2023","lockStatus":"UL","card_type":"P","registered":true,"vendor_id":"2","otp_verified":true,"can_customer_unlock":"1","card_id":null,"vendor":"m2p","card_bank":"federal","card_network":"master","vendor_code":"m2p_federal"}},"shipping_details":null,"balance_details":{"limit":"5000.00","used":0,"available":39275,"disbured_amount":"3927","next_emi_date":"07-May-2020","pending_fund":39275,"loc_limit_used":"2686.00","last_approved_amount":null},"recent_transactions":[],"card_status":{"card_found":true,"card_registered":true,"otp_verified":true,"card_vendor":"m2p_federal","cards":{"virtual":{"id":"2994","kitNo":"934857449494","card_no":"xxxxxxxxxxxxxxxx","cvv":"xxx","expiry_month":"xx","expiry_year":"xxxx","lockStatus":"UL","card_type":"V","registered":false,"vendor_id":"2","otp_verified":true,"can_customer_unlock":"1","card_id":null,"vendor":"m2p","card_bank":"federal","card_network":"master","vendor_code":"m2p_federal"},"physical":{"id":"2987","kitNo":"000001783349","card_no":"0000007833493322","cvv":"xxx","expiry_month":"10","expiry_year":"2023","lockStatus":"UL","card_type":"P","registered":true,"vendor_id":"2","otp_verified":true,"can_customer_unlock":"1","card_id":null,"vendor":"m2p","card_bank":"federal","card_network":"master","vendor_code":"m2p_federal"}}},"use_proxy_no":false,"reupload_document":true,"reupload_bank_statement":true}
     */
    
    func getLOCDetailsFromServer(showLoader: Bool = true, success:@escaping (_ isSuccess: Bool, _ error: String?) -> Void) {
        let param = ["mode" : "locDetails"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoanModel.LOCModel.self) { data in
                    StoredData.shared().setLOCData(model: data)
                    
                    success(true, nil)
                }
            }
            else {
                success(false, nil)
            }
            
        }, failure: { (error, responseObj) in
            
            success(false, error)
        },
             noNetwork: { (error) in
            
            success(false, nil)
        })
    }
    
    /*
     {"loc_limit":100000,"used_loc":7188,"bill_date":"","bill_amount":0,"pending_used_loc":0,"remaining_loc":92812,"can_reload_card":true,"card_found":false,"next_emi_found":true,"next_emi_date":"06 Nov 2023","next_emi_amount":338,"total_overdue_amount":4942,"last_loc_found":false,"last_loc_request_date":null,"last_loc_request_amount":null,"last_loc_request_status":null,"cashback_amount":null,"enach":"not_required","amazon_loc":true,"gift_card_enable":false,"foreclose_amount":0,"loc_voucher_limit":"30000","voucher_max_limit":"2500","voucher_max_count":"5","availed_voucher":"1","free_loc_eligible_bank_flag":"1","stashcash":1500,"total_stash_cash":"1024","sup_cards":false,"card_address":null,"cli_eligible":1,"amazon_cashback":2}
     
     {"loc_limit":50000,"used_loc":11477,"bill_date":"01 Jun 2023","bill_amount":3419,"bill_emi_amount":1627,"bill_emi_day":"7","pending_used_loc":1000,"remaining_loc":38523,"can_reload_card":true,"card_found":true,"balance_on_card":0,"total_balance":0,"next_emi_found":true,"next_emi_date":"06 Sep 2023","next_emi_amount":6977,"total_overdue_amount":4417,"last_loc_found":false,"last_loc_request_date":null,"last_loc_request_amount":null,"last_loc_request_status":null,"waiver_campaign_url":"https:\/\/u.st-f.in\/gdp0zd5o24","cashback_amount":null,"enach":"not_required","amazon_loc":true,"gift_card_enable":false,"foreclose_amount":0,"loc_voucher_limit":"30000","voucher_max_limit":"2500","voucher_max_count":"5","availed_voucher":"0","free_loc_eligible_bank_flag":"1","stashcash":1500,"total_stash_cash":"2","sup_cards":false,"card_address":null,"cli_eligible":1,"amazon_cashback":2}
     */
    
    func callCardReplacePayment(addressID: String) {
        
        let param: [String: String] = ["mode"           : "cardReplacePayment",
                                       "address_type"   : addressID]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["payment_status"] as? String, status.lowercased() == "success", let url = dictionary["url"] as? String {
                    let vc = WebPageVC()
                    vc.setData(url: url, urlType: .CARD_REPLACE, addressID: addressID)
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func uploadDeviceInfoService() {
        
        if let custID = StoredData.shared().getCustomerID()
        {
            let key = "\(UserDefaultKey.FIRST_TIME)_DEVICE_INFO_\(custID)_\(ServiceUrl.API_VERSION)"
            
            if CommonUtils.shared().getDataFromSecretUserDefault(key: key) == nil
            {
                let param: [String : String] = ["mode"                  : "uploadDeviceInfo",
                                                "osVersion"             : CommonUtils.shared().getOSVersion(),
                                                "device"                : UIDevice.current.model,
                                                "location_latitude"     : GPSInfoUtil.shared().getLatitude(),
                                                "location_longitude"    : GPSInfoUtil.shared().getLongitude(),
                                                "manufacture"           : "Apple",
                                                "model"                 : UIDevice.modelName,
                                                "product"               : "Apple",
                                                "brand"                 : "Apple",
                                                "device_id"             : CommonUtils.shared().getDeviceID(),
                                                "IMEI"                  : CommonUtils.shared().getDeviceID(),
                                                "hardware"              : "Apple",
                                                "app_version"           : ServiceUrl.API_VERSION,
                                                "is_rooted"             : "0"]
                
                POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
                    
                    CommonUtils.shared().saveData(value: true, key: key)
                    
                }, failure: { (error, responseObj) in },
                     
                     noNetwork: { (error) in })
            }
        }
    }
    
    func updateFirebaseTokenForNonRegisteredUser() {
        
        if let skip = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.SKIP_REGISTRATION) as? Bool, skip == false {
            
            let param: [String : String] = ["mode"              : "update_fcm_token",
                                            "firebase_token"    : CommonUtils.shared().getValidatedString(string: Messaging.messaging().fcmToken),
                                            "device_id"         : CommonUtils.shared().getDeviceID(),
                                            "app_version"       : ServiceUrl.API_VERSION,
                                            "source"            : CommonUtils.shared().getSourceOS()]
            
            POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
                
            }, failure: { (error, responseObj) in },
                 
                 noNetwork: { (error) in })
        }
    }
    
    func updateFirebaseTokenService() {
        
        let param: [String : String] = ["mode"              : "updateUser",
                                        "firebase_reg_id"   : CommonUtils.shared().getValidatedString(string: Messaging.messaging().fcmToken)]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in },
             noNetwork: { (error) in })
    }
    
    func logoutService() {
        
        let param = ["mode" : "logout"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: false, allowOfflineAlert: false, success: { (header, responseObj) in
            
            //SK Change - This service does not work so we explicitely nil the AUTH_TOKEN
            CommonUtils.shared().saveData(value: nil, key: UserDefaultKey.AUTH_TOKEN)

        }, failure: { (error, responseObj) in },
             noNetwork: { (error) in })
    }
    
    func updateTNCFlag(acceptStatus: String) {
        
        let param: [String: Any] = ["mode"          : "tnc_acceptance",
                                    "device_id"     : CommonUtils.shared().getDeviceID(),
                                    "ip_address"    : CommonUtils.shared().getIPAddress(for: CommonUtils.Network.wifi),
                                    "accept_status" : acceptStatus]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func updateCardUseStatus() {
        
        let param: [String: Any] = ["mode" : "changeCardUseStatus"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func callSocialLoginDataService(success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let param: [String: Any] = ["mode"          : "social_login_data",
                                    "device_id"     : CommonUtils.shared().getDeviceID(),
                                    "type"          : StoredData.shared().socialLoginModel?.social_source ?? "",
                                    "data"          : ["email"          : StoredData.shared().socialLoginModel?.email ?? "",
                                                       "name"           : StoredData.shared().socialLoginModel?.name ?? "",
                                                       "profilePic"     : StoredData.shared().socialLoginModel?.profilePic ?? "",
                                                       "social_source"  : StoredData.shared().socialLoginModel?.social_source ?? "",
                                                       "social_id"      : StoredData.shared().socialLoginModel?.social_id ?? ""]]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, allowOfflineAlert: true, success: { (header, responseObj) in
            
            success(true)
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func updateHelpVideoStatusOnServer() {
        
        let modelArray = CoreDataOperations.shared().fetchAllHelpVideoDetail()
        
        if !modelArray.isEmpty {
            
            let jsonArray: [[String : Any]] = modelArray.compactMap({
                var jsonData: [String : Any]?
                
                CommonUtils.shared().modelToJson($0, completion: { (json) in
                    if let json = json {
                        jsonData = json
                    }
                })
                
                return jsonData
            })
            
            if !jsonArray.isEmpty {
                
                let param: [String: Any] = ["mode"  : "update_video_status",
                                            "data"  : CommonUtils.shared().JSONToString(jsonObject: jsonArray)]
                
                POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
                    
                    //If data synced successfully then clear data from local for same user
                    CoreDataOperations.shared().deleteAllHelpVideoDetail()
                    
                }, failure: { (error, responseObj) in
                    
                }, noNetwork: { (noNetwork) in
                    
                })
            }
        }
    }
    
    func callBankStatementSkipService() {
        
        var param: [String: Any] = ["mode" : "bank_statement_skip"]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func getFreeCreditReport(showLoader: Bool = true, response:@escaping ( _ model : FCRStatusModel) -> Void) {
        let param: [String: Any] = ["mode" : "score_dashboard"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: showLoader, allowOfflineAlert: true ,  success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let status = dictionary["status"] as? Bool , status == true {
                    
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: FCRStatusModel.self) { data in
                        response(data)
                    }
                }
                else
                {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"])) { action in
                        CommonHandler.shared().presentLoginViewController()
                    } cancelAction: { action in
                        
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        },
             noNetwork: { (isError) in
            
        })
    }
    
    
    func changeProductToCreditLineCard(showLoader : Bool , success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let params : [String : Any] = [ "mode" : "change_product" , "product" : "credit_line_card" ]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let status = dictionary["status"] as? String , status.lowercased() == "success" {
                    print(dictionary)
                    success(true)
                }
                else
                {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    success(false)
                }
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        } noNetwork: { isError in
            
        }
    }
    
    
    func getFcrAnalysisReport(showLoader : Bool , parsedJson : @escaping (_ data: [FCRAnalysisDetailModel]) -> Void) {
        
        let params : [String : Any] = [ "mode" : "score_analysis"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let status = dictionary["status"] as? Bool , status == true {
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary["analysis"] as Any , type: [FCRAnalysisDetailModel].self) { data in
                        parsedJson(data)
                    }
                }
                else
                {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        } noNetwork: { isError in
            
        }
    }
       
    func getProfileData(handler: @escaping(_ parsedJson: [String : Any]?) -> Void) {
        
        let param: [String: Any] = ["mode" : "getProfileDetails"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_ANDROID_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                handler(dictionary)
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func callEnhanceLimitService(fetchLoginData: Bool = true) {
        
        let param: [String : Any] = ["mode" : "enhanceLOC"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    if let page = dictionary["landing_page"] as? String, !fetchLoginData {
                        CommonHandler.shared().navigateToScreen(id: page)
                    }
                    else {
                        Webservices.shared().fetchLoginData() { isSuccess in
                            if isSuccess {
                                CommonHandler.shared().navigationHandleBasedOnLoginData()
                            }
                        }
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func callSendLoginOTP(mobileNumber : String , handler :@escaping (_ isSuccess: Bool) -> Void){
        var param: [String : Any] = ["mode" : "generate_otp",
                                     "phone" : mobileNumber]
        
#if SENTINEL
        param["app_type"] = "army"
#endif
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                handler(true)
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
#if STASHFIN
    func getRewardsClubData(showLoader : Bool , parsedJson : @escaping (_ data:RewardsClubDataModel?) -> Void){
        let params : [String : Any] = [ "mode" : "reward_club_data"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? Bool , status == true {
                    CommonUtils.shared().JSONtoModel(jsonObject:dictionary as Any , type: RewardsClubDataModel.self) { data in
                        parsedJson(data)
                    }
                }
                else
                {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        } noNetwork: { isError in
            
        }
    }
    
    
    func getRewardsHistoryData(showLoader : Bool , type : Int , parsedJson : @escaping (_ data:[RewardsHistoryDataModel?]) -> Void) {
        
        let params : [String : Any] = [ "mode" : "rewards_history",
                                        "type" :  type]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                guard let responseDict = dictionary["reward_history"] as? [String : Any]  else {
                    CommonAlert.shared().showAlert(message: "No online transaction found")
                    return
                }
                guard let parsedResponse = responseDict["history_Data"] as? [Any]  else {
                    CommonAlert.shared().showAlert(message: (responseDict["error"] as? String) ?? "No online transaction found")
                    return
                }
                CommonUtils.shared().JSONtoModel(jsonObject:parsedResponse as Any, type: [RewardsHistoryDataModel].self) { data in
                    parsedJson(data)
                }
                
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        } noNetwork: { isError in
            
        }
    }
    
    func setSpinData(showLoader : Bool, id : String ,handler : @escaping (_ isSuccess : Bool) -> Void) {
        
        let params : [String : Any] = [ "mode" : "save_spin",
                                        "id" : id ]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                handler(true)
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
                handler(false)
            }
            
            handler(false)
            
            
        } noNetwork: { isError in
            handler(false)
        }
    }
    
    func getSpinData(showLoader : Bool , parsedJson : @escaping (_ data:SpinDataModel?) -> Void){
        
        let params : [String : Any] = [ "mode" : "get_spin_data"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL , paramaters: params ,autoHandleLoader: showLoader , allowOfflineAlert: true)  { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject:dictionary as Any , type: SpinDataModel.self) { data in
                    parsedJson(data)
                }
            }
            
        } failure: { error, responseObj in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        } noNetwork: { isError in
            
        }
        
    }
#endif
    
    func getEmailIdList(showLoader : Bool ,handler : @escaping (_ isSuccess:Bool) -> Void){
        
        let params : [String : Any] = [ "mode" : "getProfileDetails"]
        
        POST(urlString: ServiceUrl.BASE_ROUTE_ANDROID_URL, paramaters: params, allowOfflineAlert:false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let emailListArray = dictionary["personal_email_list"] as? [String]{
                StoredData.shared().emailListArray = emailListArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj), name: CommonUtils.shared().getValidatedString(string: obj))
                }
            }
            handler(true)
        }, failure: { (error, responseObj) in
            handler(false)
            
        }, noNetwork: { (noNetwork) in
            handler(false)
        })
    }
    
    func getCardStatementFromServer(params : [String:Any], showLoader : Bool , handler : @escaping (_ pdfUrl:URL) -> Void){
        var paramsDict = [String:Any]()
        paramsDict = params
        paramsDict["mode"] = "get_statement"
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: paramsDict, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success"{
                    if let pdfUrl = dictionary["pdf_url"] as? String , !pdfUrl.isEmpty{
                        guard let url = URL(string: pdfUrl) else {return}
                        handler(url)
                    }else{
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string:"Something went wrong, Please try again after sometime"))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func serviceCallMe(showLoader : Bool , handler : @escaping (_ isSuccess:Bool) -> Void) {
        
        let params : [String : Any] = [ "mode" : "call_me"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let msg = dictionary["message"] as? String{
                    CommonAlert.shared().showAlert(message: msg)
                    return
                }
                CommonAlert.shared().showAlert(message: ToastMessages.ERROR_MESSAGE)
            }
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func callSaveFeedBack(showLoader : Bool ,feedback_category_id : Int ,feedback_comment : String  , handler : @escaping (_ isSuccess:Bool) -> Void){
        
        let params : [String : Any] =   ["mode" : "app_feedback",
                                         "feedback_ratting" : 0,
                                         "feedback_category_id": feedback_category_id ,
                                         "feedback_comment"  : feedback_comment ,
                                         "feedback_tab_close": false,
                                         "app_version"       : ServiceUrl.API_VERSION]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] , let status = dictionary["status"] as? String, status.lowercased()  == "success" {
                if let msg = dictionary["message"] as? String{
                    CommonAlert.shared().showAlert(message: msg)
                    handler(true)
                    return
                }
            }
            
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            handler(false)
            
        }, noNetwork: { (noNetwork) in
            
            handler(false)
            
        })
    }
    
    func serviceGetAutoFillData(showLoader : Bool , params : [String : Any] , handler : @escaping (_ parsedJson : AddressAutoFillDataModel?) -> Void) {
        
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]{
                if let status = dictionary["status"] as? String , status.lowercased()  == "success" {
                    CommonUtils.shared().JSONtoModel(jsonObject:dictionary as Any , type : AddressAutoFillDataModel.self) { data in
                        handler(data)
                    }
                    return
                }
                if let status = dictionary["status"] as? Bool , status == true {
                    handler(nil)
                    return
                }
            }
            
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            handler(nil)
            
        }, noNetwork: { (noNetwork) in
            
        })
        
    }
    
    
    func serviceCardAddressPopup(showLoader : Bool ,confirmAddressNum : String , handler : @escaping (_ isSuccess:Bool) -> Void){
        
        let params : [String : Any] =   ["mode" : "card_address_popup",
                                         "confirm_address" : confirmAddressNum]
        
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]{
                if let status = dictionary["status"] as? String , status.lowercased()  == "success" {
                    handler(true)
                    return
                }
                if let status = dictionary["status"] as? Bool , status == true {
                    handler(true)
                    return
                }
            }},failure: {(error, responseObj) in
                
                if let error = error {
                    CommonAlert.shared().showAlert(message: error)
                }
                handler(false)
                
            }, noNetwork: { (noNetwork) in
                
                handler(false)
                
            })
    }
    
    func callOkycStatus(showLoader : Bool , params : [String:Any]  , handler : @escaping (_ isSuccess:Bool , _ parsedJson : AdditionalDetailsModel?) -> Void) {
        
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] , let status = dictionary["status"] as? String, status.lowercased()  == "success" {

                CommonUtils.shared().JSONtoModel(jsonObject:dictionary , type: AdditionalDetailsModel.self)
                { data in
                    handler(true , data)
                    return
                }
            }
            handler(false , nil)
            return
            
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            handler(false, nil)
            
        }, noNetwork: { (noNetwork) in
            
            handler(false,nil)
            
        })
    }
    
    func callSaveManageCardStates(showLoader : Bool , params : [String:Any]  , tagValue : Int, handler : @escaping (_ isSuccess:Bool , _ tagValue : Int) -> Void) {
        
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: params, autoHandleLoader: showLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] , let status = dictionary["status"] as? String, status.lowercased()  == "success" {
                handler(true , tagValue)
                return
            }
            handler(false , tagValue)
            return
            
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            handler(false,tagValue)
            
        }, noNetwork: { (noNetwork) in
            
            handler(false,tagValue)
            
        })
    }
    
    func callPayBillEMIForPayment(param: [String: String], handler: @escaping(_ url: String) -> Void) {
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["payment_status"] as? String, status.lowercased() == "success", let url = dictionary["url"] as? String {
                    handler(url)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func getCityFromPincode(pincode: String, handler: @escaping(_ parsedJson: [String : Any]?) -> Void) {
        
        let params = ["mode"        : "get_city_from_pincode",
                      "pin_code"    : pincode]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased()  == "success" {
                    handler(dictionary)
                }
            }
            
        }, failure: {(error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            handler(nil)

        }, noNetwork: { (noNetwork) in
            
        })
    }
}


class NSURLSessionPinningDelegate: NSObject, URLSessionDelegate {
    
    let rsa2048Asn1Header:[UInt8] = [
        0x30, 0x82, 0x01, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
        0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x01, 0x0f, 0x00
    ]
    
    let rsa4096Asn1Header:[UInt8] = [
        0x30, 0x82, 0x02, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
        0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x02, 0x0f, 0x00
    ]
    
    let ecDsaSecp256r1Asn1Header:[UInt8] = [
        0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
        0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, 0x03,
        0x42, 0x00
    ]
    
    let ecDsaSecp384r1Asn1Header:[UInt8] = [
        0x30, 0x76, 0x30, 0x10, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
        0x01, 0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x22, 0x03, 0x62, 0x00
    ]
    
    private func getPublicKeyList() -> [String] {
        let sslPublicKey = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .ssl_pinning_cert)
        
        //Certificate public key hash PruGle4Bx9XDuTY8lbjwRoa1t8eJv/l38TsF8j8Ya8w=
        let hashKeysArray: [String] = [sslPublicKey.replacingOccurrences(of: "sha256/", with: "")]
        
        return hashKeysArray
    }
    
    private func sha256(data: Data, serverPublicKey: SecKey) -> String {
        var keyWithHeader = Data(rsa2048Asn1Header)
        
        if let publicKeyAttributes = SecKeyCopyAttributes(serverPublicKey) as? [CFString: Any] {
            if let publicKeyType = publicKeyAttributes[kSecAttrKeyType] as? String, let publicKeysize = publicKeyAttributes[kSecAttrKeySizeInBits] as? NSNumber {
                
                if publicKeyType == (kSecAttrKeyTypeRSA as String), publicKeysize.intValue == 2048 {
                    keyWithHeader = Data(rsa2048Asn1Header)
                }
                else if publicKeyType == (kSecAttrKeyTypeRSA as String), publicKeysize.intValue == 4096 {
                    keyWithHeader = Data(rsa4096Asn1Header)
                }
                else if publicKeyType == (kSecAttrKeyTypeECSECPrimeRandom as String), publicKeysize.intValue == 256 {
                    keyWithHeader = Data(ecDsaSecp256r1Asn1Header)
                }
                else if publicKeyType == (kSecAttrKeyTypeECSECPrimeRandom as String), publicKeysize.intValue == 384 {
                    keyWithHeader = Data(ecDsaSecp384r1Asn1Header)
                }
            }
        }
        
        keyWithHeader.append(data)
        var hash = [UInt8](repeating: 0,  count: Int(CC_SHA256_DIGEST_LENGTH))
        
        keyWithHeader.withUnsafeBytes {
            _ = CC_SHA256($0, CC_LONG(keyWithHeader.count), &hash)
        }
        
        return Data(hash).base64EncodedString()
    }
    
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Swift.Void) {
        
        // Adapted from OWASP https://www.owasp.org/index.php/Certificate_and_Public_Key_Pinning#iOS
        
        if (challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust) {
            if let serverTrust = challenge.protectionSpace.serverTrust {
                if challenge.protectionSpace.host.contains("stashfin.com") {
                    if let serverCertificate = SecTrustGetCertificateAtIndex(serverTrust, 0) {
                        // Server public key
                        if let serverPublicKey = SecCertificateCopyKey(serverCertificate), let serverPublicKeyData = SecKeyCopyExternalRepresentation(serverPublicKey, nil) as? Data {
                                                        
                            // Server Hash key
                            let serverHashKey = sha256(data: serverPublicKeyData, serverPublicKey: serverPublicKey)
                            
                            let hashKeysArray = getPublicKeyList()
                            if hashKeysArray.contains(serverHashKey) {
                                completionHandler(URLSession.AuthChallengeDisposition.useCredential, URLCredential(trust:serverTrust))
                                return
                            }
                        }
                    }
                }
            }
        }
        
        // Pinning failed
        completionHandler(URLSession.AuthChallengeDisposition.cancelAuthenticationChallenge, nil)
    }
}

