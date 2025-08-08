//
//  BillView.swift
//  Stashfin
//
//  Created by Mac Mini on 15/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol BillViewDelegate {
    func checkboxAction(index: Int, isSelected: Bool)
}

class BillView: UIView {
    
    private var delegate: BillViewDelegate?
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    
    private var index: Int!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("BillView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(tag: Int, leftText: String, rightText: String, delegate: BillViewDelegate? = nil, showCheckbox: Bool? = true) {
        
        self.index = tag
        self.delegate = delegate
        
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        cardView.layer.borderWidth = 0.5
        
        checkBoxButton.isSelected = true
        checkBoxButton.isHidden = !(showCheckbox == true)
        
        dateLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        dateLabel.text = leftText
        
        amountLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        amountLabel.text = rightText
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        self.delegate?.checkboxAction(index: self.index, isSelected: checkBoxButton.isSelected)
    }
}
