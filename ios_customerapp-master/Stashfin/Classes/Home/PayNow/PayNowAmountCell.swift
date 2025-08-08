//
//  PayNowAmountCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 17/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowAmountCellDelegate {
    func onPressInfoBtn(tag: Int)
}
class PayNowAmountCell: UIView {
    
    @IBOutlet weak var infoBtnWidthConstraint: NSLayoutConstraint!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var separatorLbl: UILabel!
    @IBOutlet weak var trailingLbl: UILabel!
    @IBOutlet weak var leadingLbl: UILabel!
    
    private var delegate: PayNowAmountCellDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PayNowAmountCell", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(leadingtext: String, trailingText: String, showSeparator: Bool = true, leadingtTextColor: UIColor = .black, trailingTextColor: UIColor = .darkGray, showInfoBtn: Bool = false, infoBtnTag: Int = 9999, delegate: PayNowAmountCellDelegate? = nil) {
        
        leadingLbl.text = leadingtext
        leadingLbl.textColor = leadingtTextColor
        leadingLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        
        trailingLbl.text = trailingText
        trailingLbl.textColor = trailingTextColor
        trailingLbl.font = CustomFont.shared().GETFONT_BOLD(15)
        
        separatorLbl.isHidden = !showSeparator
        
        self.tag = infoBtnTag
        infoBtnWidthConstraint.constant = showInfoBtn ? 20 : 0
        self.delegate = delegate
    }
    func showSeparator(show: Bool) {
        separatorLbl.isHidden = !show
    }
    @IBAction func infoBtnAction(_ sender: Any) {
        delegate?.onPressInfoBtn(tag: tag)
    }
}
