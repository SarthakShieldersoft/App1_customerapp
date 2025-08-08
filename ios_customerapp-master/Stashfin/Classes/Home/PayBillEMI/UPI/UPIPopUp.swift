//
//  UPIPopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 27/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

struct UPIModel: Codable{
    let mode_data: [ModeData]?
    
    struct ModeData: Codable{
        let title: String?
        let image: String?
        let status: Int?
    }
}

class UPIPopUp: UIView {
    
    @IBOutlet weak var nextBtnView: NextButtonView!
    @IBOutlet weak var scrollableUPIView: ScrollableUPIClient!
    @IBOutlet weak var popUpView: UIView!
    @IBOutlet weak var UPIIdField: CustomTextFieldView!
    @IBOutlet weak var UPIPendingLbl: UILabel!
    @IBOutlet weak var UPIPendingCollapseBtn: UIButton!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var UPIPendingDescriptionLbl: UILabel!
    @IBOutlet weak var UPIPendingCollapseBtnWidth: NSLayoutConstraint!
    
    private var notAvailableModes: [String] = []
    private var timer: Timer?
    private var totalTime = 0


    func setProperties() {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "Register your UPI Mandate", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        attributedText.append(NSAttributedString(string: "\n\nNever miss a payment, just sit back and relax while your EMI gets auto-debited from your account on your EMI due date. If you wish to make the payment yourself, please pay at least 2 working-days before your EMI Due Date.", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        topLbl.attributedText = attributedText
        
        UPIPendingLbl.textColor = Color.DARK_RED
        UPIPendingLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        UPIPendingDescriptionLbl.textColor = .gray
        UPIPendingDescriptionLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        UPIIdField.setProperties(placeHolder: "Enter UPI ID/VPA", type: .Text, removeTopMargin: true)
        UPIIdField.setFieldTitle(title: "")
        
        nextBtnView.setProperties(nextBtnTitle: "Proceed", delegate: self)
        
        scrollableUPIView.isHidden = true
        
        hideUPIPendingBtn(hide: true)
        
        fetchUPIModes()
    }
    
    private func startTimer() {
        self.totalTime = 60
        UPIPendingLbl.text = "UPI processing (\(self.totalTime))"
        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
        
        nextBtnView.isHidden = true
    }
    
    @objc func updateTimer() {
        if totalTime != 0 {
            totalTime -= 1 // decrease counter timer
            
            if totalTime % 8 == 0 {
                checkUPIStatus()
            }
            
            UPIPendingLbl.text = "UPI processing (\(self.totalTime))"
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
    
    private func showRetry(){
        nextBtnView.setProperties(nextBtnTitle: "Retry", delegate: self)
        nextBtnView.isHidden = false
    }
    
    private func hideUPIPendingBtn(hide: Bool) {
        UPIPendingCollapseBtnWidth.constant = hide ? 0 : 35
        
        UPIPendingCollapseBtn.isSelected = false
        UPIPendingDescriptionLbl.text = ""
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popUpView.layer.masksToBounds = true
        popUpView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func showPopup() {
        
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction func UPIPendingCollapseBtnAction(_ sender: Any) {
        
        if !UPIPendingCollapseBtn.isSelected {
            //x
            UPIPendingDescriptionLbl.text = "If you haven't received the request, please click on 'Retry' to try again."
            
            if !self.notAvailableModes.isEmpty {
                UPIPendingDescriptionLbl.text! += "\n\nNote: UPI Mandate is not available on " + self.notAvailableModes.joined(separator: ", ") + "."
            }
        }
        else {
            //?
            UPIPendingDescriptionLbl.text = ""
        }
        
        UPIPendingCollapseBtn.isSelected = !UPIPendingCollapseBtn.isSelected
    }
    
    @IBAction func closeBtnAction(_ sender: Any) {
        self.invalidateTimer()
        self.removeFromSuperview()
    }
    
    private func showSuccessScreen() {
        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
            
            var options = TYOptions()
            
            options.onButtonAction = {
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC()
                }
            }
            
            let attributedText = NSMutableAttributedString()
            
            attributedText.append(NSMutableAttributedString(string: "EMI amount less than Rs. 5,000 will get auto-debited from your account on your EMI due date. If you wish to make the payment yourself, please pay at least 2 working-days before your EMI Due Date.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)]))
            
            options.title = "UPI Mandate registration successful"
            options.subtitle = attributedText
            options.buttonTitle = "Return to home page"
            options.nextButtonWidthMultiplier = 0.7
            options.logoImage = "success_green"
            vc.setData(config: options)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    private func fetchUPIModes(){
        let param = ["mode" : "upi_mode"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: UPIModel.self) { data in
                        if let list = data.mode_data {
                            self.notAvailableModes = list.compactMap({modeData -> String? in

                                if modeData.status == 0 {
                                    return modeData.title!
                                }
                                return nil

                            }) as Array

                            self.scrollableUPIView.isHidden = false
                            self.scrollableUPIView.setProperties(list: list)
                        }
                    }
                }
            }
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func callValidateUPIService() {
        let param = ["mode"     : "send_upi",
                     "upi_id"   : UPIIdField.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.startTimer()
                    self.hideUPIPendingBtn(hide: true)
                }
                else {
                    if let msg = dictionary["message"] as? String {
                        self.UPIPendingLbl.text = msg
                    }
                    if let status = dictionary["status"] as? String, status.lowercased() == "failed" {
                        self.hideUPIPendingBtn(hide: false)
                    }
                    self.showRetry()
                }
            }
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func checkUPIStatus() {
        let param = ["mode"     : "check_upi_status",
                     "upi_id"   : UPIIdField.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.invalidateTimer()
                    
                    self.showSuccessScreen()
                }
                else if let status = dictionary["status"] as? String, status.lowercased() == "pending", let msg = dictionary["message"] as? String {
                    if self.totalTime == 0 {
                        self.UPIPendingLbl.text = msg
                        self.hideUPIPendingBtn(hide: false)
                        self.showRetry()
                    }
                }
                else if let status = dictionary["status"] as? String, status.lowercased() == "failed", let msg = dictionary["message"] as? String {
                    self.invalidateTimer()
                    self.UPIPendingLbl.text = msg
                    self.showRetry()
                }
                else {
                    self.invalidateTimer()
                    self.UPIPendingLbl.text = "UPI registration failed. Please try again."
                    self.showRetry()
                }
            }
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension UPIPopUp: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if UPIIdField.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_UPI_ID)
            return
        }
        else if !UPIIdField.getFieldValue().isValidUPI {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_UPI)
            return
        }
        
        self.endEditing(true)
        callValidateUPIService()
    }
}
