//
//  GFNFinalDisbursalVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit
import Firebase

enum CustomerFlag {
    case FIP
    case FCP
    case NON_FCP
}

class GFNFinalDisbursalVC: UIViewController {
    
    @IBOutlet weak var declarationTextView: CustomCheckBoxTV!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var transferMoneyBtn: NextButtonView!
    @IBOutlet weak var redBgView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var finalTransferAmtLbl: UILabel!
    
    
    private var transferMode: GFModel.TransferMode!
    private var amount: Int!
    private var customerFlag: CustomerFlag!
    private var tenure: Int!
    private var credit_shield_enable: Bool!
    private var pcr_enable: Bool!
    private var webPopupView: WebPagePopup!
    
    private var firstCardObj: CustomGFNBoxView = CustomGFNBoxView()
    private var secondCardObj: CustomGFNBoxView = CustomGFNBoxView()
    private var response: [String: Any]!
    private var data: GFNFinalDisbursalModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchDisbursalDetails(credit_shield_opt: credit_shield_enable, pcr_opt: pcr_enable, refreshViews: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setProperties() {
        redBgView.backgroundColor = Color.DARK_RED
        redBgView.round(corners: [.bottomLeft, .bottomRight], cornerRadius: redBgView.bounds.height.native / 6)
        
        transferMoneyBtn.setProperties(nextBtnTitle: "Transfer Money Now", delegate: self)
    }
    
    private func setFirstCard(refreshViews: Bool) {
        if let data = data {
            firstCardObj.setProperties(data: data, delegate: self, refreshData: refreshViews)
            if !refreshViews {
                mainStackView.addArrangedSubview(firstCardObj)
            }
        }
    }
    
    private func setSecondCard(refreshViews: Bool) {
        if let data = data {
            secondCardObj.setProperties(data: data, typeOfCard: .BillCard, delegate: self, refreshData: refreshViews)
            if !refreshViews {
                mainStackView.addArrangedSubview(secondCardObj)
            }
        }
    }
    
    private func fetchDisbursalDetails(credit_shield_opt: Bool, pcr_opt: Bool, refreshViews: Bool){
        let param = ["mode"                         : "locWithdrawalRequest",
                     "amount"                       : amount!,
                     "transfer_to"                  : transferMode.rawValue,
                     "tenure"                       : tenure!,
                     "credit_shield_enable"         : credit_shield_enable!,
                     "pcr_enable"                   : pcr_enable!,
                     "is_fip"                       : customerFlag == CustomerFlag.FIP ? true : false,
                     "credit_shield_opt"            : credit_shield_opt,
                     "pcr_opt"                      : pcr_opt] as [String : Any]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                self.response = dictionary
                
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: GFNFinalDisbursalModel.self) { data in
                    self.setProperties()
                    self.data = data
                    
                    if GFNStoredData.shared().showPCR && !refreshViews {
                        GFNStoredData.shared().isCheckedPCR = pcr_opt
                    }
                    
                    if GFNStoredData.shared().showCreditShield && !refreshViews {
                        GFNStoredData.shared().isCheckedCreditShield = credit_shield_opt
                    }
                    
                    setDynamicProperties(refresh: refreshViews)
                    setDeclarationView()
                }
            }
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().currentNavController.popViewController(animated: true)
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: CommonHandler.shared().currentNavController.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func setData(transferMode: GFModel.TransferMode, amount: Int, tenure: Int, customerFlag: CustomerFlag, credit_shield_enable: Bool, pcr_enable: Bool, elev_loc_enable: Bool) {
        self.transferMode = transferMode
        self.amount = amount
        self.tenure = tenure
        self.customerFlag = customerFlag
        self.credit_shield_enable = credit_shield_enable
        self.pcr_enable = pcr_enable
        
        GFNStoredData.shared().customerFlag = customerFlag
        GFNStoredData.shared().showPCR = pcr_enable
        GFNStoredData.shared().showCreditShield = credit_shield_enable
        GFNStoredData.shared().elev_loc_enable = elev_loc_enable
    }
    
    private func setDynamicProperties(refresh: Bool) {
        setAttributedTopTitle()
        setFirstCard(refreshViews: refresh)
        if GFNStoredData.shared().customerFlag != .NON_FCP && !GFNStoredData.shared().elev_loc_enable {
            setSecondCard(refreshViews: refresh)
        }
        setCheckBoxBtnStatus()
    }
    
    private func setAttributedTopTitle() {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "\(data?.final_disbursal_amount_l ?? "")\n\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(20), .foregroundColor: UIColor.white]))
        
        attributedText.append(NSAttributedString(string: "\(getFinalDisbursalAmt())".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(35), .foregroundColor: UIColor.white]))
        
