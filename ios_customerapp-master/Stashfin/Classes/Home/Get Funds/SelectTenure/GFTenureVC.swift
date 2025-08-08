//
//  GFTenureVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 13/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class GFTenureVC: UIViewController {
    
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var continueBtn: NextButtonView!
    @IBOutlet weak var repaymentFlexibilityCard: GFCustomCard!
    @IBOutlet weak var infoDesc: GFCustomCard!
    @IBOutlet weak var expectedEMIAmtLbl: UILabel!
    @IBOutlet weak var maxTenureLbl: UILabel!
    @IBOutlet weak var minTenureLbl: UILabel!
    @IBOutlet weak var tenureSlider: UISlider!
    @IBOutlet weak var tenureLbl: UILabel!
    @IBOutlet weak var periodLbl: UILabel!
    @IBOutlet weak var loanAmtTopView: UIView!
    @IBOutlet weak var changeAmtBtn: UIButton!
    @IBOutlet weak var loanAmtTopLbl: UILabel!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var checkBoxButton: UIButton!

    private let DEFAULT_STEPS: Float = 3  //interval is hardcoded as discussed
    
    private var amount: Int = 0
    private var transferMode: GFModel.TransferMode!
    private var emiBillDate: String?
    private var firstEmiDate = ""
    private var tenureToAmountMap = [Int: Int]()
    private var isFIP = false
    private var credit_shield_enable = false
    private var pcr_enable = false
    private var elev_loc_enable = false
    
    override func viewDidLoad() {
        fetchCustomerFlagDetails()
        fetchTenureAndAmount()
        setProperties()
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
    
    private func setProperties(){
        self.bgView.isHidden = true
        
        let attributedTxt = NSMutableAttributedString()
        attributedTxt.append(NSAttributedString(string: "Loan Amount\n\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(20)]))
        attributedTxt.append(NSAttributedString(string: "\(amount)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(30)]))
        loanAmtTopLbl.attributedText = attributedTxt
        
        changeAmtBtn.setTitle("Change Amount?", for: .normal)
        changeAmtBtn.setTitleColor(Color.DARK_BLUE, for: .normal)
        changeAmtBtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        loanAmtTopView.backgroundColor = Color.CARD_GF_AMT_CRED
        loanAmtTopView.setShadow()
        loanAmtTopView.layer.cornerRadius = 5
        
        periodLbl.text = "Select Repayment Period"
        periodLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        tenureLbl.font = CustomFont.shared().GETFONT_REGULAR(23)
        
        tenureSlider.thumbTintColor = .red
        tenureSlider.minimumTrackTintColor = Color.SLIDER_MIN_TINT
        tenureSlider.maximumTrackTintColor = Color.SLIDER_MAX_TINT
        
        minTenureLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        maxTenureLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        setDeclarationView()
        
        continueBtn.setProperties(nextBtnTitle: "Continue", delegate: self, isEnabled: false)
    }
    
    private func setDeclarationView() {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I confirm that my annual household income is greater than INR 3 lakhs.",
                                                       attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(16)]))
                
        declarationTextView.setProperties(attributedText: fullAttributedString)

        checkBoxButton.setCheckboxProperties(isSelected: true)
    }
    
    @IBAction func checkBoxAction(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    private func repaymentCard(tenure: Int){
        if CommonHandler.shared().isBillingOrFCPCustomer() || isFIP {
            let attributedTxt3 = NSMutableAttributedString()
            attributedTxt3.append(NSAttributedString(string: "Enjoy flexibility of repayments\n\n", attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(16)]))
            attributedTxt3.append(NSAttributedString(string: "If you are unable to pay the amount by due date \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiBillDate)), then the amount will be converted to \(tenure) months easy installments automatically at a conversion charge. The first installment will be due on \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: firstEmiDate))", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(12)]))
            repaymentFlexibilityCard.setProperties(attributedText: attributedTxt3, cardBackgroundColor: Color.CARD_GF_AMT_CRED)
        }
    }
    
    private func infoDescAndInterest(fcpFee: String, fcpInterest: Int){
        infoDesc.setProperties(attributedText: NSMutableAttributedString(string: "I will pay amount \("\(amount)".formatCurrency) on \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiBillDate)) at only \(fcpFee)% transaction fee and at \(fcpInterest)% interest", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]), cardBackgroundColor: .white, leadingImage: "info", cardTypeView: false)
    }
    
    private func expectedEMIBasedOnTenure(tenure: Int){
        if let emiAmount = tenureToAmountMap[tenure] {
            let attributedTxt2 = NSMutableAttributedString()
            attributedTxt2.append(NSAttributedString(string: "Expected EMI Amount will be\n\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16)]))
            attributedTxt2.append(NSAttributedString(string: "\(emiAmount)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(24), .foregroundColor: Color.DARK_BLUE]))
            expectedEMIAmtLbl.attributedText = attributedTxt2
        }
    }
    
    func setData(transferMode: GFModel.TransferMode, amount: Int) {
        self.transferMode = transferMode
        self.amount = amount
    }
    
    private func fetchTenureAndAmount(){
        let param = ["mode"         : "locGetTenure",
                     "amount"       : amount,
                     "transfer_to"  : transferMode.rawValue] as [String : Any]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            self.continueBtn.enableButton()
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: GFTenureModel.self) { data in
                    self.parseLOCGetTenureResponse(data: data)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().currentNavController.popViewController(animated: true)
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: CommonHandler.shared().currentNavController.view)

        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func parseLOCGetTenureResponse(data: GFTenureModel) {
        self.bgView.isHidden = false

        var minTenure = 0
        var maxTenure = 0
        
        if let min_tenure = data.min_tenure {
            minTenure = min_tenure
        }
        
        if let max_tenure = data.max_tenure {
            maxTenure = max_tenure
        }
        
        self.tenureSlider.minimumValue = Float(minTenure)
        self.tenureSlider.maximumValue = Float(maxTenure)
        self.tenureSlider.value =  Float(maxTenure)
        self.tenureLbl.text = "\(maxTenure) Months"
        self.minTenureLbl.text = "\(minTenure) Months"
        self.maxTenureLbl.text = "\(maxTenure) Months"
        
        if let listOfExpectedEMI = data.tenure_details {
            for details in listOfExpectedEMI {
                if let tenure = details.tenure, let expectedEMI = details.expected_emi_amount {
                    tenureToAmountMap[tenure] = Int(expectedEMI)
                }
            }
        }
        
        self.expectedEMIBasedOnTenure(tenure: maxTenure)
        
        if CommonHandler.shared().isBillingOrFCPCustomer() || isFIP {
            var fcpFee = ""
            if let fcp_fee = data.fcp_fee?.get() {
                fcpFee = fcp_fee
            }
            
            var fcpInterest = 0
            if let fcpinterest = data.fcp_interest?.get(), let fcpInterestInt = Int(fcpinterest) {
                fcpInterest = fcpInterestInt
            }
            
            var date = ""
            if let emidate = data.bill_date {
                date = emidate
            }
            
            if let emidate = data.first_emi_date {
                self.firstEmiDate = emidate
            }
            
            self.emiBillDate = date
            self.infoDescAndInterest(fcpFee: fcpFee, fcpInterest: fcpInterest)
            self.repaymentCard(tenure: maxTenure)
        }
    }
    
    @IBAction func onSliderValueChanged(_ sender: Any) {
        let roundedValue = round(tenureSlider.value / DEFAULT_STEPS) * DEFAULT_STEPS
        tenureSlider.value = roundedValue
        tenureLbl.text = "\(Int(roundedValue)) Months"
        expectedEMIBasedOnTenure(tenure: Int(roundedValue))
        repaymentCard(tenure: Int(roundedValue))
    }
    
    @IBAction func onClickChangeAmt(_ sender: Any) {
        CommonHandler.shared().homeNavController.popViewController(animated: true)
    }
    
    private func fetchCustomerFlagDetails() {
        let param = ["mode" : "customer_feature_flag"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: TenureConfirmModel.self) { data in
                    
                    if let is_fip = data.is_fip {
                        self.isFIP = is_fip
                    }
                    
                    if let elevLocEnable = data.fcp_enabled {
                        self.elev_loc_enable = elevLocEnable
                    }
                    
                    if let credit_shield_enable = data.credit_shield_enable {
                        self.credit_shield_enable = credit_shield_enable
                    }
                    
                    if let pcr_enable = data.pcr_enable {
                        self.pcr_enable = pcr_enable
                    }
                    
                    let isFCPorFIP = CommonHandler.shared().isBillingOrFCPCustomer() || isFIP
                    
                    infoDesc.isHidden = !isFCPorFIP || elev_loc_enable
                    repaymentFlexibilityCard.isHidden = !isFCPorFIP || elev_loc_enable
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension GFTenureVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if checkBoxButton.isSelected {
            let flag = isFIP ? CustomerFlag.FIP : (CommonHandler.shared().isBillingOrFCPCustomer() ? CustomerFlag.FCP : CustomerFlag.NON_FCP)
            
            let st = UIStoryboard(name: Storyboard.GET_FUNDS, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "GFNFinalDisbursalVC") as? GFNFinalDisbursalVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                
                vc.setData(transferMode: self.transferMode, amount: self.amount, tenure: Int(tenureSlider.value), customerFlag: flag, credit_shield_enable: self.credit_shield_enable, pcr_enable: self.pcr_enable, elev_loc_enable: self.elev_loc_enable)
            }
        }
        else {
            CommonAlert.shared().showAlert(message: "Please tick the check box in order to proceed further.")
        }
    }
}
