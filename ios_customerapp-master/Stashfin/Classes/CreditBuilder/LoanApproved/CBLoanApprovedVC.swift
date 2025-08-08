//
//  CBLoanApprovedVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 28/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit


class CBListSingleView: UIView {
    @IBOutlet weak var leftLabel: UILabel!
    @IBOutlet weak var rightLabel: UILabel!

    func setProperties(leftText: String?, rightText: String?, rightFont: UIFont? = CustomFont.shared().GETFONT_REGULAR(16)) {
        leftLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        rightLabel.font = rightFont
        
        leftLabel.text = leftText
        rightLabel.text = rightText
    }
}

class CBLoanApprovedVC: UIViewController {
    
    @IBOutlet weak var grayCardView: UIView!
    @IBOutlet weak var attributedAmtLbl: UILabel!
    @IBOutlet weak var repayEmiBottomText: UILabel!
    @IBOutlet weak var repayEmiBottomView: UIView!
    @IBOutlet weak var repayEmiUpfrontInterestView: CBListSingleView!
    @IBOutlet weak var repayEmiTotalAmountView: CBListSingleView!
    @IBOutlet weak var loanAmountDetailsBtn: UIButton!
    @IBOutlet weak var proceedBtn: NextButtonView!
    @IBOutlet weak var twoStepAwayText: UILabel!
    @IBOutlet weak var expandRepayEMIBtn: UIButton!
    @IBOutlet weak var repayEMIAmt: UILabel!
    @IBOutlet weak var repayEMILbl: UILabel!
    @IBOutlet weak var instantDisbursalCardView: UIView!
    @IBOutlet weak var gettingFundsLbl: EdgeInsetLabel!
    @IBOutlet weak var instantDisbursalStackView: UIStackView!
    @IBOutlet weak var intsantDisbursalAmtLbl: UILabel!
    @IBOutlet weak var repayEMICardView: UIView!
    @IBOutlet weak var expandInstantDisbursalBtn: UIButton!
    @IBOutlet weak var instantDisbursalLbl: UILabel!
    @IBOutlet weak var instantDisbursalUpfrontAmtView: CBListSingleView!
    @IBOutlet weak var instantDisbursalTotalAmtView: CBListSingleView!
    @IBOutlet weak var instantDisbursalAdvanceView: CBListSingleView!
    @IBOutlet weak var instantDisbursalProcessingFeesView:CBListSingleView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
        
    private var planDetailsModel: CBModelClasses.CBPlansModel.PlanDetails?
    private var webPopupView: WebPagePopup!

