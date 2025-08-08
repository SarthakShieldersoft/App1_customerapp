//
//  LoanDetailView.swift
//  Stashfin
//
//  Created by Mac on 28/07/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol LoanDetailViewDelegate {
    func loanChangeAction(updatedAmount: Double, loanArray: [Bill])
}

class LoanDetailView: UIView {
    
    private var delegate: LoanDetailViewDelegate?
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var selectLabel: EdgeInsetLabel!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var cardButton: UIButton!
    
    private var loansArray = [Bill]()
    private var foreclosureCharges: Double?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("LoanDetailView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(foreclosureCharges: Double?, loansArray: [Bill], delegate: LoanDetailViewDelegate? = nil) {
        
        self.delegate = delegate
        self.loansArray = loansArray
        self.foreclosureCharges = foreclosureCharges
        
        bgView.setShadow()
        bgView.setCornerRadius()
                
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = "Overdue Charges"
                
        selectLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        selectLabel.text = "Select following loans to be paid"
        selectLabel.leftTextInset = 15
        selectLabel.rightTextInset = 10
        selectLabel.topTextInset = 5
        selectLabel.bottomTextInset = 10
        
        for (index, model) in loansArray.enumerated() {
            let view = BillView()
            stackView.addArrangedSubview(view)
            view.setProperties(tag: index, leftText: "loan #\(model.loan_id ?? "")", rightText: (model.amount ?? "0").formatCurrency, delegate: self)
        }
        
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        amountLabel.text = "\(self.foreclosureCharges ?? 0.00)".formatCurrency

        setBillAmount()
        
        cardButtonClicked(cardButton)
    }
    
    func calculateLoanAmount() -> Double {
        var billAmount = 0.0
        
        for bill in self.loansArray {
            if bill.isSelected == true {
                billAmount += Double(bill.amount ?? "0")!
            }
        }
        
        return billAmount + (self.foreclosureCharges ?? 0)
    }
    
    private func setBillAmount() {
        let billAmount = calculateLoanAmount()
                
        self.delegate?.loanChangeAction(updatedAmount: billAmount, loanArray: self.loansArray)
    }
    
    @IBAction func cardButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        for view in stackView.subviews {
            view.isHidden = !sender.isSelected
        }
    }
}

extension LoanDetailView: BillViewDelegate {
    func checkboxAction(index: Int, isSelected: Bool) {
        self.loansArray[index].isSelected = isSelected
                
        setBillAmount()
    }
}
