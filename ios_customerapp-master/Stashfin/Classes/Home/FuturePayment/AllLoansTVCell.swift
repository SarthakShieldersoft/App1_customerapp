//
//  AllLoansTVCell.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol AllLoansTVCellDelegate {
    func reloadTable()
    func sendEmailAction(loanID: String?)
    func downloadAction(loanID: String?)
    func sendNOCEmailAction(loanID: String?)
    func downloadNOCAction(loanID: String?)
}

class AllLoansTVCell: UITableViewCell {
    
    @IBOutlet weak var billDateLabel: UILabel!
    @IBOutlet weak var billAmountLabel: UILabel!
    @IBOutlet weak var bgView: UIView!
    
    @IBOutlet weak var nocView: UIView!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var loanAmountTitleLabel: UILabel!
    @IBOutlet weak var loanAmountLabel: UILabel!
    
    @IBOutlet weak var startDateTitleLabel: UILabel!
    @IBOutlet weak var startDateLabel: UILabel!
    
    @IBOutlet weak var closeDateTitleLabel: UILabel!
    @IBOutlet weak var closeDateLabel: UILabel!
    @IBOutlet weak var detailView: UIStackView!
    
    @IBOutlet weak var sendNOCOnMailBtn: UIButton!
    @IBOutlet weak var nocDownloadBtn: UIButton!
    @IBOutlet weak var sendOnMailBtn: UIButton!
    @IBOutlet weak var agreementDownloadBtn: UIButton!
    private var delegate: AllLoansTVCellDelegate?
    private var cellIndex: Int!
    private var show_loan_agreements = false
    private var show_noc_agreement = false
    private var loanID: String?
    
    func setProperties(data: FuturePaymentModel.Loan, delegate: AllLoansTVCellDelegate, cellIndex: Int) {
        
        self.delegate = delegate
        self.cellIndex = cellIndex
        self.show_loan_agreements = data.show_loan_agreements ?? false
        self.show_noc_agreement = data.noc_available ?? false
        self.loanID = data.id
        
        bgView.setCornerRadius()
        detailView.layer.masksToBounds = true
        
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        let font =  CustomFont.shared().GETFONT_REGULAR(16)
        
        let attributedString = NSMutableAttributedString()
        attributedString.append(NSAttributedString(string: "LOAN ID",
                                                   attributes: [ .font: boldFont]))
        
        if let id = self.loanID {
            attributedString.append(NSAttributedString(string: "\n\(id)",
                                                       attributes:[.font: font]))
        }
        
        billDateLabel.attributedText = attributedString
        
        let amountAttributedString = NSMutableAttributedString()
        
        amountAttributedString.append(NSAttributedString(string: "LOAN AMOUNT",
                                                         attributes: [.font: boldFont]))
        
        if let amount = data.approved_amount {
            amountAttributedString.append(NSAttributedString(string: "\n\("\(amount)".formatCurrency)",
                                                             attributes:[.font: font]))
        }
        
        billAmountLabel.attributedText = amountAttributedString
        
        loanAmountTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        loanAmountTitleLabel.text = "EMI Amount"
        loanAmountTitleLabel.textColor = .black
        
        startDateTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        startDateTitleLabel.text = "Start Date"
        startDateTitleLabel.textColor = .black
        
        closeDateTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        closeDateTitleLabel.text = "Close Date"
        closeDateTitleLabel.textColor = .black
        
        loanAmountLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        loanAmountLabel.text = "\(data.emi_amount ?? 0)".formatCurrency
        
        startDateLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        startDateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data.emi_start_date)
        
        closeDateLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        closeDateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data.emi_end_date)
        sendOnMailBtn.setTitle("Send on Email", for: .normal)
        sendOnMailBtn.setTitleColor(Color.DARK_RED, for: .normal)
        sendOnMailBtn.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(15))
        
        agreementDownloadBtn.setTitle("Download Loan Agreement", for: .normal)
        agreementDownloadBtn.setTitleColor(Color.DARK_RED, for: .normal)
        agreementDownloadBtn.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(15))
        
        sendNOCOnMailBtn.setTitle("Send NOC on Email", for: .normal)
        sendNOCOnMailBtn.setTitleColor(Color.DARK_RED, for: .normal)
        sendNOCOnMailBtn.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(15))
        
        nocDownloadBtn.setTitle("Download NOC", for: .normal)
        nocDownloadBtn.setTitleColor(Color.DARK_RED, for: .normal)
        nocDownloadBtn.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(15))
    }
    
    public func hideView(isHide: Bool){
        detailView.isHidden = isHide
        bottomView.isHidden = isHide || !self.show_loan_agreements
        nocView.isHidden = isHide || !self.show_noc_agreement
    }
    
    @IBAction func onClickNOCDownload(_ sender: Any) {
        delegate?.downloadNOCAction(loanID: self.loanID)
    }
    
    @IBAction func onClickSendNOConEmail(_ sender: Any) {
        delegate?.sendNOCEmailAction(loanID: self.loanID)
    }
    
    @IBAction func onClickDownloadAgreement(_ sender: Any) {
        delegate?.downloadAction(loanID: self.loanID)
    }
    
    @IBAction func onClickSendEmail(_ sender: Any) {
        delegate?.sendEmailAction(loanID: self.loanID)
    }
    
    @IBAction func showDetailsButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        hideView(isHide: !sender.isSelected)
        
        self.updateConstraintsIfNeeded()
        
        delegate?.reloadTable()
    }
}