        finalTransferAmtLbl.attributedText = attributedText
    }
    
    private func setDeclarationView() {
        
        let font = CustomFont.shared().GETFONT_REGULAR(13)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I confirm that I have read and understood all the terms outlined in the ",
                                                       attributes: [.font: font]))
        
        if let link = data?.sanction_letter, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Sanction Letter",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: ", I hereby acknowledge my agreement with them.",
                                                       attributes: [.font: font]))
        
        declarationTextView.setProperties(attributedText: fullAttributedString, delegate: self)
    }
    
    func getFinalDisbursalAmt() -> Double { //amount locally calculate (1)
        var finalDisbursalAmount: Double = 0
        
        if let finalTransferAmt = data?.final_disbursal_amount {
            if customerFlag == .NON_FCP {
                finalDisbursalAmount = finalTransferAmt - (GFNStoredData.shared().isCheckedCreditShield ? (data?.max_amount ?? 0) : 0)
            } else {
                finalDisbursalAmount = finalTransferAmt
            }
        }
        
        return finalDisbursalAmount
    }
    
    private func openGFNBottomSheet() {
        let bottomSheetPopup: GFNBottomSheetView! = .fromNib()
        if let data = data {
            bottomSheetPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(bottomSheetPopup)
            bottomSheetPopup.setProperties(data: data, vcInstance: self)
            bottomSheetPopup.showPopup()
        }
    }
    
    private func getLoanProtectionPlan(){
        let loanProtection: GFLoanProtectionPopup! = .fromNib()
        if let data = data {
            loanProtection.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(loanProtection)
            loanProtection.setProperties(insuranceTitle: data.insurance_title, insuranceDescList: data.insurance_desc, delegate: self)
            loanProtection.showPopup()
        }
    }
    
    private func popUp(htmlMsg: String, showClose: Bool = false){
        let textPopupView: CustomPopupView! = .fromNib()
        textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        textPopupView.setProperties(title: "", message: htmlMsg, showCloseButton: showClose, showNextButton: false)
        view.addSubview(textPopupView)
        textPopupView.showPopup()
    }
    
    private func getPCRReportPopUp(){
        let pcrGetReportPopup: GFPCRGetReportPopup! = .fromNib()
        pcrGetReportPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        pcrGetReportPopup.setProperties(delegate: self)
        self.view.addSubview(pcrGetReportPopup)
        pcrGetReportPopup.showPopup()
    }
    
    func setCheckBoxBtnStatus() {
        firstCardObj.setCheckBox(isSelectedPCR: GFNStoredData.shared().isCheckedPCR, isSelectedCreditShield: GFNStoredData.shared().isCheckedCreditShield)
        secondCardObj.setCheckBox(isSelectedPCR: GFNStoredData.shared().isCheckedPCR, isSelectedCreditShield: GFNStoredData.shared().isCheckedCreditShield)
    }
    
    private func setCheckBoxAndRefresh() {
        if customerFlag == .FIP {
            fetchDisbursalDetails(credit_shield_opt: GFNStoredData.shared().isCheckedCreditShield, pcr_opt: GFNStoredData.shared().isCheckedPCR, refreshViews: true)
        } else {
            setDynamicProperties(refresh: true)
        }
    }
    
    private func confirmLOCWithdrawal() {
        var param: [String : Any]  = ["mode"                         : "locWithdrawalConfirm",
                                      "amount"                       : data?.requested_amount ?? 0,
                                      "transfer_to"                  : transferMode.rawValue,
                                      "tenure"                       : tenure!,
                                      "txn_id"                       : data?.txn_id ?? "",
                                      "is_fip"                       : customerFlag == CustomerFlag.FIP ? true : false,
                                      "early_foreclosure_fees"       : data?.early_foreclosure_fees ?? 0]
        
        if GFNStoredData.shared().isCheckedCreditShield {
            param["max_amount"] = data?.max_amount ?? 0
        }
        else {
            param["max_amount"] = 0
        }
        
        if GFNStoredData.shared().isCheckedPCR {
            param["credit_report_fees"] = data?.credit_report_fees ?? 0
            param["plan_id"]            = data?.plan_id?.get() ?? ""
        }
        else {
            param["credit_report_fees"] = 0
            param["plan_id"]            = "0"
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" || status.lowercased() == "disbured" {
                    
                    let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                        var options = TYOptions()
                        
                        options.onButtonAction = {
                            if GFNStoredData.shared().isCheckedPCR {
                                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
                                
                                // Delay execution of block
                                // Remove Get Funds Screens from navigation stack after delay so that when user moves to PCRScoreVC and click back button, user lands on DashboardVC screen
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    DispatchQueue.main.async {
                                        var vcs = CommonHandler.shared().homeNavController.viewControllers
                                        for controller in vcs.reversed() {
                                            if controller.isKind(of: GFSelectAmountVC.self) || controller.isKind(of: GFTenureVC.self) || controller.isKind(of: GFNFinalDisbursalVC.self) || controller.isKind(of: ThankYouVC.self) {
                                                vcs.remove(at: vcs.firstIndex(of: controller)!)
                                            }
                                        }
                                        CommonHandler.shared().homeNavController.viewControllers = vcs
                                    }
                                }
                                
                                Webservices.shared().fetchLoginData { isSuccess in
                                    if isSuccess {
                                        //Refresh Dashboard Card - PCR Banner
                                        if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().currentNavController) as? DashboardVC {
                                            vc.setupCardCarouselData()
                                        }
                                    }
                                }
                            }
                            else {
                                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                                    menuVC.moveToHomeVC(refreshLOC: true)
                                }
                            }
                        }
                        
                        options.title = "Congratulations!"
                        
                        let attributedText = NSMutableAttributedString()
                        
                        if self.transferMode == .Bank {
                            attributedText.append(NSMutableAttributedString(string: "Funds will be transferred to your bank account shortly", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(25)]))
                        }
                        else if self.transferMode == .AmazonPay {
                            attributedText.append(NSMutableAttributedString(string: "We have successfully transferred \(self.amount!) to your Amazon Pay account", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(25)]))
                        }
                        
                        if GFNStoredData.shared().isCheckedPCR {
                            attributedText.append(NSMutableAttributedString(string: "\n\n\n\nWe have also fetched your credit report", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(22)]))
                            
                            options.buttonTitle = "Download Credit Report"
                            options.nextButtonWidthMultiplier = 0.85
                        }
                        else {
                            options.buttonTitle = "Go to Home"
                        }
                        
                        options.subtitle = attributedText
                        options.logoImage = self.transferMode == .AmazonPay ? "success_green" : "trophy"
                        options.showJourneyHeader = false
                        vc.setData(config: options)
                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                    }
                    
                    let analyticsParam = [AnalyticsParameterCurrency : "INR",
                                             AnalyticsParameterValue : "\(self.amount!)"]
                    
                    Analytics.logEvent(AnalyticsEventPurchase, parameters: analyticsParam)
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "loc_pull", parameters: analyticsParam)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: self.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}


