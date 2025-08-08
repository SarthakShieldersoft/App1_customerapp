//
//  CBHomeDashBoardVC.swift
//  Stashfin
//
//  Created by Sanchit Walia on 25/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBHomeDashBoardVC : UIViewController {
    
    @IBOutlet weak var creditLineCard: CBDashboardCustomCard!
    @IBOutlet weak var viewEMIDetailsBtn: UIButton!
    @IBOutlet weak var payNowBtn: NextButtonView!    
    @IBOutlet weak var elv8PayNowCardView: Elv8PayNowCardView!
    @IBOutlet weak var balanceDisburseAmtCard: CBDashboardCustomCard!
    
    private var textPopupView: CustomPopupView!
    private var dashboardModel: CBDashboardModel?

    struct CBDashboardModel: Codable {
        let emiRemainingAmount: Double?
        let emiDateElevate: String?
        let totalPrincipleElevate: String?
        let totalInterestElevate: String?
        let approvedTenureElevate: String?
        let overdueCharges: String?
        let principleAmount: Double?
        let interestAmount: Double?
        let totalPayableAmount: Double?
        let emiTenureElevate: String?
        let balanceDisbursalAmount: String?
        let CurrentLoanEmiDetails: [CurrentLoanEmiCreditBuilder]?
        
        struct CurrentLoanEmiCreditBuilder: Codable {
            let emi_date: String?
            let amount: String?
            let emi_status: String?
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        getCBProcessingFees()
        setupView()
        
        if StoredData.shared().loginDataModel?.is_payment_overdue == true && StoredData.shared().openPayBillEMIScreen == true {
            StoredData.shared().setOpenPayBillEMIScreen(show: false)
            
            CommonHandler.shared().moveToPaymentScreen()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView{
            header.isHidden = true
        }
    }
    
    private func setupView(){
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Stashfin", attributes: [.font: CustomFont.shared().GETFONT_BOLD(24)]))
        fullAttributedString.append(NSAttributedString(string: "\n\nCredit Line Card", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))
        creditLineCard.setProperties(attributedText: fullAttributedString, cardBackgroundColor: Color.CARD_PINK, leadingImage: "stashCard", showLock: true, showNextButton: false)
        creditLineCard.isHidden = true //SA-3836
        
        payNowBtn.setProperties(nextBtnTitle: "Pay Now",delegate: self)
        
        viewEMIDetailsBtn.setTitle("View EMI Details", for: .normal)
        viewEMIDetailsBtn.setUnderline()
    }
    
    @IBAction func viewEMIBtnAction(_ sender: UIButton) {
        if self.textPopupView == nil
        {
            var totalPayableAmount = 0.0
            var principleAmount = "0"
            var interestAmount = "0"
            var emiTenureElevate = "0"
            var emiList = ""

            if let data = self.dashboardModel {
                if let amount = data.principleAmount {
                    principleAmount = "\(amount)"
                    totalPayableAmount += amount
                }
                if let amount = data.interestAmount {
                    interestAmount = "\(amount)"
                    totalPayableAmount += amount
                }

                if let amount = data.emiTenureElevate {
                    emiTenureElevate = "\(amount)"
                }
                
                if let emiDetails = data.CurrentLoanEmiDetails
                {
                    for emi in emiDetails
                    {
                        let emiDate = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emi.emi_date)
                        let emiAmount = CommonUtils.shared().getValidatedString(string: emi.amount?.formatCurrency)
                        let emiStatus = CommonUtils.shared().getValidatedString(string: emi.emi_status)
                        
                        var bgcolor = "white"
                        
                        if emiStatus.lowercased() == "paid" {
                            bgcolor = "green"
                        }
                        
                        emiList.append("""
                                    <tr>
                                    <td style="text-align: center">\(emiDate)</td>
                                    <td style="text-align: center">\(emiAmount)</td>
                                    <td style="text-align: center" bgcolor="\(bgcolor)">\(emiStatus)</td>
                                    </tr>
                                    """)
                    }
                }
            }
            
            let totalEMIAmount = "\(totalPayableAmount)".formatCurrency
            principleAmount = principleAmount.formatCurrency
            interestAmount = interestAmount.formatCurrency

            
            let msg = """
            <!DOCTYPE html>
            <html>
              <head>
                <style>
                table,
                th,
                td {
                    border: 1px solid grey;
                    border-collapse: collapse;
                    padding-right: 10px;
                    padding-left: 10px;
                    padding-top: 5px;
                    padding-bottom: 5px;
                }
                </style>
              </head>
              <body>
            <table style="width: 100%">
              <tr>
                <td style="text-align: center" bgcolor="lightgrey">Total EMI Amount</td>
                <td style="text-align: center">\(totalEMIAmount)</td>
              </tr>
              <tr>
                <td style="text-align: center" bgcolor="lightgrey">EMI Principal</td>
                <td style="text-align: center">\(principleAmount)</td>
              </tr>
              <tr>
                <td style="text-align: center" bgcolor="lightgrey">EMI Interest</td>
                <td style="text-align: center">\(interestAmount)</td>
              </tr>
              <tr>
                <td style="text-align: center" bgcolor="lightgrey">Number of EMIs</td>
                <td style="text-align: center">\(emiTenureElevate)</td>
              </tr>
            </table>
            <br>
            <table style="width: 100%">
              <tr>
                <th bgcolor="lightgrey">EMI Date</th>
                <th bgcolor="lightgrey">EMI Amount</th>
                <th bgcolor="lightgrey">EMI Status</th>
              </tr>
              \(emiList)
            </table>
              </body>
            </html>
    """
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "EMI Details", message: msg, showCloseButton: true, showNextButton: false)
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func getElv8CardEMIModel() -> Elv8PayNowCardView.DataModel {
        let amountLblText = "Amount Due"
        let emiDateLblText = "EMI Date"
        let payableAmtLblText = "Total Payable Amount"
        let totalTenureLblText = "Number of EMIs"
        
        var amountText = ""
        var dateLblText = ""
        var payableAmtText = ""
        var tenureText = ""

        if let amountDue = self.dashboardModel?.emiRemainingAmount, let emiDate = self.dashboardModel?.emiDateElevate, let totalPayableAmount = self.dashboardModel?.totalPayableAmount, let totalTenure = self.dashboardModel?.approvedTenureElevate {
            
            amountText = "\(amountDue)".formatCurrency
            dateLblText = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiDate)
            payableAmtText = "\(totalPayableAmount)".formatCurrency
            tenureText = totalTenure
        }
        
        return Elv8PayNowCardView.DataModel(amountText: amountText, amountLblText: amountLblText, emiDateLblText: emiDateLblText, payableAmtLblText: payableAmtLblText, totalTenureLblText: totalTenureLblText, overdueDisclamerText: "", dateLblText: dateLblText, payableAmtText: payableAmtText, tenureText: tenureText)
    }
    
    private func getCBProcessingFees() {
        let param = ["mode" : "get_cb_dashboard"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in

            if let dictionary = responseObj as? [String : Any] {

                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: CBDashboardModel.self) { data in
                    
                    self.dashboardModel = data
                    
                    elv8PayNowCardView.setProperties(delegate: self, model: getElv8CardEMIModel())
                    
                    if let balanceAmount = self.dashboardModel?.balanceDisbursalAmount {
                        
                        let fullAttributedString = NSMutableAttributedString()
                        fullAttributedString.append(NSAttributedString(string: "\(balanceAmount)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(24)]))
                        fullAttributedString.append(NSAttributedString(string: "\n\nBalance Disbursal Amount", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))
                        fullAttributedString.append(NSAttributedString(string: "\n\n(To be disbursed post all EMI's repayment)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(12)]))

                        balanceDisburseAmtCard.setProperties(attributedText: fullAttributedString, cardBackgroundColor: Color.CARD_GRAY, leadingImage: "moneyHat", showLock: true, showNextButton: false)
                    }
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

extension CBHomeDashBoardVC: Elv8PayNowCardViewDelegate {
    func amountDueInfoAction() {
        var arr = [KeyValueModel]()
        
        if let data = self.dashboardModel {
            var total = 0.0
            
            if let amount = data.principleAmount {
                total += amount
                arr.append(KeyValueModel(field: "Principal", value: "\(amount)".formatCurrency))
            }
            if let amount = data.interestAmount {
                total += amount
                arr.append(KeyValueModel(field: "Interest", value: "\(amount)".formatCurrency))
            }
            if let overdueCharge = data.overdueCharges, let amount = Double(overdueCharge), amount > 0 {
                total += amount
                arr.append(KeyValueModel(field: "Overdue Charges", value: "\(amount)".formatCurrency))
            }
            
            arr.append(KeyValueModel(field: "Total", value: "\(total)".formatCurrency))
        }
        
        elv8PayNowCardView.showInfoButtonPopup(list: arr, title: "Amount Due")
    }
    
    func totalPayableAmountInfoAction() {
        var arr = [KeyValueModel]()
        
        if let data = self.dashboardModel {
            var total = 0.0
            
            if let totalPrincipleElevate = data.totalPrincipleElevate, let amount = Double(totalPrincipleElevate) {
                total += amount
                arr.append(KeyValueModel(field: "Principal", value: "\(amount)".formatCurrency))
            }
            if let totalInterestElevate = data.totalInterestElevate, let amount = Double(totalInterestElevate) {
                total += amount
                arr.append(KeyValueModel(field: "Interest", value: "\(amount)".formatCurrency))
            }
            if let overdueCharge = data.overdueCharges, let amount = Double(overdueCharge), amount > 0 {
                total += amount
                arr.append(KeyValueModel(field: "Overdue Charges", value: "\(amount)".formatCurrency))
            }
            
            arr.append(KeyValueModel(field: "Total", value: "\(total)".formatCurrency))
        }
        
        elv8PayNowCardView.showInfoButtonPopup(list: arr, title: "Total Payable Amount")
    }
}

extension CBHomeDashBoardVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().moveToPaymentScreen(urlType: .CB_FEE_PAYMENT)
    }
}
