//
//  BillDetailView.swift
//  Stashfin
//
//  Created by Mac on 13/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol BillDetailViewDelegate {
    func billChangeAction(updatedAmount: Double, billArray: [Bill])
}

class BillDetailView: UIView {
    
    private var delegate: BillDetailViewDelegate?
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var selectLabel: EdgeInsetLabel!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var cardButton: UIButton!
    
    private var billArray = [Bill]()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("BillDetailView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(billDate: String, billsArray: [Bill], delegate: BillDetailViewDelegate? = nil) {
        
        self.delegate = delegate
        self.billArray = billsArray
        
        bgView.setShadow()
        bgView.setCornerRadius()
        
        cardButton.isSelected = true
        checkBoxButton.isSelected = true
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = "Bill Amount"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.textColor = Color.DARK_RED
        descriptionLabel.text = "Bill Date: \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: billDate))"
        
        selectLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        selectLabel.text = "Select following bills to be paid at 0% interest"
        selectLabel.leftTextInset = 10
        selectLabel.rightTextInset = 10
        selectLabel.topTextInset = 10
        selectLabel.bottomTextInset = 10
        
        for (index, model) in billsArray.enumerated() {
            let view = BillView()
            stackView.addArrangedSubview(view)
            view.setProperties(tag: index, leftText: CommonUtils.shared().getValidatedString(string: model.title), rightText: (model.amount ?? "0").formatCurrency, delegate: self, showCheckbox: model.showCheckbox)
        }
        
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        setBillAmount()
        
        cardButtonClicked(cardButton)
    }
    
    func calculateBillAmount() -> Double {
        var billAmount = 0.0
        
        for bill in self.billArray {
            if bill.isSelected == true {
                billAmount += Double(bill.amount ?? "0")!
            }
        }
        
        return billAmount
    }
    
    private func setBillAmount() {
        let billAmount = calculateBillAmount()
        
        amountLabel.text = "\(billAmount)".formatCurrency
        
        self.delegate?.billChangeAction(updatedAmount: billAmount, billArray: self.billArray)
    }
    
    @IBAction func cardButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        for view in stackView.subviews {
            view.isHidden = !sender.isSelected
        }
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        
        self.billArray = self.billArray.map({(item) -> Bill in
            if item.showCheckbox == true {
                item.isSelected = checkBoxButton.isSelected
            }
            return item
        })
        
        for view in stackView.subviews {
            if view.isKind(of: BillView.self), let billView = view as? BillView {
                if !checkBoxButton.isHidden {
                    billView.checkBoxButton.isSelected = checkBoxButton.isSelected
                }
            }
        }
        
        setBillAmount()
    }
}

extension BillDetailView: BillViewDelegate {
    func checkboxAction(index: Int, isSelected: Bool) {
        self.billArray[index].isSelected = isSelected
        
        checkBoxButton.isSelected = (self.billArray.filter { ($0.isSelected == true) }.count == self.billArray.count)
        
        setBillAmount()
    }
}
