//
//  CustomGFNCellView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

enum SubViewBreakupType {
    case None
    case Add_On
    case PCR
    case Credit_Shield
    case Other_Charges
    
    case EMI_Amount
    case Disbursed_Amount_FCP
    case FirstEMI
}

protocol CustomGFNCellViewDelegate  {
    func trailingBtnAction(type: SubViewBreakupType)
    func pcrIsSelected(isSelected: Bool)
    func creditShieldIsSelected(isSelected: Bool)
}

class CustomGFNCellView: UIView {
    
    @IBOutlet weak var verticalStackView: UIStackView!
    @IBOutlet weak var trailingBtnView: UIView!
    @IBOutlet weak var checkBoxView: UIView!
    @IBOutlet weak var trailingLbl: UILabel!
    @IBOutlet weak var separatorLbl: UILabel!
    @IBOutlet weak var checkBoxbtn: UIButton!
    @IBOutlet weak var trailingLblBtn: UIButton!
    @IBOutlet weak var leadingLbl: UILabel!
    @IBOutlet var containerVw: UIView!
    
    private var otherChargesArrayObj: [CustomGFNCellView] = []
    private var addOnsArrayObj: [CustomGFNCellView] = []
    private var data: GFNFinalDisbursalModel?
    private var typeOfSubview: SubViewBreakupType = .None
    
    private var typeOfBox: GFNBoxType?
    private var delegate: CustomGFNCellViewDelegate?
    private var pcrView: CustomGFNCellView?
    @IBOutlet weak var separatorLblTopConstraint: NSLayoutConstraint!
    private var creditShieldView: CustomGFNCellView?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomGFNCellView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(leadingText: String, trailingText: String, typeOfSubview: SubViewBreakupType, typeOfBox: GFNBoxType, data: GFNFinalDisbursalModel?, delegate: CustomGFNCellViewDelegate?, font: UIFont, showSeperator: Bool, cellBackgroundColor: UIColor, removeBottomConstraint: Bool = false) {
        self.data = data
        self.delegate = delegate
        self.typeOfSubview = typeOfSubview
        self.typeOfBox = typeOfBox
        
        verticalStackView.setCornerRadius(radius: 10)
        
        leadingLbl.text = leadingText
        leadingLbl.font = font
        
        trailingLbl.text = trailingText
        trailingLbl.font = font
        
        separatorLbl.isHidden = !showSeperator
        separatorLblTopConstraint.constant = removeBottomConstraint ? 0 : 10
        
        containerVw.backgroundColor = cellBackgroundColor
        
        trailingBtnView.isHidden = true
        checkBoxView.isHidden = true

        if typeOfSubview == .Other_Charges {
            trailingBtnView.isHidden = false
            trailingLblBtn.setImage(UIImage(named: "gfdownarrow"), for: .normal)
            trailingLblBtn.setImage(UIImage(named: "gfuparrow"), for: .selected)
            
            addToSubview(array: getOtherCharges())
            hideOrShowSubviews(hide: true)
        }
        else if typeOfSubview == .Add_On {
            trailingBtnView.isHidden = false
            trailingLblBtn.setImage(UIImage(named: "gfdownarrow"), for: .normal)
            trailingLblBtn.setImage(UIImage(named: "gfuparrow"), for: .selected)
            
            addToSubview(array: getAddOns())
            hideOrShowSubviews(hide: true)
        }
        else if typeOfSubview == .Disbursed_Amount_FCP, GFNStoredData.shared().customerFlag != .FIP {
            trailingBtnView.isHidden = false
            trailingLblBtn.setImage(UIImage(named: "gfinfo"), for: .normal)
        }
        else if typeOfSubview == .EMI_Amount {
            trailingBtnView.isHidden = false
            trailingLblBtn.setImage(UIImage(named: "gfinfo"), for: .normal)
        }
        else if typeOfSubview == .Credit_Shield || typeOfSubview == .PCR {
            trailingBtnView.isHidden = false
            trailingLblBtn.setImage(UIImage(named: "gfinfo"), for: .normal)
            
            checkBoxView.isHidden = false
            checkBoxbtn.setCheckboxProperties()
        }
        else if typeOfSubview == .FirstEMI && !getFirstEMIText().isEmpty {
            setFirstEMIBottomSheetView(text: getFirstEMIText())
        }
    }
    
