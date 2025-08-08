//
//  FCRAnalysisDetailViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class FCRAnalysisDetailViewModel {
    
    enum sectionType {
        case detail
        case tips
        case cardUtilization
    }
    
    var sectionArray = [sectionType]()
    var fcrAnalysisModel : FCRAnalysisDetailModel?
    init() {
        sectionArray = [.detail ,.tips , .cardUtilization]
    }
    
    func getNumberOfSection() -> Int {
        return sectionArray.count
    }
    
    func setAnalysisDetailData(userData : FCRAnalysisDetailModel) {
        fcrAnalysisModel = userData
    }
    
    func getNumberOfRowsForTipSection() -> Int {
        if let tipMessage = fcrAnalysisModel?.tip_message, !tipMessage.isEmpty {
            return 1
        }
        return 0
    }
    
    func getNumberOfRowsForDetailSection() -> Int {
        return fcrAnalysisModel?.detail?.count ?? 0
    }
    
    func getNumberOfRowsForCardsection() -> Int{
        if let tipTitle = fcrAnalysisModel?.tip_title, !tipTitle.isEmpty {
            return 1
        }
        return 0
    }
    
    func getStringForLabel() -> NSMutableAttributedString {
        if fcrAnalysisModel?.id  == 1 {
            if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "avg"{
                 return    getAttributedString(string1: "Your payment histor is" , string2: "\n Average")
                }
                else{
                   return  getAttributedString(string1: "Your payment histor is" , string2: "\n \(CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title))")
                }
            }
            else if fcrAnalysisModel?.id == 2 {
                if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "avg"{
                   return getAttributedString(string1: "Your credit card utilization is" , string2: "\n Average")
                }
                else{
                    return getAttributedString(string1: "Your credit card utilization is" , string2: "\n \(CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title))")
                }
            }
            else{
                if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "avg"{
                    return  NSMutableAttributedString(string: "Average")
                }else{
                    return NSMutableAttributedString(string: fcrAnalysisModel?.tip_title ?? "")
                }
            }
        }
    
     func setColorToContainerView() -> UIColor {
        
        if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "excellent"{
            return UIColor.hexStringToUIColor(hex: "#36c958")
        }
        else if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "good" {
            return UIColor.hexStringToUIColor(hex: "#e6ca16")
        }
        else if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "avg" {
           return UIColor.hexStringToUIColor(hex: "#e67316")
        }
        else if CommonUtils.shared().getValidatedString(string: fcrAnalysisModel?.tip_title).lowercased() == "poor" {
            return UIColor.hexStringToUIColor(hex: "#eb2f2f")
        }else{
            return UIColor.white
        }
    }

    
    private func getAttributedString(string1 :String , string2 : String)  -> NSMutableAttributedString {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_BOLD(30)]))
        return fullAttributedString
    }

}
