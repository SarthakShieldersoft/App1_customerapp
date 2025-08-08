//
//  PayToSnoozeVC.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PayToSnoozeVC: UIViewController {
    
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var paymentTitleLabel: UILabel!
    @IBOutlet weak var paymentLabel: UILabel!
    
    @IBOutlet weak var snooze1: SnoozeFeeView!
    @IBOutlet weak var snooze1Height: NSLayoutConstraint!
    
    @IBOutlet weak var snooze2: SnoozeFeeView!
    @IBOutlet weak var snooze2Height: NSLayoutConstraint!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var detailTextView: NonSelectableLinkTextView!
    
    private var reasonID: String!
    private var reasonDesc: String!
    
    private var qryPopupView: RaiseYourQueryPopupView!
    private var paybleAmount = 0.0
    
    private var moratoriumIntrst = 0.0
    private var feeWithoutIntrst = 0.0
    private var feeWithIntrst = 0.0
    
    private var newEMIDate = ""
    
    private let TAG_OPTION1 = 101
    private let TAG_OPTION2 = 102
    
    private var dataObject: [String : Any]!
    
    
    override func loadView() {
        super.loadView()
        getSnoozeDetailsService()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.SNOOZE_EMI_DETAILS.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Snooze My EMI", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setReason(id: String, description: String) {
        self.reasonID = id
        self.reasonDesc = description
    }
    
    private func setupView() {
        
        paymentTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        paymentTitleLabel.text = "Pay To Snooze"
        
        paymentLabel.font = CustomFont.shared().GETFONT_BOLD(30)
        updatePayment()
        
        headerView.setBackgroundImage(imageName: "payment_bg")
        
        buttonView.setProperties(nextBtnTitle: "Pay Now", delegate: self)
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "If you have any concerns regarding the payment of the fees, you can reach out to us ",
                                                              attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        fullAttributedString.append(NSAttributedString(string: "here",
                                                              attributes:[.link: URL(string: "local")!,
                                                                          .font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        detailTextView.setProperties(attributedText: fullAttributedString)
        detailTextView.delegate = self
    }
    
    private func updatePayment() {
        paymentLabel.text = "\(paybleAmount)".formatCurrency
    }
    
    private func getSnoozeDetailsService() {
        
        let param: [String: Any] = ["mode" : "snooze_details"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let data = dictionary["details_array"] as? [String : Any] {
                
                self.dataObject = data
                
                self.newEMIDate = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: CommonUtils.shared().getValidatedString(string: data["new_emi_date"]))
                
                self.feeWithoutIntrst = Double(CommonUtils.shared().getValidatedString(string: data["fee_without_intst"]))!
                self.moratoriumIntrst = Double(CommonUtils.shared().getValidatedString(string: data["moratorium_intrst"]))!
                self.feeWithIntrst = Double(CommonUtils.shared().getValidatedString(string: data["fee_with_intst"]))!
                
                
                self.snooze1.setProperties(constraints: self.snooze1Height,
                                           tagTitle: "Option 1",
                                           title: "Snooze Fee",
                                           description: "Pay Snooze fee to postpone your EMI by 1 month",
                                           data: data,
                                           payAmount: "\(self.feeWithoutIntrst)".formatCurrency,
                                           snoozeInterest: "\(self.moratoriumIntrst)",
                    delegate: self,
                    tag: self.TAG_OPTION1)
                
                
                self.snooze2.setProperties(constraints: self.snooze2Height,
                                           tagTitle: "Option 2",
                                           title: "Snooze Fee + Interest",
                                           description: "Pay Snooze interest upfront to reduce the Snooze Fee",
                                           data: data,
                                           payAmount: "\(self.feeWithIntrst + self.moratoriumIntrst)".formatCurrency,
                                           snoozeInterest: "-",
                                           delegate: self,
                                           tag: self.TAG_OPTION2)
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func snoozeZeroFeeService(gotoPayment: Bool = false) {
        
        let param: [String: String] = ["mode"        : "snooze_zero_fees",
                                       "reason_id"   : self.reasonID,
                                       "reason_desc" : self.reasonDesc]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    if gotoPayment {
                        self.payBillService()
                    }
                    else {
                        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                            menuVC.moveToHomeVC(refreshLOC: true)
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
    
    private func payBillService() {
        
        var amount = 0.0
        var fee = 0.0
        var interest = 0.0
        
        if snooze1.checkBoxButton.isSelected {
            amount = self.feeWithoutIntrst
            fee = self.feeWithoutIntrst
            interest = 0.0
        }
        else {
            amount = self.feeWithIntrst
            fee = self.feeWithIntrst + self.moratoriumIntrst
            interest = self.moratoriumIntrst
        }
        
        let param: [String: String] = ["mode"           : "payBillEmi",
                                       "amount"         : "\(amount)",
                                       "snooze_fee"     : "\(fee)",
                                       "snooze_int"     : "\(interest)",
                                       "flag"           : "3",
                                       "reason_id"      : self.reasonID,
                                       "reason_desc"    : self.reasonDesc]
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .SNOOZE, date: self.newEMIDate)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension PayToSnoozeVC: SnoozeOptionDelegate {
    func checkboxAction(tag: Int) {
        if tag == TAG_OPTION1 {
            snooze2.checkBoxButton.isSelected = false
            
            paybleAmount = snooze1.checkBoxButton.isSelected ? feeWithoutIntrst : 0.0
            
            updatePayment()
        }
        else if tag == TAG_OPTION2 {
            snooze1.checkBoxButton.isSelected = false
            
            paybleAmount = snooze2.checkBoxButton.isSelected ? self.feeWithIntrst + self.moratoriumIntrst : 0.0
            
            updatePayment()
        }
    }
}

extension PayToSnoozeVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if snooze1.checkBoxButton.isSelected || snooze2.checkBoxButton.isSelected {
            if snooze1.checkBoxButton.isSelected, self.feeWithoutIntrst == 0 {
                snoozeZeroFeeService()
            }
            else if snooze2.checkBoxButton.isSelected, self.feeWithIntrst == 0 {
                snoozeZeroFeeService(gotoPayment: true)
            }
            else {
                payBillService()
            }
        }
        else {
            CommonAlert.shared().showAlert(message: "Please select 1 option to pay")
        }
    }
}

extension PayToSnoozeVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if URL.absoluteString == "local"
        {
            if self.qryPopupView == nil
            {
                self.qryPopupView = .fromNib()
                self.qryPopupView.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.view.addSubview(self.qryPopupView)
            }
            
            self.qryPopupView.showPopup()
        }
        return false
    }
}