extension GFNFinalDisbursalVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if declarationTextView.isCheckBoxSelected() {
            if self.transferMode == .Bank {
                let popupView: BankAccVerificationView = .fromNib()
                popupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, response: self.response)
                self.view.addSubview(popupView)
            }
            else {
                confirmLOCWithdrawal()
            }
        }
        else {
            CommonAlert.shared().showAlert(message: "Please accept terms and condition")
        }
    }
}

extension GFNFinalDisbursalVC: CustomGFNBoxViewDelegate {
    func pcrIsSelected(isSelected: Bool) {
        if !isSelected {
            getPCRReportPopUp()
        }
        GFNStoredData.shared().isCheckedPCR = isSelected
        setCheckBoxAndRefresh()
    }
    
    func creditShieldIsSelected(isSelected: Bool) {
        if !isSelected {
            getLoanProtectionPlan()
        }
        GFNStoredData.shared().isCheckedCreditShield = isSelected
        setCheckBoxAndRefresh()
    }
    
    func trailingBtnAction(type: SubViewBreakupType) {
        if type == .EMI_Amount {
            openGFNBottomSheet()
        }
        else if type == .PCR {
            getPCRReportPopUp()
        }
        else if type == .Credit_Shield {
            getLoanProtectionPlan()
        }
        else if type == .Disbursed_Amount_FCP {
            popUp(htmlMsg: "<html><body>Disbursal amount is net of transaction fee and upfront interest.<br>Upfront interest is not applicable if you pay back the dues by \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data?.bill_date)).</body></html>")
        }
    }
}

extension GFNFinalDisbursalVC: GFPCRGetReportPopupDelegate {
    func getReportButtonAction(tag: Int) {
        if !GFNStoredData.shared().isCheckedPCR {
            GFNStoredData.shared().isCheckedPCR = !GFNStoredData.shared().isCheckedPCR
            setCheckBoxAndRefresh()
        }
    }
}

extension GFNFinalDisbursalVC: GFLoanProtectionPopupDelegate {
    func getProtectionButtonAction(tag: Int) {
        if !GFNStoredData.shared().isCheckedCreditShield {
            GFNStoredData.shared().isCheckedCreditShield = !GFNStoredData.shared().isCheckedCreditShield
            setCheckBoxAndRefresh()
        }
    }
}

extension GFNFinalDisbursalVC: BankAccVeriViewDelegate {
    func confirmAction() {
        confirmLOCWithdrawal()
    }
}

extension GFNFinalDisbursalVC: CustomCheckBoxTVDelegate {
    func textView(shouldInteractWith URL: URL) {
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                self.webPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
            }
            
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
    }
}
