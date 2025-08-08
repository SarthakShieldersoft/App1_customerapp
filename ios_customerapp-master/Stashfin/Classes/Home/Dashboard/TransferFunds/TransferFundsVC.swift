//
//  TransferFundsVC.swift
//  Stashfin
//
//  Created by Mac New on 05/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class TransferFundsVC: UIViewController {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var iconLabel: UILabel!
    @IBOutlet weak var amountView: CustomTextFieldView!
    @IBOutlet weak var remarkView: CustomTextFieldView!
    @IBOutlet weak var fromLabel: UILabel!
    @IBOutlet weak var cardLeftLabel: UILabel!
    @IBOutlet weak var cardRightLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!

    private var textPopupView: CustomPopupView!

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1:"Fund Transfer", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false)
            header.applyDarkRedTheme()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        self.view.backgroundColor = .white

        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Jess Kumar",
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17),
                                                                    .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\nName: Jessica Kumar",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                   .foregroundColor: UIColor.black]))

        nameLabel.attributedText = fullAttributedString
            
        iconLabel.layer.cornerRadius = iconLabel.frame.width/2
        iconLabel.layer.masksToBounds = true
        iconLabel.backgroundColor = StoredData.shared().getRandomColor(index: 0)
        iconLabel.font = CustomFont.shared().GETFONT_BOLD(19)

        iconLabel.text = "J"
        
        amountView.setProperties(placeHolder: "Amount", type: .Amount)

        remarkView.setProperties(placeHolder: "Remark (Optional)")

        fromLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        fromLabel.text = "From"
        
        let cardNumber = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.cards?.physical?.card_no)
        let balance = CommonUtils.shared().getValidatedString(string: StoredData.shared().locDataModel?.remaining_loc).formatCurrency
        
        setCardLabel(line1: "Stashfin Card", line2: cardNumber, label: cardLeftLabel, alignment: .left)
        setCardLabel(line1: "Card Balance", line2: balance, label: cardRightLabel, alignment: .right)
        
        buttonView.setProperties(nextBtnTitle: "Transfer Funds", delegate: self)
    }
    
    private func setCardLabel(line1: String, line2: String, label: UILabel, alignment: NSTextAlignment) {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: line1,
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18),
                                                                    .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(line2)",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17),
                                                                   .foregroundColor: UIColor.gray]))

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 8
        paragraphStyle.alignment = alignment
        fullAttributedString.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, fullAttributedString.length))

        label.attributedText = fullAttributedString
    }
    
    func callFundTransferService() {
        
        self.showStatusPopup(status: "success")
        return
        
        let param: [String : Any] = ["mode"                     : "supplementary_fund_transfer",
                                     "amount"                   : amountView.getFieldValue(),
                                     "remarks"                  : remarkView.getFieldValue(),
                                     "applicant_customer_id"    : ""]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_SUP_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["transaction_status"] as? String {
                self.showStatusPopup(status: status.lowercased())
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showStatusPopup(status: String) {
        
        if self.textPopupView == nil
        {
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            
            if status.lowercased() == "success" {
                let msg = """
    <html>
        <head>
            <style>
                th, td {
                    padding: 5px;
                }
                th {
                    text-align: left;
                }
            </style>
        </head>
        <body>
            <center><p>
                Reference ID: 64566456456456</br></br>
                <b style="color:\(Color.DARK_RED_HEX);">Transaction Details<b></br>
                <table style=\"width:100%\">
                <tr>
                  <th>To</th>
                  <td>Jessica Kumar</td>
                </tr>
                <tr>
                    <th>Card Number</th>
                    <td>3535345435353</td>
                </tr>
                <tr>
                    <th>Amount</th>
                    <td>53534</td>
                </tr>
                <tr>
                    <th>From</th>
                  <td>Jessica Kumar</td>
                </tr>
                <tr>
                    <th>From Card</th>
                    <td>3535345435353</td>
                </tr>
                <tr>
                    <th>Remarks</th>
                    <td>uyiuwi weurio</td>
                </tr>
                <tr>
                    <th>Date</th>
                    <td>16-Oct-2019</td>
                </tr>
                </table>
            </p></center></body></html>
"""
                
                self.textPopupView.setProperties(title: "Transaction Successful", message: msg, delegate: self, showHeaderImage: true, headerImage: "thankyou_round", showNextButton: true, nextButtonTitle: "Done")
            }
            else if status.lowercased() == "failed" {
                self.textPopupView.setProperties(title: "Transaction Failed", message: "", showHeaderImage: true, headerImage: "alert", showNextButton: true, nextButtonTitle: "Try Again")
            }
            else {
                let msg = "<html><body><center><p>We are processing your transaction, you will be notified once the funds will be transferred.</p></center></body></html>"
                
                self.textPopupView.setProperties(title: "Processing...", message: msg, delegate: self, showHeaderImage: true, headerImage: "payment_processing", showNextButton: true, nextButtonTitle: "Done")
            }
            
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
}

extension TransferFundsVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let popup: FTConfirmPopup = .fromNib()
        popup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        popup.setProperties()
        self.view.addSubview(popup)
        
        popup.showPopup()
    }
}

extension TransferFundsVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        
        //if (transaction_status is not failed) then redirect on home page with calling locDetails api, so that if there will be any fund deduction then this will show on calling locDetails api.
        
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC(refreshLOC: true)
        }
    }
}
