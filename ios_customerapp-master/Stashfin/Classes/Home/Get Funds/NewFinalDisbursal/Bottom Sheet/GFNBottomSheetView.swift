//
//  GFNBottomSheetView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 18/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

class GFNBottomSheetView: UIView {
    
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var popUpView: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var titleLbl: UILabel!
    
    private var data: GFNFinalDisbursalModel?
    private var arrayModel: [CustomCellsBreakupModel] = []
    private var webPopupView: WebPagePopup!
    private var vcInstance: GFNFinalDisbursalVC?
    
    func setProperties(data: GFNFinalDisbursalModel, vcInstance: GFNFinalDisbursalVC? = nil) {
        self.data = data
        self.vcInstance = vcInstance
        titleLbl.text = "Total Payable Amount - \("\(getTotalPayableAmt())".formatCurrency)"
        titleLbl.font = CustomFont.shared().GETFONT_MEDIUM(17)
        
        setCells()
        addToSubView()
        setDeclarationView()
    }
    
    private func setCells() {
        guard let data = data else { return }
        
        arrayModel.append(CustomCellsBreakupModel(leadingText: data.loan_amount_l ?? "", trailingText: "\(data.requested_amount ?? 0)".formatCurrency))
        
        if GFNStoredData.shared().customerFlag != .FIP {
            arrayModel.append(CustomCellsBreakupModel(leadingText: data.first_emi_amt_l ?? "", trailingText: "\(getFirstEmiAmt())".formatCurrency, typeOfSubview: .FirstEMI))
            
            arrayModel.append(CustomCellsBreakupModel(leadingText: data.subsequent_emi_l ?? "", trailingText: "\(data.emi_amount ?? 0)".formatCurrency))
        }
        
        arrayModel.append(CustomCellsBreakupModel(leadingText: data.effective_roi_l ?? "", trailingText: "\("\(data.effective_roi ?? 0)".formatAmountDouble)%"))
        
        arrayModel.append(CustomCellsBreakupModel(leadingText: data.effective_annual_roi_l ?? "", trailingText: "\("\(data.effective_annual_roi ?? 0)".formatAmountDouble)%"))
        
        arrayModel.append(CustomCellsBreakupModel(leadingText: data.total_interest_pay_l ?? "", trailingText: "\(data.total_interest_pay ?? 0)".formatCurrency))
    }
    
    private func addToSubView() {
        for model in arrayModel {
            let obj = CustomGFNCellView()
            obj.setProperties(leadingText: model.leadingText, trailingText: model.trailingText, typeOfSubview: model.typeOfSubview, typeOfBox: .Other, data: data, delegate: model.delegate, font: model.font, showSeperator: model.showSeperator, cellBackgroundColor: model.cellBackgroundColor)
            mainStackView.addArrangedSubview(obj)
        }
    }
    
    private func setDeclarationView() {
        let font = CustomFont.shared().GETFONT_REGULAR(13)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Please refer to ",
                                                       attributes: [.font: font]))
        
        if let link = data?.financing_documents, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Financing Documents",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " for details of applicable interest and charges.", attributes: [.font: font]))
        
        declarationTextView.linkTextAttributes = [.foregroundColor: Color.LIGHT_BLUE]
        declarationTextView.setProperties(attributedText: fullAttributedString)
        declarationTextView.delegate = self
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popUpView.layer.masksToBounds = true
        popUpView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func showPopup() {
        
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction func crossBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func bgBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
}

extension GFNBottomSheetView {
    //calculations
    
    private func getTotalPayableAmt() -> Double {//Calculate locally (7)
        var netPayable = data?.net_amount_payable ?? 0
        
        if GFNStoredData.shared().customerFlag == .FCP {
            if GFNStoredData.shared().isCheckedPCR {
                netPayable += getCreditReportFees()
            }
            
            if GFNStoredData.shared().isCheckedCreditShield {
                netPayable += getCreditShieldFees()
            }
        } else if GFNStoredData.shared().customerFlag == .NON_FCP {
            if GFNStoredData.shared().isCheckedPCR {
                netPayable += getCreditReportFees()
            }
        }
        return netPayable
    }
    
    private func getFirstEmiAmt() -> Double { //Calculate locally (8)
        var emiAmt = data?.emi_amount ?? 0
        
        if GFNStoredData.shared().customerFlag == .FCP {
            var processingPlusEMi = emiAmt + (data?.processing_fee_plus_gst ?? 0)
            
            if GFNStoredData.shared().isCheckedPCR {
                processingPlusEMi += getCreditReportFees()
            }
            
            if GFNStoredData.shared().isCheckedCreditShield {
                processingPlusEMi += getCreditShieldFees()
            }
            return processingPlusEMi
            
        } else if GFNStoredData.shared().customerFlag == .NON_FCP {
            if GFNStoredData.shared().isCheckedPCR {
                emiAmt += getCreditReportFees()
            }
            return emiAmt
        }
        return emiAmt
    }
    
    private func getCreditShieldFees() -> Double {
        if let fee = data?.max_amount {
            return fee
        }
        return 0
    }
    
    private func getCreditReportFees() -> Double {
        if let fee = data?.credit_report_fees {
            return fee
        }
        return 0
    }
}

extension GFNBottomSheetView: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                if let instance = vcInstance {
                    self.webPopupView.setLayout(width: instance.view.frame.size.width, height: instance.view.frame.size.height)
                    CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
                }
            }
            
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
        return false
    }
}
