//
//  CardDeliveryAddressPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 29/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol CardDeliveryAddressPopUpDelegate{
    func didTapOnCrossButton(tag:Int)
    func didTapOnDoneButton(tag:Int)
    func didTapOnSelectDifferentAddress(tag : Int)
    func callCardAddresspopup()
}

class CardDeliveryAddressPopUp: UIView {

    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titlelbl: UILabel!
    @IBOutlet weak var addressLbl: UILabel!
    @IBOutlet weak var addressStaticLbl: UILabel!
    @IBOutlet weak var subTitleLbl: UILabel!
    @IBOutlet weak var nxtButton : NextButtonView!
    @IBOutlet weak var selectDifferentAddress : UIButton!

    var delegate : CardDeliveryAddressPopUpDelegate?
    let vModel = CardDeliveryAddressVM()
    
    override func layoutSubviews() {
        super.layoutSubviews()
        popupView.round(corners: [.topLeft , .topRight], cornerRadius: 30)
        popupView.setShadow(radius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : CardDeliveryAddressPopUpDelegate?) {
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        StoredData.shared().showCardAddressPopUp = false
        titlelbl.font = vModel.getFontBold()
        titlelbl.text = vModel.getTitleText()
        subTitleLbl.text = vModel.getSubTitleText()
        subTitleLbl.font = vModel.getFontRegular()
        addressStaticLbl.font = vModel.getFontMedium()
        addressStaticLbl.text = vModel.getAddressStaticText()
        addressStaticLbl.textColor = vModel.getTextColorGray()
        addressLbl.textColor = vModel.getTextColorGray()
        addressLbl.font = vModel.getFontMedium()
        addressLbl.text = StoredData.shared().locDataModel?.card_address
        nxtButton.setProperties(nextBtnTitle: vModel.getNxtButtontext(), delegate: self)
        selectDifferentAddress.setTitle(vModel.getButtonText(), for: .normal)
        selectDifferentAddress.setUnderline()
        layoutIfNeeded()
        addressLbl.addDashedBorder()
        delegate?.callCardAddresspopup()
    }
    
    func showPopup() {
        self.alpha = 1
        popupView.alpha = 0
    }
    
    
    @IBAction private func didTapOnChangeAddress(sender : UIButton){
        delegate?.didTapOnSelectDifferentAddress(tag: sender.tag)
    }

    @IBAction private func BgButtonAction(sender : UIButton){
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
    
}

extension CardDeliveryAddressPopUp : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnDoneButton(tag: tag)
    }
    
}
