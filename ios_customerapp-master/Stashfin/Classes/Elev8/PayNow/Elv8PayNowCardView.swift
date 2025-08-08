//
//  Elv8PayNowCardView.swift
//  Stashfin
//
//  Created by Mac on 15/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol Elv8PayNowCardViewDelegate {
    func amountDueInfoAction()
    func totalPayableAmountInfoAction()
}

class Elv8PayNowCardView: UIView {

    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var payableAmtLbl: UILabel!
    @IBOutlet weak var totalTenureLbl: UILabel!
    @IBOutlet weak var tenure: UILabel!
    @IBOutlet weak var payableAmt: UILabel!
    @IBOutlet weak var emiDateView: UIView!
    @IBOutlet weak var emiDateLbl: EdgeInsetLabel!
    @IBOutlet weak var dateLbl: EdgeInsetLabel!
    @IBOutlet weak var amount: UILabel!
    @IBOutlet weak var amountLbl: UILabel!
    @IBOutlet weak var overdueDisclamer: UILabel!
    @IBOutlet weak var topImg: UIImageView!

    private var delegate: Elv8PayNowCardViewDelegate?
    
    struct DataModel {
        let amountText: String
        let amountLblText: String
        let emiDateLblText: String
        let payableAmtLblText: String
        let totalTenureLblText: String
        let overdueDisclamerText: String
        let dateLblText: String
        let payableAmtText: String
        let tenureText: String
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("Elv8PayNowCardView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(delegate: Elv8PayNowCardViewDelegate, model: DataModel) {
        self.delegate = delegate
        
        amountLbl.text = model.amountLblText
        emiDateLbl.text = model.emiDateLblText
        payableAmtLbl.text = model.payableAmtLblText
        totalTenureLbl.text = model.totalTenureLblText
        overdueDisclamer.text = model.overdueDisclamerText
        amount.text = model.amountText
        dateLbl.text = model.dateLblText
        payableAmt.text = model.payableAmtText
        tenure.text = model.tenureText
        
        amountLbl.textColor = .white
        amount.textColor = .white
        emiDateLbl.textColor = Color.DARK_RED
        dateLbl.textColor = .white
        payableAmt.textColor = .white
        payableAmtLbl.textColor = .white
        tenure.textColor = .white
        totalTenureLbl.textColor = .white
        totalTenureLbl.textColor = .white
        overdueDisclamer.textColor = .white
        
        amountLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        amount.font = CustomFont.shared().GETFONT_SEMI_BOLD(25)
        topImg.setCornerRadius(radius: 10)
        emiDateLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        dateLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        payableAmt.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        payableAmtLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        tenure.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        totalTenureLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        overdueDisclamer.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        emiDateView.addViewBorder(borderColor: UIColor.white.cgColor, borderWith: 1, borderCornerRadius: 5)
    }
    
    @IBAction func amountDueInfoButtonAction(_ sender: UIButton) {
        self.delegate?.amountDueInfoAction()
    }
    
    @IBAction func totalPayableAmountInfoButtonAction(_ sender: UIButton) {
        self.delegate?.totalPayableAmountInfoAction()
    }
        
    func showInfoButtonPopup(list: [KeyValueModel], title: String) {
        if let topVC = CommonHandler.shared().homeNavController.topViewController {
            let infoPopupView: FeeDetailsPopupView = .fromNib()
            infoPopupView.setProperties(width: topVC.view.frame.size.width, height: topVC.view.frame.size.height, title: title, arrList: list)
            topVC.view.addSubview(infoPopupView)
            infoPopupView.showPopup()
        }
    }
}
