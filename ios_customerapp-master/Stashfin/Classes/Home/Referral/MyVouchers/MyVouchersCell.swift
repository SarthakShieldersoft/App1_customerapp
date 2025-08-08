//
//  MyVouchersCell.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class KeyValueView: UIView {
    @IBOutlet weak var leftLabel: UILabel!
    @IBOutlet weak var rightLabel: UILabel!
    
    func setProperties(leftText: String, rightText: String?, bgColor: UIColor) {
        self.backgroundColor = bgColor
        
        leftLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        rightLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        
        leftLabel.text = leftText
        rightLabel.text = rightText
    }
}

protocol MyVoucherCellDelegate {
    func reloadTable()
}

class MyVouchersCell: UITableViewCell {
    
    @IBOutlet weak var imageBanner: UIImageView!
    @IBOutlet weak var bgView: UIView!
    
    @IBOutlet fileprivate weak var track1View: KeyValueView!
    @IBOutlet fileprivate weak var track2View: KeyValueView!
    @IBOutlet fileprivate weak var track3View: KeyValueView!
    @IBOutlet fileprivate weak var track4View: KeyValueView!
    @IBOutlet fileprivate weak var track5View: KeyValueView!
    
    private var delegate: MyVoucherCellDelegate?

    
    func setProperties(model: MyVouchersVC.VoucherModel, delegate: MyVoucherCellDelegate?) {
        
        self.delegate = delegate
        
        bgView.backgroundColor = .white
        bgView.setCornerRadius(radius: 15)
        imageBanner.setCornerRadius(radius: 15)

        if let url = model.image_path {
            imageBanner.sd_setImage(with: URL(string: url))
        }
        
        if let amount = model.amount {
            track1View.setProperties(leftText: "Voucher Amount", rightText: amount.formatCurrency, bgColor: Color.LIGHT_PINK)
        }
        else {
            track1View.setProperties(leftText: "Voucher Amount", rightText: getDisplayText(text: model.amount), bgColor: Color.LIGHT_PINK)
        }
        
        track2View.setProperties(leftText: "Voucher No.", rightText: getDisplayText(text: model.number), bgColor: .white)
        track3View.setProperties(leftText: "PIN", rightText: getDisplayText(text: model.pin_number), bgColor: Color.LIGHT_PINK)
        track4View.setProperties(leftText: "Reference Id", rightText: getDisplayText(text: model.reference_id), bgColor: .white)
        track5View.setProperties(leftText: "Expiry Date", rightText: getDisplayText(text: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.expiry_date, outputFormat: "dd MMM yyyy")), bgColor: Color.LIGHT_PINK)
    }
    
    func getDisplayText(text: String?) -> String {
        if let text = text, !text.isEmpty {
            return text
        }
        
        return "- NA -"
    }
    
    @IBAction func switchButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected

        track1View.isHidden = !sender.isSelected
        track2View.isHidden = !sender.isSelected
        track3View.isHidden = !sender.isSelected
        track4View.isHidden = !sender.isSelected
        track5View.isHidden = !sender.isSelected

        self.updateConstraintsIfNeeded()
        
        delegate?.reloadTable()
    }
}
