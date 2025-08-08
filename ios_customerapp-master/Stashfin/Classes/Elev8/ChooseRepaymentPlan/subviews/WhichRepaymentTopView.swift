//
//  WhichRepaymentTopView.swift
//  Stashfin
//
//  Created by Mac on 07/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class WhichRepaymentTopView: UIView {

    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var leftRedView: UIView!

    private var textPopupView: CustomPopupView!
    private var levelInfo: Elv8ModelClasses.Elv8HomeModel.PlansDetails.LevelInfo!
    private var model: Elv8ModelClasses.SliderModel!

    private struct ContentModel {
        let msg: String
        let bottomText: String
    }
    
    func setupView(levelInfo: Elv8ModelClasses.Elv8HomeModel.PlansDetails.LevelInfo?, model: Elv8ModelClasses.SliderModel) {
        
        self.levelInfo = levelInfo
        self.model = model

        bgView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(13)
        titleLabel.text = "Which Repayment Plan should you choose?"

        leftRedView.backgroundColor = Color.DARK_RED
    }
    
    @IBAction func buttonAction(_ sender: Any) {
        showPopup()
    }
    
    private func getStageName() -> String {
        return CommonUtils.shared().getValidatedString(string: self.levelInfo.level_name)
    }
    
    private func getContent() -> ContentModel {
        if let model = model {
            if model.steps == 0 {
                //Means 1 EMI only
                
                var cashback = 0
                
                if let amount = self.levelInfo?.cashback_offer_amount, let totalAmount = Int(amount), totalAmount > 0 {
                    cashback = totalAmount
                }
                
                let msg = "<html><body><center><p>Don't miss out on our exclusive offer!</p><h4>Get \(cashback) Stashcash instantly on timely repayment.</h4><h4 style=\"color:grey\">------Limited period offer! Hurry!------</h4><p>\(getStageName()) Category Loan can be repaid only in single installment</p></center></body></html>"
                
                let bottomText = "\n*Timely repayment means payment should be done on or before the Due Date.\n"
                
                return ContentModel(msg: msg, bottomText: bottomText)
            }
            else {
                let bulletIcon = UIImage(named: "bullet")
                let triangleIcon = UIImage(named: "right_arrow")
                let base64String1 = bulletIcon?.base64() ?? ""
                let base64String2 = triangleIcon?.base64() ?? ""
                
                var emiList = ""
                
                for i in 1...model.maxValue {
                    let emi = "EMI" + (i == 1 ? "" : "s")
                    emiList.append("<li style=\"margin-bottom:5px;\"><img width=12 height=12 src='\(base64String1)'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\(i) \(emi)</li>")
                }
                
                let msg = """
<html>
    <body>
        <h3>Stashfin Elev8 helps to repay your loan easily!</h3>
        <p>
            <img width=10 height=10 src='\(base64String2)'> \(getStageName()) Category Loan can be repaid in simple EMIs as below:
            <ul style=\"list-style-type:none\">
                \(emiList)
            </ul>
            <br>
            <img width=10 height=10 src='\(base64String2)'> If a longer tenure is what you need, you can pay in multiple EMIs
            <br><br>
            <img width=10 height=10 src='\(base64String2)'> If a minimum interest is what you need, you can pay in single installment
        </p>
    </body>
</html>
"""
                
                return ContentModel(msg: msg, bottomText: "")
            }
        }
        
        return ContentModel(msg: "", bottomText: "")
    }
    
    func showPopup() {
        if self.textPopupView == nil
        {
            if let topVC = CommonHandler.shared().homeNavController.topViewController {
                            
                let contentModel = getContent()

                self.textPopupView = .fromNib()
                self.textPopupView.setLayout(width: topVC.view.frame.size.width, height: topVC.view.frame.size.height)
                self.textPopupView.setProperties(title: "", message: contentModel.msg, bottomText: contentModel.bottomText, showHeaderImage: true, headerImage: "loan_mobile", showNextButton: true, nextButtonTitle: "Continue")
                topVC.view.addSubview(self.textPopupView)
            }
        }
        
        self.textPopupView.showPopup()
    }
}

