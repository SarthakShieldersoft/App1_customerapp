//
//  FCRStatusViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation


class FCRStatusViewModel {
    
    enum sectionType : Int {
        case status
        case recommendation
        case header
        case title
        case checkMark
        case refund
        case applyNow
        case needSomeHelp
    }
    
    var sectionArray = Array<sectionType>()
    var fcrStatusStaticModel : FCRStatusStaticModel
    var fcrStatusModel : FCRStatusModel?
    let colorArray = [UIColor.hexStringToUIColor(hex: "#FA0542").cgColor , UIColor.hexStringToUIColor(hex: "#FF8502").cgColor , UIColor.hexStringToUIColor(hex: "#FF9701").cgColor , UIColor.hexStringToUIColor(hex: "#B69F46").cgColor  ,UIColor.hexStringToUIColor(hex: "#10B2E2").cgColor , UIColor.hexStringToUIColor(hex: "#40E8BC").cgColor , UIColor.hexStringToUIColor(hex: "#40E846").cgColor ]
    init() {
        sectionArray = [.status , .recommendation , .header , .title , .checkMark , .refund , .applyNow , .needSomeHelp]
        let obj1 = KeyValue(value: "Build a strong credit profile")
        let obj2 = KeyValue(value: "Lifetime free card with ZERO annul charges")
        let obj3 = KeyValue(value: "Use online,offline or make FREE ATM withdrawls")
        let obj4 = KeyValue(value: "Pay only for the amount you load on the card")
        let obj5 = KeyValue(value: "Money on card in just 90 sceonds")
        var arrayOfDataModel = [KeyValue]()
        arrayOfDataModel.append(obj1)
        arrayOfDataModel.append(obj2)
        arrayOfDataModel.append(obj3)
        arrayOfDataModel.append(obj4)
        arrayOfDataModel.append(obj5)
        fcrStatusStaticModel = FCRStatusStaticModel(checkMarkData: arrayOfDataModel)
    }
    
    func setSectionTypeArray(){
        sectionArray = [.header , .title , .checkMark , .refund , .applyNow]
    }
    
    func setSectionTypeArrayForFCR(){
        sectionArray = [.status,.recommendation, .header ,.title ,.checkMark , .refund ,.applyNow ,.needSomeHelp
        ]
    }
    
    func getNumberOfSections() -> Int {
        return sectionArray.count
    }
    
    func getNumberOfRows(section : Int) -> Int {
        
        switch sectionArray[section] {
        case .status:
            return 1
        case .recommendation:
            return 1
        case .header :
            return 1
        case .title :
            return 1
        case .checkMark :
            return 5
        case .refund :
            return 1
        case .applyNow :
            return 1
        case .needSomeHelp :
            return 1
        }
    }
    
    func getFreeCreditReport(success : @escaping (Bool) -> Void){
        if fcrStatusModel != nil {
            success(true)
        }
        else{
            Webservices.shared().getFreeCreditReport(showLoader: true) { fcrStatusModel in
                self.fcrStatusModel = fcrStatusModel
                success(true)
            }
        }
    }
    
    func CallChangeProductToCreditLineCard(success : @escaping (Bool) -> Void){
        Webservices.shared().changeProductToCreditLineCard(showLoader: true) { isSuccess in
            if isSuccess {
                Webservices.shared().fetchLoginData(showLoader: true, allowOfflineAlert: true) { isSuccess in
                    CommonHandler.shared().navigationHandleBasedOnLoginData()
                }
            }
        }
    }
        
    func convertStringToCGFloat(score : String) -> CGFloat {
        var result = convertionFormula(score: score)
        result = (0.7 * result) + 0.15
        let endPt  = CGFloat(result)
        return endPt
    }
    
    func convertionFormula(score : String) -> Double {
        guard let endPoint =  Double(score) else { return 0.0 }
        return (endPoint - 300)/600
    }
    
    func getTextForCreditHealth() -> String {
        
        guard let creditHealth =  fcrStatusModel?.credit_health else {
            return fcrStatusStaticModel.title
        }
        
        if creditHealth.lowercased() == "excellent" || creditHealth.lowercased() == "good"{
            return "Enjoy the Power of Instant Money with"
        }
        else if creditHealth.lowercased() == "avg" || creditHealth.lowercased() == "poor"{
            return  "Give your Credit Score a BOOST with Stashfin Credit Line Card!"
        }
        else {
            return ""
        }
    }

    func getTextForCreditHealthForTitleCell() -> String {
        
        guard let creditHealth = fcrStatusModel?.credit_health else {
            return fcrStatusStaticModel.subtitle
        }
        
        if creditHealth.lowercased() == "excellent" || creditHealth.lowercased() == "good"{
            
            return  "Stashfin Credit Line Card!"
        }
        else if creditHealth.lowercased() == "avg" || creditHealth.lowercased() == "poor"{
            
            return "Improve your credit health to unlock your dreams. Make the most of your Stashfin Credit Line Card."
        }
        else {
            return ""
        }
    }
    
    func didTapOnAnalysisButton(tag :Int){
        
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "FCRAnalysisViewController" , storyboardName: Storyboard.HOME) as! FCRAnalysisViewController
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    func didTapOnRecommendationView(){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "FCRRecommendationVC" , storyboardName: Storyboard.HOME) as! FCRRecommendationVC
        vc.model = self
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    func makeAttributedString(firstString : String , secondString : String) -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: firstString, attributes: [.font: CustomFont.shared().GETFONT_BOLD(25)]))
        fullAttributedString.append(NSAttributedString(string: secondString, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(10)]))
        return fullAttributedString
    }
    
    
    func isCreditHealthHidden() -> Bool {
        if let _ = fcrStatusModel?.credit_health {
           return false
        }else{
            return true
        }
    }
    
    func isLastUpdatedDate() -> Bool {
        if let _ = fcrStatusModel?.last_updated_date{
            return false
        }else {
            return true
        }
    }
    
    func getIntValueForScore() -> Int {
        if let score = Int(fcrStatusModel?.score_value ?? "0") {
            return score
        }
        return 0
    }
    
    func getHexColorArraty() -> [CGColor]{
        return colorArray
    }
    
    func getTitleTextForHeader() -> String {
        var titleString = ""
        if let title = StoredData.shared().loginDataModel?.customer_name {
            titleString = "Hey " + title + "!"
        }
        return titleString
    }
}