    func refreshValues(leadingText: String, trailingText: String) {
        leadingLbl.text = leadingText
        trailingLbl.text = trailingText
    }
    
    private func getOtherCharges() -> [CustomCellsBreakupModel] {
        guard let data = data else { return [] }
        
        var otherChargesArray: [CustomCellsBreakupModel] = []
        
        if !GFNStoredData.shared().elev_loc_enable {
            otherChargesArray.append(CustomCellsBreakupModel(leadingText: data.trans_fee_plus_gst_l ?? "", trailingText: "\(data.trans_fee_plus_gst ?? 0)".formatCurrency, showSeperator: false, cellBackgroundColor: Color.LIGHTER_GREEN_TINT))
        }
        
        otherChargesArray.append(CustomCellsBreakupModel(leadingText: data.processing_fee_plus_gst_l ?? "", trailingText: "\(data.processing_fee_plus_gst ?? 0)".formatCurrency, showSeperator: false, cellBackgroundColor: Color.LIGHTER_GREEN_TINT))
        
        otherChargesArray.append(CustomCellsBreakupModel(leadingText: data.upfront_interest_l ?? "", trailingText: "\(data.upfront_interest ?? 0)".formatCurrency, showSeperator: false, cellBackgroundColor: Color.LIGHTER_GREEN_TINT))
        
        return otherChargesArray
    }
    
    private func getAddOns() -> [CustomCellsBreakupModel]{
        guard let data = data else { return []}
        
        var addOnsArray: [CustomCellsBreakupModel] = []
        
        if GFNStoredData.shared().showPCR {
            addOnsArray.append(CustomCellsBreakupModel(leadingText: data.credit_report_fees_l ?? "", trailingText: "\(data.credit_report_fees ?? 0)".formatCurrency, typeOfSubview: .PCR, delegate: delegate, showSeperator: false, cellBackgroundColor: Color.LIGHTER_GREEN_TINT))
        }
        if GFNStoredData.shared().showCreditShield && !(GFNStoredData.shared().customerFlag == .FCP && typeOfBox == .BillCard) {
            addOnsArray.append(CustomCellsBreakupModel(leadingText: data.insurance_l ?? "", trailingText: "\(data.max_amount ?? 0)".formatCurrency, typeOfSubview: .Credit_Shield, data: data, delegate: delegate, showSeperator: false, cellBackgroundColor: Color.LIGHTER_GREEN_TINT))
        }
        return addOnsArray
    }
    
    private func addToSubview(array: [CustomCellsBreakupModel]) {
        for (index, model) in array.enumerated() {
            let obj = CustomGFNCellView()

            obj.setProperties(leadingText: model.leadingText, trailingText: model.trailingText, typeOfSubview: model.typeOfSubview, typeOfBox: typeOfBox ?? .EMICard, data: data, delegate: model.delegate, font: model.font, showSeperator: model.showSeperator, cellBackgroundColor: model.cellBackgroundColor, removeBottomConstraint: (index != array.count - 1))
            
            verticalStackView.addArrangedSubview(obj)
            
            if typeOfSubview == .Other_Charges {
                otherChargesArrayObj.append(obj)
            }
            else if typeOfSubview == .Add_On {
                addOnsArrayObj.append(obj)
            }
            
            if model.typeOfSubview == .PCR {
                pcrView = obj
            }
            else if model.typeOfSubview == .Credit_Shield {
                creditShieldView = obj
            }
        }
    }
    
    private func refreshData(objModelArray: [CustomCellsBreakupModel]) {
        for index in 0..<objModelArray.count {
            let cardObj = typeOfSubview == .Other_Charges ? otherChargesArrayObj : addOnsArrayObj
            cardObj[index].refreshValues(leadingText: objModelArray[index].leadingText, trailingText: objModelArray[index].trailingText)
        }
    }
    
