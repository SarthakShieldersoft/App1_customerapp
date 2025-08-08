//
//  ForecloseVC.swift
//  Stashfin
//
//  Created by Mac Mini on 18/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ForecloseVC: UIViewController {
    
    @IBOutlet weak var amountDueLabel: UILabel!
    @IBOutlet weak var dateBGView: UIView!
    @IBOutlet weak var dateTitleLabel: EdgeInsetLabel!
    @IBOutlet weak var dateValueLabel: EdgeInsetLabel!
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var orLabel: UILabel!
    @IBOutlet weak var payMonthlyEMIButton: UIButton!
    @IBOutlet weak var stackView: UIStackView!

    private var loanView: LoanDetailView!

    private var forecloseAmount: Double!
    private var forecloseDate: String!
    private var loansArray: [Bill]?
    private var foreclosureCharges: Double?
    private var finalAmount: Double!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.EMI_PAYMENT.rawValue
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Foreclose Payment", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(forecloseAmount: Double? = nil, date: String, loansArray: [Bill]? = nil, foreclosureCharges: Double? = nil) {
        self.forecloseAmount = forecloseAmount
        self.forecloseDate = date
        self.loansArray = loansArray
        self.foreclosureCharges = foreclosureCharges
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        if let amount = self.forecloseAmount {
            setFinalAmount(amount: amount)
        }
        
        dateBGView.layer.borderColor = UIColor.white.cgColor
        dateBGView.layer.borderWidth = 1.0
        dateBGView.setCornerRadius()
        
        dateTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        dateValueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)

        dateTitleLabel.textColor = Color.DARK_RED
        dateValueLabel.textColor = .white
        
        dateTitleLabel.text = "Amount Till Date"
        dateValueLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: self.forecloseDate)
        
        buttonView.setProperties(nextBtnTitle: "Pay Now", delegate: self)
        
        orLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        orLabel.text = "OR"
        
        payMonthlyEMIButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        payMonthlyEMIButton.setTitleColor(Color.DARK_RED, for: .normal)
        payMonthlyEMIButton.setTitle("Pay Monthly EMI", for: .normal)
        
        setLoanList()
    }
    
    func setFinalAmount(amount: Double) {
        self.finalAmount = amount
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Foreclose Amount",
                                                          attributes:[.font: CustomFont.shared().GETFONT_REGULAR(20)]))
        
        attributedString.append(NSAttributedString(string: "\n"+"\(amount)".formatCurrency,
                                                          attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(30)]))
        
        amountDueLabel.attributedText = attributedString
    }
    
    func setLoanList() {
        
        if let loans = self.loansArray, !loans.isEmpty {
            self.loansArray = loans.map({(item) -> Bill in
                item.isSelected = true
                return item
            })
            
            self.loanView = LoanDetailView()
            self.stackView.addArrangedSubview(self.loanView)
            self.loanView.setProperties(foreclosureCharges: self.foreclosureCharges, loansArray: self.loansArray ?? [], delegate: self)
            
            setFinalAmount(amount: self.loanView.calculateLoanAmount())
        }
    }
    
    @IBAction func payMonthlyEMIButtonClicked(_ sender: Any) {
        CommonHandler.shared().homeNavController.popViewController(animated: true)
    }
    
    private func payBillService() {
        
        var param: [String: String] = ["mode"       : "payBillEmi",
                                       "amount"     : "\(self.finalAmount!)"]
        
#if SENTINEL
        param["flag"] = "22"
#elseif STASHFIN
        param["flag"] = "1"
#endif

        if let loans = self.loansArray, !loans.isEmpty {
            let arr = loans.compactMap({bill -> String? in
                
                if bill.isSelected == true {
                    return bill.loan_id!
                }
                return nil
                
            }) as Array
            
            if !arr.isEmpty {
                param["bills"] = arr.joined(separator: ",")
            }
            else {
                CommonAlert.shared().showAlert(message: "Please select at least one loan")
                return
            }
        }
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .BILL_EMI)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension ForecloseVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        payBillService()
    }
}

extension ForecloseVC: LoanDetailViewDelegate {
    func loanChangeAction(updatedAmount: Double, loanArray: [Bill]) {
        
        self.loansArray = loanArray

        setFinalAmount(amount: updatedAmount)
    }
}
