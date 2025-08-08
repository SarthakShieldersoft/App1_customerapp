//
//  LoadCardSuccessVC.swift
//  Stashfin
//
//  Created by Mac on 14/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class LoadCardSuccessVC: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var billTitleLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var interestLabel: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!

    private var response: [String: Any]!
    private var isBillingCustomer = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
        
        //Delete All Transaction related data from local if customer is pulling loc from loc confirm page
        CoreDataOperations.shared().deleteAllTxnDetail()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_DONE_PAGE.rawValue
        CommonHandler.shared().showFloatingButton()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()
    }

    func setupView() {
        
         let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(17)
         let font = CustomFont.shared().GETFONT_REGULAR(17)
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLabel.text = "You Have successfully loaded your Stashfin Card!"

        cardView.layer.cornerRadius = 5
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        
        billTitleLabel.font = boldFont
        
        amountLabel.font = boldFont
        amountLabel.textColor = Color.DARK_RED
        
        if isBillingCustomer {
            billTitleLabel.text = "Bill Amount"

            amountLabel.text = CommonUtils.shared().getValidatedString(string: response["requested_amount"]).formatCurrency
            
            setTextLabel(line1: "Bill Date", line2: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: response["bill_date"]))), lbl: dateLabel)
            
            setTextLabel(line1: "Rate of Interest", line2: "0%", lbl: interestLabel)
        }
        else {
            billTitleLabel.text = "Loan Amount"

            amountLabel.text = CommonUtils.shared().getValidatedString(string: response["requested_amount"]).formatCurrency

            setTextLabel(line1: "EMI Date", line2:  CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: response["emi_date"]))), lbl: dateLabel)
            setTextLabel(line1: "EMI Amount", line2: CommonUtils.shared().getValidatedString(string: response["emi_amount"]).formatCurrency, lbl: interestLabel)
        }
        
        descriptionLabel.font = font
        descriptionLabel.text = "This card opens a vast expanse of spending options at your disposal across online and offline channels including e-commerce websites, swipe machines, ATMs and wallets."
        
        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
    }
    
    func setData(response: [String: Any], isBillingCustomer: Bool) {
        self.response = response
        self.isBillingCustomer = isBillingCustomer
    }

    private func setTextLabel(line1: String, line2: String, lbl: UILabel) {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: line1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(line2)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        lbl.attributedText = fullAttributedString
    }
}

extension LoadCardSuccessVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC(refreshLOC: true)
        }
    }
}