    func refreshAddOn(newData: GFNFinalDisbursalModel) {
        self.data = newData
        refreshData(objModelArray: getAddOns())
    }
    
    func refreshOtherCharges(newData: GFNFinalDisbursalModel) {
        self.data = newData
        refreshData(objModelArray: getOtherCharges())
    }
    
    private func setFirstEMIBottomSheetView(text: String) {
        let firstEMIView = UIView()
        firstEMIView.backgroundColor = Color.GREY_BACKGROUND
        firstEMIView.setCornerRadius(radius: 10)
        
        let label = UILabel()
        label.font = CustomFont.shared().GETFONT_REGULAR(13)
        label.text = text
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        firstEMIView.addSubview(label)
        
        firstEMIView.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints =  false
        
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: firstEMIView.leadingAnchor, constant: 15),
            label.topAnchor.constraint(equalTo: firstEMIView.topAnchor, constant: 5),
            label.bottomAnchor.constraint(equalTo: firstEMIView.bottomAnchor, constant: -5),
            label.trailingAnchor.constraint(equalTo: firstEMIView.trailingAnchor, constant: -15)
        ])
        
        verticalStackView.addArrangedSubview(firstEMIView)
    }
    
    private func getFirstEMIText() -> String {
        if GFNStoredData.shared().customerFlag != .FIP {
            if GFNStoredData.shared().customerFlag == .FCP {
                if GFNStoredData.shared().isCheckedPCR && GFNStoredData.shared().isCheckedCreditShield {
                    return "Platform Fee, Credit Report Fees and Loan Protection Plan will be part of First EMI"
                }
                else if GFNStoredData.shared().isCheckedCreditShield {
                    return "Platform Fee and Loan Protection Plan will be part of First EMI"
                }
                else if GFNStoredData.shared().isCheckedPCR {
                    return "Platform Fee and Credit Report Fees will be part of First EMI"
                }
                else {
                    return "Platform Fee will be part of First EMI"
                }
            }
            else {
                if GFNStoredData.shared().isCheckedPCR {
                    return "Credit Report Fees will be part of First EMI"
                }
                else {
                    return ""
                }
            }
        }
        return ""
    }
    
    private func hideOrShowSubviews(hide: Bool) {
        UIView.animate(withDuration: 0.2) { [weak self] in
            guard let subViewArray = self?.verticalStackView.subviews else {    return   }
            for subViews in subViewArray {
                subViews.isHidden = hide
            }
        }
    }
    
    func setCheckBox(isSelectedPCR: Bool, isSelectedCreditShield: Bool) {
        pcrView?.setCheckBoxBtn(isSelected: isSelectedPCR)
        creditShieldView?.setCheckBoxBtn(isSelected: isSelectedCreditShield)
    }
    
    func setCheckBoxBtn(isSelected: Bool) {
        checkBoxbtn.isSelected = isSelected
    }
    
    @IBAction func trailingBtnAction(_ sender: Any) {
        trailingLblBtn.isSelected = !trailingLblBtn.isSelected
        
        if typeOfSubview == .Add_On || typeOfSubview == .Other_Charges {
            hideOrShowSubviews(hide: !trailingLblBtn.isSelected)
        }
        else {
            delegate?.trailingBtnAction(type: typeOfSubview)
        }
    }
    
    @IBAction func checkBoxBtnAction(_ sender: Any) {
        checkBoxbtn.isSelected = !checkBoxbtn.isSelected
        
        if typeOfSubview == .PCR && GFNStoredData.shared().showPCR {
            delegate?.pcrIsSelected(isSelected: checkBoxbtn.isSelected)
        }
        else if typeOfSubview == .Credit_Shield && GFNStoredData.shared().showCreditShield{
            delegate?.creditShieldIsSelected(isSelected: checkBoxbtn.isSelected)
        }
    }
}
