//
//  NewLoginVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit
import MessageUI

class NewLoginVC : UIViewController {
    
    private let MENU_LOGIN_ID  = 1000
    private let MENU_LOGIN_EMAIL_ID  = 1001

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var textFieldView: CustomTextFieldView!
    @IBOutlet weak var nxtBUtton: NextButtonView!
    @IBOutlet weak var aggrementTextView: NonSelectableLinkTextView!
    @IBOutlet weak var rightMenuButton: UIButton!
    
    let vModel = NewLoginVM()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //8920337503, 7290010461
        CommonHandler.shared().showFloatingButton(hide: true)
    }
    
    private func doInitialConfigurations(){
        rightMenuButton.isHidden = !ServiceUrl.TESTING_MODE
        
        rightMenuButton.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            
            let menuOptionArray: [ListModel] = [ListModel(title: "Login with OTP", itemID: self.MENU_LOGIN_ID),
                                                ListModel(title: "Login with Email", itemID: self.MENU_LOGIN_EMAIL_ID)]
            
            let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "SimpleListVC") as? SimpleListVC {
                vc.setData(listArray: menuOptionArray, delegate: self, width: 180)
                
                if let popoverPresentationController = vc.popoverPresentationController {
                    if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                        vc.resignFirstResponder()
                        vc.view.endEditing(true)
                    }
                    
                    popoverPresentationController.permittedArrowDirections = .up
                    popoverPresentationController.sourceView = self.rightMenuButton
                    popoverPresentationController.sourceRect = self.rightMenuButton.bounds
                    popoverPresentationController.delegate = self
                    CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
                }
            }
        }
                
        titleLbl.text = vModel.getTextForTitle1()
        titleLbl.textColor = Color.DARK_BLUE
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(30)
                
        textFieldView.setProperties(placeHolder: vModel.getPlaceHolderText(), type: .Mobile, removeTopMargin: true, showLeftIcon: true, leftIcon: "loginphone")
        
        nxtBUtton.setProperties(nextBtnTitle: vModel.nxtButtonText())
        
        aggrementTextView.setProperties(attributedText: vModel.setTermsAgreementView())
        aggrementTextView.isScrollEnabled = false
        aggrementTextView.linkTextAttributes = [.foregroundColor: Color.LIGHT_BLUE]
        
        vModel.mobileNumber.bidirectionalBind(to: textFieldView.getField().reactive.text)
        
        nxtBUtton.getButton().reactive.controlEvents(.touchUpInside).bind(to: self) { me, val in
            if me.vModel.requestOTP.value{
                self.vModel.callGetOtpService()
            } else {
                me.openSMSView()
            }
        }
        vModel.requestOTP.bind(to: self) { me, val in
            me.nxtBUtton.setProperties(nextBtnTitle: self.vModel.nxtButtonText())
        }
        vModel.resendSMS.bind(to: self) { me, val in
            if val {
                me.openSMSView()
            }
        }
        vModel.verifyView.bind(to: self) { me, val in
            if val {
                me.vModel.showVerifyView()
            }
        }
        vModel.noSimError.bind(to: self) { me, val in
            if val {
                me.vModel.showNoSimView()
            }
        }
        vModel.errorView.bind(to: self) { me, val in
            if val {
                me.vModel.showErrorView()
            }
        }
    }
    
    func randomString(length: Int) -> String {
        let letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<length).map{ _ in letters.randomElement()! })
    }
    
    private func getNumberToSendSMS(index: Int) -> String {
        var reverseMobileNumber = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .reverse_mobile_number)

        if reverseMobileNumber.isEmpty {
            reverseMobileNumber = "9522200310,6262642222"
        }
        
        let numbers = reverseMobileNumber.components(separatedBy: ",")

        return numbers[index % numbers.count]
    }
    
    func openSMSView() {

        if !CommonUtils.shared().checkForReachabilityMode() {
            return
        }
        if (vModel.mobileNumber.value?.count ?? 0) != Constants.MOBILE_NUMBER_LENGTH {
            CommonAlert.shared().showAlert(message: "Enter valid mobile number")
            return
        }
        
//        //This is for Production Testing on Mobile Number - 7290010461
//        if ServiceUrl.TESTING_MODE {
//            self.vModel.verifyView.value = true
//            return
//        }
//        else {
            if !vModel.isAvailableSIM {
                self.vModel.noSimError.value = true
                return
            }
//        }
             
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_rev_btn")
        
        vModel.randomString.value = randomString(length: 16)
        
        vModel.recipientNumber.value = getNumberToSendSMS(index: vModel.sendMsgFailCount.value)
                
        let composeVC = MFMessageComposeViewController()
        composeVC.messageComposeDelegate = self
        composeVC.recipients = [vModel.recipientNumber.value]
        composeVC.body = String.init(format: ServiceUrl.MESSAGE_FORMAT, vModel.randomString.value)
        
        if MFMessageComposeViewController.canSendText() {
            self.present(composeVC, animated: true, completion: nil)
        }
        else {
            CommonAlert.shared().showAlert(message: "Unable to send SMS")
        }
    }
}

extension NewLoginVC: SimpleListVCDelegate {
    
    func selectedListOption(item: ListModel) {
        
        if item.itemID == self.MENU_LOGIN_ID {
            self.vModel.continueWithOTP()
        }
        else if item.itemID == self.MENU_LOGIN_EMAIL_ID {
            CommonHandler.shared().currentNavController.dismiss(animated: true) {
                CommonHandler.shared().loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "LoginWithEmailVC", storyboardName: Storyboard.LOGIN_FLOW), animated: true)
            }
        }
    }
}

extension NewLoginVC: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}


extension NewLoginVC: MFMessageComposeViewControllerDelegate {
    func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        
        self.vModel.sendMsgFailCount.value += 1
        
        switch result {
        case .failed:
            controller.dismiss(animated: true, completion: nil)
            self.vModel.errorView.value = true
        case .sent:
            controller.dismiss(animated: true, completion: nil)
            self.vModel.verifyView.value = true
        default:
            controller.dismiss(animated: true, completion: nil)
        }
    }
}

