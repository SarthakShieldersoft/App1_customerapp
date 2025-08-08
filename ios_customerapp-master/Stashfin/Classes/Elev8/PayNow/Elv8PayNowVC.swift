//
//  Elv8PayNowVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 09/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8PayNowVC: UIViewController {
    
    @IBOutlet weak var payNowBtn: NextButtonView!
    @IBOutlet weak var viewEMIBtn: UIButton!
    @IBOutlet weak var cardView: Elv8PayNowCardView!
    @IBOutlet weak var customTableView: Elv8CustomTableView!
    
    private var infoPopupView: FeeDetailsPopupView!
    private var textPopupView: CustomPopupView!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView(){
        self.view.backgroundColor = Color.LIGHTER_GRAY
                
        viewEMIBtn.addViewBorder(borderColor: UIColor.black.cgColor, borderWith: 1, borderCornerRadius: 15)
        viewEMIBtn.setButtonTextAndRightIcon(title: "View EMI Details  ", image: "arrow_next_small")
        viewEMIBtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(13)

        payNowBtn.setProperties(nextBtnTitle: "Pay Now", delegate: self)
           
        cardView.setProperties(delegate: self, model: setCardEMIDetails())
        customTableView.setupList()
        
        if StoredData.shared().loginDataModel?.is_payment_overdue == true && StoredData.shared().openPayBillEMIScreen == true {
            StoredData.shared().setOpenPayBillEMIScreen(show: false)
            
            self.moveToPayNowScreen()
        }
    }
    
    private func setCardEMIDetails() -> Elv8PayNowCardView.DataModel {
        let emiDateLblText = "EMI Date"
        let payableAmtLblText = "Total Payable Amount"
        let totalTenureLblText = "Total Tenure(days)"

        var amountLblText = "Amount Due"
        var overdueDisclamerText = ""
        var amountText = ""
        var dateLblText = ""
        var payableAmtText = ""
        var tenureText = ""
        
        if let data = StoredData.shared().elv8DataModel {
            if let overdueCharge = data.overdueCharges, let overdueChargeInInt = Int(overdueCharge), overdueChargeInInt > 0 {
                overdueDisclamerText = "Overdue charges are being added everyday"
                amountLblText = "Your loan is overdue"
                
                if let aging = data.ageing?.get(), let ageing = Int(aging), ageing > 0 {
                    amountLblText = amountLblText.appending(ageing > 1 ?  " \(ageing) days" : " \(ageing) day")
                }
            }
            
            if let amountDue = data.emiRemainingAmount {
                amountText = "\(amountDue)".formatCurrency
            }
            if let emiDate = data.emiDateElevate {
                dateLblText = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiDate)
            }
            if let totalPrincipalElev8 = data.totalPrincipleElevate, let totalInterestElev8 = data.totalInterestElevate {
                payableAmtText = "\((Double(totalPrincipalElev8) ?? 0) + (Double(totalInterestElev8) ?? 0))".formatCurrency
            }
            if let totalTenure = data.approvedTenureElevate {
                tenureText = totalTenure
            }
        }
        
        return Elv8PayNowCardView.DataModel(amountText: amountText, amountLblText: amountLblText, emiDateLblText: emiDateLblText, payableAmtLblText: payableAmtLblText, totalTenureLblText: totalTenureLblText, overdueDisclamerText: overdueDisclamerText, dateLblText: dateLblText, payableAmtText: payableAmtText, tenureText: tenureText)
    }
    
    @IBAction func viewEMIBtnAction(_ sender: UIButton) {
        if self.textPopupView == nil
        {
            var totalPayableAmount = "0"
            var principleAmount = "0"
            var interestAmount = "0"
            var emiTenureElevate = "0"
            var emiList = ""

            if let data = StoredData.shared().elv8DataModel {
                if let amount = data.totalPayableAmount {
                    totalPayableAmount = "\(amount)"
                }
                if let amount = data.principleAmount {
                    principleAmount = "\(amount)"
                }
                if let amount = data.interestAmount {
                    interestAmount = "\(amount)"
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
            
            totalPayableAmount = totalPayableAmount.formatCurrency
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
                <td style="text-align: center">\(totalPayableAmount)</td>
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
                <td style="text-align: center" bgcolor="lightgrey">EMI Cycle (days)</td>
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
    
    private func moveToPayNowScreen() {
        CommonHandler.shared().moveToPaymentScreen(urlType: .ELV8_EMI)
    }
}

extension Elv8PayNowVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        moveToPayNowScreen()
    }
}

extension Elv8PayNowVC: Elv8PayNowCardViewDelegate {
    func amountDueInfoAction() {
        var arr = [KeyValueModel]()
        
        if let data = StoredData.shared().elv8DataModel {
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
            if let fees = data.credit_report_fee, let amount = Double(fees), amount > 0 {
                total += amount
                arr.append(KeyValueModel(field: "Credit Report Fees", value: "\(amount)".formatCurrency))
            }
            
            arr.append(KeyValueModel(field: "Total", value: "\(total)".formatCurrency))
        }
        
        cardView.showInfoButtonPopup(list: arr, title: "Amount Due")
    }
    
    func totalPayableAmountInfoAction() {
        var arr = [KeyValueModel]()
        
        if let data = StoredData.shared().elv8DataModel {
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
            if let fees = data.credit_report_fee, let amount = Double(fees), amount > 0 {
                total += amount
                arr.append(KeyValueModel(field: "Credit Report Fees", value: "\(amount)".formatCurrency))
            }
            
            arr.append(KeyValueModel(field: "Total", value: "\(total)".formatCurrency))
        }
        
        cardView.showInfoButtonPopup(list: arr, title: "Total Payable Amount")
    }
}
