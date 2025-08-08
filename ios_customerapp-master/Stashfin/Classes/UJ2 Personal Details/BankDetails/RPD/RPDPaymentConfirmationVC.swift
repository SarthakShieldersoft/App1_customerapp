//
//  RPDPaymentConfirmationVC.swift
//  Stashfin
//
//  Created by Mac on 30/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

class RPDPaymentConfirmationVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var loadingView: UIView!

    private var ifscCode = ""
    private var accountNo = ""
    private var upiID = ""
    private var timer: Timer?
    private var totalTime = 0
    private var interval = 3
    private var retryCount = 0
    private var overlayView: MRProgressOverlayView?
    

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
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setData(upiID: String) {
        self.upiID = upiID
    }

    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        headingLabel.text = "Waiting for UPI payment confirmation..."
        headingLabel.textColor = Color.DARK_BLUE
          
        if let loadingMessage = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .rpd_banking, subKey: "loadingMessage") as? String {
            descriptionLabel.text = loadingMessage
        }
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        overlayView = MRProgressOverlayView.showOverlayAdded(to: loadingView, title: "", mode: .indeterminate, animated: true)
        overlayView?.tintColor = Color.DARK_RED
        overlayView?.backgroundColor = .clear
        
        //If user has already done payment - show confirmation bank details popup
        if let dictionary = haveSavedData() {
            self.updateConfirmScreen(dictionary: dictionary)
        }
        else {
            if let delay = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .rpd_banking, subKey: "delay") as? Int {
                interval = delay/1000
            }
            if let retryLimit = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .rpd_banking, subKey: "retryLimit") as? Int {
                totalTime = interval * retryLimit
            }

            self.startTimer()
        }
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_show_setu_page", parameters: ["action" : "resume_after_upi_payment"])
    }
    
    private func haveSavedData() -> [String : Any]? {
        if let custID = StoredData.shared().getCustomerID() {
            let key = "\(UserDefaultKey.RPD_PAYMENT_SUCCESS)_\(custID)"
            
            if let dictionary = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? [String : Any] {
                return dictionary
            }
        }
        
        return nil
    }
    
    private func startTimer() {
        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }
    
    @objc func updateTimer() {
        if totalTime != 0 {
            totalTime -= 1 // decrease counter timer
            
            if totalTime % interval == 0 {
                retryCount += 1
                getSetuAPIDetails()
            }
        }
        else {
            invalidateTimer()
        }
    }
    
    private func invalidateTimer() {
        if let timer = self.timer {
            timer.invalidate()
            self.timer = nil
        }
    }
    
    /*
     {"additionalData": null, "data": {"accountType": "UNKNOWN", "bankAccountIfsc": "SETU0000012", "bankAccountName": "Noresh", "bankAccountNumber": "9009120939129", "ifscCrossCheck": false, "payerVpa": "customer@vpa"}, "id": "37aec78c-cd36-4268-b512-0ba0803ba842", "shortUrl": "https://sandbox.bills.pe/zbmhok6te5or", "status": "BAV_REVERSE_PENNY_DROP_PAYMENT_SUCCESSFUL", "traceId": "1-63da2f76-452a6e36185036d21dbfab6f", "upiBillId": "1084944355682158422", "upiLink": "upi://pay?pa=bauvatest@kaypay&pn=BauvaTest&am=1.00&tr=1084944355682158422&tn=Account%20Verification&cu=INR&mode=04", "validUpto": "2023-02-02T09:22:15.760692"}
     */
    
    private func getSetuAPIDetails() {
        Webservices.shared().setuRPDVerify(id: self.upiID, httpMethod: "GET", autoHandleLoader: false, success: { (responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String
            {
                var analyticsStatus = ""
                
                if status.uppercased() == "BAV_REVERSE_PENNY_DROP_PAYMENT_SUCCESSFUL"
                {
                    //SA-2395
                    //If the bank account is classified as PPI, then it is for sure a PPI instrument and for majority of the use cases consider it an invalid bank account since money movement doesn't happen when trying to deposit an amount through IMPS/NEFT/RTGS. There can be PPI instruments which come up as `UNKNOWN`
                    
                    if let data = dictionary["data"] as? [String : Any], let accountType = data["accountType"] as? String, accountType.uppercased() == "BANK_ACCOUNT" {
                        analyticsStatus = "success"

                        self.invalidateTimer()
                        
                        self.updateConfirmScreen(dictionary: dictionary)
                        
                        if let custID = StoredData.shared().getCustomerID() {
                            CommonUtils.shared().saveData(value: dictionary, key: "\(UserDefaultKey.RPD_PAYMENT_SUCCESS)_\(custID)")
                        }
                    }
                    else {
                        self.invalidateTimer()

                        self.paymentNotSuccessful(message: "Ohh no! Your bank details didn’t match")
                        
                        analyticsStatus = "fail"
                    }
                }
                else if status.uppercased() == "BAV_REVERSE_PENNY_DROP_PAYMENT_FAILED" || status.uppercased() == "BAV_REVERSE_PENNY_DROP_FAILED" || status.uppercased() == "BAV_REVERSE_PENNY_DROP_EXPIRED" {
                    
                    self.invalidateTimer()

                    self.paymentNotSuccessful()
                    
                    analyticsStatus = "fail"
                }
                else if self.totalTime == 0 {
                    self.paymentNotSuccessful()
                    
                    analyticsStatus = "fail"
                }
                
                CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "rpd_api", parameters: ["action"       : "setu_upi_bank_acc_detail",
                                                                                                 "status"       : analyticsStatus,
                                                                                                 "retryCount"   : self.retryCount,
                                                                                                 "setu_Status"  : status])
            }
            
        }, failure: { (error) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        })
    }
    
    private func updateConfirmScreen(dictionary: [String : Any]) {
        self.headingLabel.text = "UPI payment is successful!\nPlease confirm your bank account details"

        if let data = dictionary["data"] as? [String : Any] {
            var bank = ""
            var address = ""

            if let bankAccountIfsc = data["bankAccountIfsc"] as? String {
                self.ifscCode = bankAccountIfsc
            }
            if let bankAccountNumber = data["bankAccountNumber"] as? String {
                self.accountNo = bankAccountNumber
            }
            if let bankAccountName = data["bankAccountName"] as? String {
                bank = bankAccountName
            }
            if let ifscDetails = data["ifscDetails"] as? [String : Any], let addressDetail = ifscDetails["address"] as? String {
                address = addressDetail
            }
            
            self.showBankConfirmationPopup(bank: bank, address: address, ifscCode: self.ifscCode, accountNo: self.accountNo)
        }
    }
    
    private func paymentNotSuccessful(message: String = "UPI payment is not successful!") {
        self.headingLabel.text = message
        self.descriptionLabel.text = ""
        self.overlayView?.mode = .cross

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            DispatchQueue.main.async {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    private func showBankConfirmationPopup(bank: String, address: String, ifscCode: String, accountNo: String) {
        
        let font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        let msg = """
    <html>
        <head>
            <style>
                th, td {
                    padding: 5px;
                }
                th {
                    text-align: left;
                }
            </style>
        </head>
        <body>
                <table style="width:100%; font-family: \(font.familyName); font-size: \(font.pointSize)">
                    <tr>
                        <th><b>Bank Name :</b></th>
                        <td style="color:#a1a1a1">\(bank)</td>
                    </tr>
                    <tr>
                        <th><b>Account No :</b></th>
                        <td style=\"color:#a1a1a1\">\(accountNo)</td>
                    </tr>
                    <tr>
                        <th><b>IFSC Code :</b></th>
                        <td style="color:#a1a1a1">\(ifscCode)</td>
                    </tr>
                    <tr>
                        <th colspan="2"><b>Branch Address</b></th>
                    </tr>
                    <tr>
                        <td colspan="2" style="color:#a1a1a1">\(address)</td>
                    </tr>
                </table>
        </body>
    </html>
"""
        let cardPopup: CardPopupView = .fromNib()
        cardPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        cardPopup.setProperties(title: "", message: msg, delegate: self, showNextButton: true, nextButtonTitle: "Confirm")
        self.view.addSubview(cardPopup)
        cardPopup.showPopup()
    }
}

extension RPDPaymentConfirmationVC : CardPopupDelegate {
    func cardNextButtonAction(tag: Int) {
        
        /*
         URL = https://devapi.stashfin.com/v2/api/

         Request Header = ["Content-Type": "application/x-www-form-urlencoded", "version": "v2", "Accept": "application/json", "device_version": "254", "device_id": "57980658788349254", "auth_token": "416d29ecbe08b47a422ea1b45003b663f17240023d6b0d25dc885d245c1e89bf", "source": "ios"]

         Request =======>>>> ifsc_code=ICIC0000253&account_no=025301573192&mode=bank_details&is_new=0&checksum=df7717fd9d852f8147eacb68475121fb2b7c4adfad2ebe21bbcf90013ef29e74
         Response =======>>>> {"status":"success","bank_id":"","message":"Your account details has been updated.","enach_url":"","customer_id":"80988","landing_page":"dashboard"}
         */
        
        Webservices.shared().submitBankDetails(ifscCode: self.ifscCode, accountNo: self.accountNo, source: "rpd", autoHandleLoader: false) { responseObject in
            
            self.headingLabel.text = "Bank account verification successful"
            self.descriptionLabel.text = ""
            self.overlayView?.mode = .checkmark
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                DispatchQueue.main.async {
                    if let dictionary = responseObject as? [String : Any], let page = dictionary["landing_page"] as? String {
                        CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                    }
                }
            }
            
            //Once user confirms his bank account details - reset the saved data
            if let custID = StoredData.shared().getCustomerID() {
                CommonUtils.shared().saveData(value: nil, key: "\(UserDefaultKey.RPD_PAYMENT_SUCCESS)_\(custID)")
            }
        }
    }
}
