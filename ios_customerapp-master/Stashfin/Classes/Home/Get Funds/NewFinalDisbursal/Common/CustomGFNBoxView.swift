//
//  CustomGFNBoxView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

enum GFNBoxType {
    case EMICard
    case BillCard
    case Other
}

protocol CustomGFNBoxViewDelegate {
    func trailingBtnAction(type: SubViewBreakupType)
    func pcrIsSelected(isSelected: Bool)
    func creditShieldIsSelected(isSelected: Bool)
}

class CustomCellsBreakupModel {
    let leadingText: String
    let trailingText: String
    let font: UIFont
    let showSeperator: Bool
    let cellBackgroundColor: UIColor
    let typeOfSubview: SubViewBreakupType
    let data: GFNFinalDisbursalModel?
    let delegate: CustomGFNCellViewDelegate?
    
    init(leadingText: String, trailingText: String, typeOfSubview: SubViewBreakupType = .None, data: GFNFinalDisbursalModel? = nil, delegate: CustomGFNCellViewDelegate? = nil, font: UIFont = CustomFont.shared().GETFONT_REGULAR(13), showSeperator: Bool = true, cellBackgroundColor: UIColor = .white) {
        
        self.leadingText = leadingText
        self.trailingText = trailingText
        self.font = font
        self.showSeperator = showSeperator
        self.cellBackgroundColor = cellBackgroundColor
        self.typeOfSubview = typeOfSubview
        self.data = data
        self.delegate = delegate
    }
}

class CustomGFNBoxView: UIView {
    
    @IBOutlet weak var amtBreakUpCellView: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var expandOrCollapsebtn: UIButton!
    @IBOutlet var containerVw: UIView!
    
    private var data: GFNFinalDisbursalModel!
    
    private var delegate: CustomGFNBoxViewDelegate?
    private var typeOfCard: GFNBoxType = .EMICard
    
    private var addOnView: CustomGFNCellView?
    
    private var emiObjArray: [CustomGFNCellView] = []
    private var billObjArray: [CustomGFNCellView] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomGFNBoxView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(data: GFNFinalDisbursalModel, typeOfCard: GFNBoxType = .EMICard, delegate: CustomGFNBoxViewDelegate? = nil, refreshData: Bool = false) {
        self.data = data
        self.delegate = delegate
        self.typeOfCard = typeOfCard
        
        cardView.setCornerRadius(radius: 13)
        cardView.setShadow(radius: 2)
        
        amtBreakUpCellView.setCornerRadius(radius: 13)
        
        topLbl.text = typeOfCard == .EMICard ? data.emi_card_description ?? "" : data.bill_card_description ?? ""
        topLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        setBtnProperties()
        
        if typeOfCard == .EMICard {
            cardView.backgroundColor = Color.LIGHT_PURPLE
            if refreshData {
                refreshAllData(objModelArray: getEMICardCellsArray())
            } else {
                addCellsToView(objModelArray: getEMICardCellsArray())
                showOrHideSubviews(hide: true)
            }
        } else {
            cardView.backgroundColor = Color.LIGHT_BLUE_TINT
            
            if refreshData {
                refreshAllData(objModelArray: getBillCardCells())
            } else {
                addCellsToView(objModelArray: getBillCardCells())
                showOrHideSubviews(hide: true)
            }
        }
    }
    
