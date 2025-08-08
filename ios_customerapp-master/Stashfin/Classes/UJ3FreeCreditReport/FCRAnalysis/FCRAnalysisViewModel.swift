//
//  FCRAnalysisDetailViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 19/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
class FCRAnalysisViewModel {
    
    var fcrModelArray = [FCRAnalysisDetailModel]()
    
    private func getAttributedString(string1 :String , string2 : String)  -> NSMutableAttributedString {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        return fullAttributedString
    }
    
    private func isSingular(value : String) -> Bool{
        if value.lowercased() == "0" || value.lowercased() == "1" {
            return true
        }else{
            return false
        }
    }

    func getAnalysisData(success : @escaping (Bool) -> Void )  {
            
            Webservices.shared().getFcrAnalysisReport(showLoader: true) { [weak self] parsedObjArr in
                self?.fcrModelArray = parsedObjArr
                success(true)
            }
        }
    
    func getNumberOfRows() -> Int {
        return fcrModelArray.count
    }
    
    func didSelectCellForRow(index: Int){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "FCRAnalysisDetailViewController" , storyboardName: Storyboard.HOME) as! FCRAnalysisDetailViewController
        vc.userDataWith(userData: fcrModelArray[index])
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)

    }
    
    func getTextForAnalysisCell(index : Int) -> (NSMutableAttributedString , String , String){
        
        if fcrModelArray[index].id == 1 {
            let attributedText = getAttributedString(string1: fcrModelArray[index].name ?? "" , string2: "\n \n You have made \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())) of your payments on time")
            let valueText = CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())
            let image = "payment"
            return (attributedText , valueText , image)
        }
        else if fcrModelArray[index].id == 2 {
            let attributedText = getAttributedString(string1: fcrModelArray[index].name ?? "" , string2: "\n \n \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())) of your Credit limit is used")
            let valueText = CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())
            let image =  "card_utiization"
            return (attributedText , valueText , image)

        }
        else if fcrModelArray[index].id == 3 {
            var credit = "credit"
            var month = "month"
            if !isSingular(value: fcrModelArray[index].value?.get() ?? "") {
                credit.append("s")
            }
            if !isSingular(value: fcrModelArray[index].month?.get() ?? ""){
                month.append("s")
            }
            let attributedText = getAttributedString(string1: fcrModelArray[index].name ?? "" , string2: "\n \n You have  \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())) \(credit) enquiry in last \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].month?.get())) \(month)")
            let valueText = CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())
            let image =  "enquiries"
            return (attributedText , valueText , image)

        }
        else if fcrModelArray[index].id == 4 {
            var year = "year"
            if !isSingular(value: fcrModelArray[index].value?.get() ?? "") {
                year.append("s")
            }
            let attributedText = getAttributedString(string1: fcrModelArray[index].name ?? "" , string2: "\n \n You have  \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())) \(year) of credit age")
            let valueText = CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())
            let image = "credit_age"
            return (attributedText , valueText , image)

        }
        else if fcrModelArray[index].id == 5 {
            var account = "account"
            if !isSingular(value: fcrModelArray[index].value?.get() ?? "") {
                account.append("s")
            }
            let attributedText = getAttributedString(string1: fcrModelArray[index].name ?? "" , string2: "\n \n You have  \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())) total bank \(account) and  \(CommonUtils.shared().getValidatedString(string: fcrModelArray[index].open_account?.get())) open bank \(account) linked to with PAN card")
            let valueText = CommonUtils.shared().getValidatedString(string: fcrModelArray[index].value?.get())
            let image =  "total_account"
            return (attributedText , valueText , image)

        }
        else{
            return (NSMutableAttributedString() , "" , "")
        }
    }
    

}