    override func viewDidLoad() {
        getCBPlans()
        
        setupView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    @IBAction func viewEMIDetailsBtnAction(_ sender: Any) {
        let popup: CBViewEMIDetailPopUp = .fromNib()
        popup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        popup.setProperties(planDetails: planDetailsModel)
        self.view.addSubview(popup)
        
        popup.showPopup()
    }

    @IBAction func expandRepayEMIBtnAction(_ sender: UIButton) {
        hideRepayEmiFields(flag: !repayEmiTotalAmountView.isHidden)
        sender.isSelected = !sender.isSelected
    }
    
    @IBAction func expandInstantDisbursalBtnAction(_ sender: UIButton) {
        hideInstantDisbursalFields(flag: !instantDisbursalTotalAmtView.isHidden)
        sender.isSelected = !sender.isSelected
    }
    
    private func hideInstantDisbursalFields(flag : Bool){
        instantDisbursalAdvanceView.isHidden = flag
        instantDisbursalTotalAmtView.isHidden = flag
        instantDisbursalUpfrontAmtView.isHidden = flag
        instantDisbursalProcessingFeesView.isHidden = flag
    }
    
    private func hideRepayEmiFields(flag : Bool){
        repayEmiTotalAmountView.isHidden = flag
        repayEmiUpfrontInterestView.isHidden = flag
        repayEmiBottomView.isHidden = flag
    }
    
    private func setupView(){
        instantDisbursalStackView.layer.cornerRadius = 15
        instantDisbursalCardView.clipsToBounds = true
        instantDisbursalCardView.setShadow()
        instantDisbursalCardView.layer.borderWidth = 1
        instantDisbursalCardView.layer.borderColor = Color.LIGHT_GRAY.cgColor
        
        grayCardView.setShadow()
        grayCardView.setCornerRadius(radius: 10)
        
        repayEMICardView.setShadow()
        repayEMICardView.layer.cornerRadius = 20
                        
        gettingFundsLbl.text = "You will get funds in 2 parts"
        gettingFundsLbl.backgroundColor = .white
        gettingFundsLbl.textColor = Color.DARK_RED
        gettingFundsLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        gettingFundsLbl.setCornerRadius(radius: 10)
        
        repayEMIAmt.font = CustomFont.shared().GETFONT_BOLD(19)
        
        let repayFirstString = NSMutableAttributedString(string: "Repay all EMI and get this Amount", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)])
        let repaySecondString = NSMutableAttributedString(string: "\nThis amount will be disbursed once you repay all your EMIs", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(13)])
        repayFirstString.append(repaySecondString)
        repayEMILbl.attributedText = repayFirstString
        
        
        let firstString = NSMutableAttributedString(string: "Instant Disbursal Amount", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)])
        let secondString = NSMutableAttributedString(string: "\nThis amount will be disbursed instantly", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(13)])
        firstString.append(secondString)
        instantDisbursalLbl.attributedText = firstString
        
        intsantDisbursalAmtLbl.font = CustomFont.shared().GETFONT_BOLD(19)
                
        proceedBtn.setProperties(nextBtnTitle: "Proceed", delegate: self)
        
        loanAmountDetailsBtn.setTitle("Loan Amount Details", for: .normal)
        loanAmountDetailsBtn.setUnderline()
        
        twoStepAwayText.textColor = .white
        twoStepAwayText.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        
        repayEmiBottomText.text = "Get access to the balance disbursal amount once you repay all your EMIs. Don\'t worry, by holding some funds we are helping you to build your credit with timely repayment of EMIs."
        repayEmiBottomText.font = CustomFont.shared().GETFONT_REGULAR(14)
    }
    
    private func setData() {
        if let amount = planDetailsModel?.approved_amount {
            let attributedText = NSMutableAttributedString()
            attributedText.append(NSAttributedString(string: "Approved Amount\n\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20), .foregroundColor: UIColor.white]))
            attributedText.append(NSAttributedString(string: "\(amount)".formatCurrency , attributes: [.font: CustomFont.shared().GETFONT_BOLD(24),  .foregroundColor: UIColor.white]))
            attributedAmtLbl.attributedText = attributedText
        }

        intsantDisbursalAmtLbl.text = String(planDetailsModel?.instant_amount ?? 0.0).formatCurrency

        instantDisbursalTotalAmtView.setProperties(leftText: "Total Amount", rightText: "\(planDetailsModel?.instant_total_amount ?? 0)".formatCurrency, rightFont: CustomFont.shared().GETFONT_BOLD(16))

        instantDisbursalUpfrontAmtView.setProperties(leftText: "Upfront Interest", rightText: "- " + "\(planDetailsModel?.instant_upfront_interest ?? 0.0)".formatCurrency)

        instantDisbursalProcessingFeesView.setProperties(leftText: "Platform Fees", rightText: "- " + "\(planDetailsModel?.processing_fees?.get() ?? "0")".formatCurrency)
        
        instantDisbursalAdvanceView.setProperties(leftText: "Advance EMI", rightText: "- " + "\(planDetailsModel?.advance_emi ?? "0")".formatCurrency)

        

        repayEMIAmt.text = String(planDetailsModel?.balance_amount ?? 0.0).formatCurrency

        repayEmiTotalAmountView.setProperties(leftText: "Total Amount", rightText: String(planDetailsModel?.balance_total_amount ?? 0.0).formatCurrency, rightFont: CustomFont.shared().GETFONT_BOLD(16))

        repayEmiUpfrontInterestView.setProperties(leftText: "Upfront Interest", rightText: "- " + "\(planDetailsModel?.balance_upfront_interest ?? "0")".formatCurrency)


        if planDetailsModel?.cb_repeat_loan == false {
            twoStepAwayText.text = "You are just 2 steps away to get 1st Part of loan amount disbursed today!"
        }
        else {
            twoStepAwayText.text = "Pay Membership Fees to get your next Stashfin Credit Builder loan"
        }
    }
    
    @IBAction func checkBoxButtonAction(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
    private func setDeclarationView(model: CBModelClasses.CBPlansModel.DCBFormPojo) {
        
        let font1 = CustomFont.shared().GETFONT_REGULAR(16)
        let font2 = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agreed to the ",
                                                       attributes: [.font: font1]))
        
        if let url = model.credit_line_detail_sheet, !url.isEmpty {
            
            fullAttributedString.append(NSAttributedString(string: "Credit Line Details Sheet",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
            
            fullAttributedString.append(NSAttributedString(string: ", ",
                                                           attributes: [.font: font1]))
        }
        
        if let url = model.payment_undertaking, !url.isEmpty {
            
            fullAttributedString.append(NSAttributedString(string: "Payment Undertaking",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
            
            fullAttributedString.append(NSAttributedString(string: ", ",
                                                           attributes: [.font: font1]))
        }
        
        if let url = model.tc_online_disbursal, !url.isEmpty {
            
            fullAttributedString.append(NSAttributedString(string: "T&C for Online Disbursement Request",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
            
            fullAttributedString.append(NSAttributedString(string: ", ",
                                                           attributes: [.font: font1]))
        }
        
        if let url = model.schedule_for_charges, !url.isEmpty {
            
            fullAttributedString.append(NSAttributedString(string: "Schedule of Charges",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
            
            fullAttributedString.append(NSAttributedString(string: ", ",
                                                           attributes: [.font: font1]))
        }
        
        if let url = model.acknowledge_by_borrower, !url.isEmpty {
            
            fullAttributedString.append(NSAttributedString(string: "Ackowledgement by Borrower",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
        }
        
        if let url = model.venacular_declaration, !url.isEmpty {
            fullAttributedString.append(NSAttributedString(string: " and ",
                                                           attributes: [.font: font1]))

            fullAttributedString.append(NSAttributedString(string: "Venacular Declaration.",
                                                           attributes:[.link: URL(string: CommonUtils.shared().getValidatedString(string: url))!,
                                                                       .font: font2]))
        }
        
        declarationTextView.attributedText = fullAttributedString
        declarationTextView.delegate = self
        checkBoxButton.setCheckboxProperties()
    }
    
    private func checkValidation() -> Bool {
        if !checkBoxButton.isHidden, !checkBoxButton.isSelected {
            CommonAlert.shared().showAlert(message: "Please select checkbox to accept declaration")
            return false
        }
        
        return true
    }
    
    private func getCBPlans(){
        let param = ["mode" : "get_cb_plans"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {

                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: CBModelClasses.CBPlansModel.self) { data in
                    
                    planDetailsModel = data.plan_details

                    self.setData()
                    
                    if let linksData = data.agreement_links {
                        self.setDeclarationView(model: linksData)
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension CBLoanApprovedVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if checkValidation() {
            let param = ["mode" : "save_cb_plan"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any]
                {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                        CommonHandler.shared().navigateToScreen(id: page)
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
    }
}

extension CBLoanApprovedVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                self.webPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                CommonHandler.shared().currentNavController.view.addSubview(self.webPopupView)
            }
            
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
        return false
    }
}