    //EMI Card
    private func getEMICardCellsArray() -> [CustomCellsBreakupModel] {
        var emiCellArray: [CustomCellsBreakupModel] = []
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.loan_amount_l ?? "", trailingText: "\(data.requested_amount ?? 0)".formatCurrency))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.fee_and_charges_l ?? "", trailingText: "\(data.fee_and_charges ?? 0)".formatCurrency, typeOfSubview: .Other_Charges, data: data))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.add_on_l ?? "", trailingText: "\(calculateAddOnEMI())".formatCurrency,typeOfSubview: .Add_On, data: data, delegate: self))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.disbursal_amount_l ?? "", trailingText: "\(getFinalDisbursalAmt())".formatCurrency))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.first_emi_date_l ?? "", trailingText: data.first_emi_date ?? ""))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.number_of_emi_l ?? "", trailingText: "\(data.tenure ?? 0)"))
        
        emiCellArray.append(CustomCellsBreakupModel(leadingText: data.emi_amount_l ?? "", trailingText: "\(data.emi_amount ?? 0)".formatCurrency, typeOfSubview: .EMI_Amount, delegate: self, font: CustomFont.shared().GETFONT_MEDIUM(15)))
        
        return emiCellArray
    }
    
    private func refreshAllData(objModelArray: [CustomCellsBreakupModel]) {
        let cardObj = typeOfCard == .EMICard ? emiObjArray : billObjArray
        
        for index in 0..<objModelArray.count {
            cardObj[index].refreshValues(leadingText: objModelArray[index].leadingText, trailingText: objModelArray[index].trailingText)
            
            if objModelArray[index].typeOfSubview == .Add_On {
                cardObj[index].refreshAddOn(newData: data)
            }
            else if objModelArray[index].typeOfSubview == .Other_Charges {
                cardObj[index].refreshOtherCharges(newData: data)
            }
        }
    }
    
    private func addCellsToView(objModelArray: [CustomCellsBreakupModel]) {
        for model in objModelArray {
            let obj = CustomGFNCellView()
            obj.setProperties(leadingText: model.leadingText, trailingText: model.trailingText, typeOfSubview: model.typeOfSubview, typeOfBox: typeOfCard, data: data, delegate: model.delegate, font: model.font, showSeperator: model.showSeperator, cellBackgroundColor: model.cellBackgroundColor)
            mainStackView.addArrangedSubview(obj)

            if typeOfCard == .EMICard {
                emiObjArray.append(obj)
            }
            else {
                billObjArray.append(obj)
            }
            
            if model.typeOfSubview == .Add_On {
                addOnView = obj
            }
        }
    }
    
    // Bill Card
    private func getBillCardCells() -> [CustomCellsBreakupModel] {
        var billCellsArray: [CustomCellsBreakupModel] = []
        billCellsArray.append(CustomCellsBreakupModel(leadingText: data.disbursed_amount_l ?? "", trailingText: "\(data.final_disbursal_amount ?? 0)".formatCurrency, typeOfSubview: .Disbursed_Amount_FCP, delegate: self))
        
        billCellsArray.append(CustomCellsBreakupModel(leadingText: data.trans_fee_plus_gst_l ?? "", trailingText: "\(calculateTransactionfeeBill())".formatCurrency))
        
        if displayAddOn() {
            billCellsArray.append(CustomCellsBreakupModel(leadingText: data.add_on_l ?? "", trailingText: "\(calculateAddOnBills())".formatCurrency, typeOfSubview: .Add_On, data: data, delegate: self))
        }
        
        billCellsArray.append(CustomCellsBreakupModel(leadingText: data.total_payable_amount_l ?? "", trailingText: "\(calculateTotalPayableAmt())".formatCurrency, font: CustomFont.shared().GETFONT_MEDIUM(15)))
        return billCellsArray
    }
    
    private func displayAddOn() -> Bool {
        return !(GFNStoredData.shared().customerFlag == .FCP && typeOfCard == .BillCard && !GFNStoredData.shared().showPCR)
    }
    
    private func setBtnProperties() {
        expandOrCollapsebtn.setTitle("Show More", for: .normal)
        expandOrCollapsebtn.setTitle("Show Less", for: .selected)
        expandOrCollapsebtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(14)
        expandOrCollapsebtn.setTitleColor(Color.DARK_RED, for: .normal)
    }
    
    private func showOrHideSubviews(hide: Bool) {
        UIView.animate(withDuration: 0.2) { [weak self] in
            guard let subViewArray = self?.mainStackView.subviews else { return }
            
            for subView in subViewArray {
                if !(subView == subViewArray.first || subView == subViewArray.last) {
                    subView.isHidden = hide
                }
            }
        }
    }
    
    //helper
    func setCheckBox(isSelectedPCR: Bool, isSelectedCreditShield: Bool) {
        addOnView?.setCheckBox(isSelectedPCR: isSelectedPCR, isSelectedCreditShield: isSelectedCreditShield)
    }
    
    @IBAction func showBreakUpAction(_ sender: Any) {
        expandOrCollapsebtn.isSelected = !expandOrCollapsebtn.isSelected
        showOrHideSubviews(hide: !expandOrCollapsebtn.isSelected)
    }
}

extension CustomGFNBoxView {
    //Calculations
    
    func getFinalDisbursalAmt() -> Double { //amount locally calculate (3)
        var finalDisbursalAmount: Double = 0
        
        if let finalTransferAmt = data?.final_disbursal_amount {
            if GFNStoredData.shared().customerFlag == .NON_FCP {
                finalDisbursalAmount = finalTransferAmt - (GFNStoredData.shared().isCheckedCreditShield ? (data?.max_amount ?? 0) : 0)
            }
            else {
                finalDisbursalAmount = finalTransferAmt
            }
        }
        
        return finalDisbursalAmount
    }
    
    func calculateAddOnEMI() -> Double {        //calculate locally (2)
        var addOn: Double = 0
        
        if GFNStoredData.shared().isCheckedPCR {
            addOn += getCreditReportFees()
        }
        
        if GFNStoredData.shared().isCheckedCreditShield {
            addOn += getCreditShieldFees()
        }
        
        return addOn
    }
    
    func calculateTransactionfeeBill() -> Double { //calculate locally (4)
        if GFNStoredData.shared().customerFlag == .FIP {
            return getTransactionfeeBillAmount()
        }
        return getTransactionfeePlusGst()
    }
    
    func calculateAddOnBills() -> Double {  //calculate locally (5)
        if GFNStoredData.shared().customerFlag != .FIP {
            if GFNStoredData.shared().isCheckedPCR {
                return getCreditReportFees()
            }
            return 0
        }
        else {
            return calculateAddOnEMI()
        }
    }
    
    func calculateTotalPayableAmt() -> Double { //calculate locally (6)
        if GFNStoredData.shared().customerFlag == .FCP && GFNStoredData.shared().isCheckedPCR {
            return getBillAmount() + getCreditReportFees()
        }
        return getBillAmount()
    }
    
    private func getBillAmount() -> Double {
        var amt: Double = 0
        if let amount = data?.bill_amount?.get() {      //why type cast has int in double
            amt = Double(amount) ?? 0
        }
        
        return amt
    }
    
    private func getTransactionfeeBillAmount() -> Double {
        var fee: Double = 0
        if let fees = data?.transaction_fee_bill_amount {
            fee = fees
        }
        return fee
    }
    
    private func getTransactionfeePlusGst() -> Double {
        var fee: Double = 0
        if let fees = data?.trans_fee_plus_gst {
            fee = fees
        }
        return fee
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

extension CustomGFNBoxView: CustomGFNCellViewDelegate {
    func pcrIsSelected(isSelected: Bool) {
        delegate?.pcrIsSelected(isSelected: isSelected)
    }
    
    func creditShieldIsSelected(isSelected: Bool) {
        delegate?.creditShieldIsSelected(isSelected: isSelected)
    }
    
    func trailingBtnAction(type: SubViewBreakupType) {
        delegate?.trailingBtnAction(type: type)
    }
}
