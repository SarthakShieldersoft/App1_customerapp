//
//  CardDashBoardVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 30/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class CardDashBoardVM  {
    
    let dModel = CardDashBoardModel()
    var additionalModel : AdditionalDetailsModel?
    
    func getUnderLineText() -> String {
        return dModel.underLineText
    }
    func getStashText() -> String {
        return dModel.stashCard
    }
    func getBankText() -> String {
        return dModel.bankAccount
    }
    func getCheckMarkText2Part1() -> String {
        return dModel.checkMarkText2Part1
    }
    func getCheckMarkText2Part2() -> String {
        return dModel.checkMarkText2Part2
    }
    func getCheckMarkText3() -> String {
        return dModel.checkMarkText3
    }
    func getCheckMarkText4() -> String {
        return dModel.checkMarkText4
    }
    func getCheckMarkText5() -> String {
        return dModel.checkMarkText5
    }
    func getCheckMarkTextBank1() -> String {
        return dModel.checkMarkTextBank1
    }
    func getCheckMarkTextBank2() -> String {
        return dModel.checkMarkTextBank2
    }
    func getCheckMarkTextBank3() -> String {
        return dModel.checkMarkTextBank3
    }
    func getCheckMarkTextBank4() -> String {
        return dModel.checkMarkTextBank4
    }
    func getTitleBankText() -> String{
        return dModel.titleBankView
    }
    func getSubTitleBankText() -> String{
        return dModel.subTitleBankText
    }
    func getUnderLineBankText() -> String{
        return dModel.underLineBankViewText
    }
    func getBankFeeText() -> String{
        return dModel.feeText
    }
    func getBannerText() -> String {
        return dModel.bannerText
    }
    func getTitleText1() -> String {
        return dModel.titleCardText1
    }
    func getTitleText2() -> String {
        return dModel.titleCardText2
    }
    
    func callOkycStatus(handler : @escaping (_ isSuccess:Bool) -> Void){
        var param = [String : Any]()
        param["mode"] = "okycCheckStatus"
        param["card_type"] = "P"
        
        Webservices.shared().callOkycStatus(showLoader: true, params: param) { [weak self] isSuccess,parsedJson in
            if isSuccess {
                self?.additionalModel = parsedJson
                self?.runValidtatinons()
                handler(isSuccess)
            }else{
                handler(isSuccess)
            }
        }
    }
    
    func runValidtatinons(){
        
        guard let missingDetails  = additionalModel?.details_missing ,let okyc =  additionalModel?.okyc_required , let addressVerification = additionalModel?.address_verify_required   else {
            return
        }
        
        if missingDetails == 1 {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            if let vc = st.instantiateViewController(withIdentifier: "AdditionalDetailsVC") as? AdditionalDetailsVC {
                vc.dModel = additionalModel
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else if okyc == true {
            let param: [String: Any] = ["mode" : "oKycVerification"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                        let vc = WebPageVC()
                        vc.setData(url: url, urlType: .OKYC_FROM_HOME)
                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                    }
                    else {
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    }
                }
                
            }, failure: { (error, responseObj) in
                
                if let error = error {
                    CommonAlert.shared().showAlert(message: error)
                }
                
            }, noNetwork: { (noNetwork) in
                
            })
        }
        else if addressVerification == true {
            
            let param: [String : Any] = ["mode" : "addressVerification"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                        let vc = WebPageVC()
                        vc.setData(url: url, urlType: .VERIFY_ADDRESS_HOME)
                        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                    }
                    else {
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    }
                }
                
            }, failure: { (error, responseObj) in
                
                if let error = error {
                    CommonAlert.shared().showAlert(message: error)
                }
                
            }, noNetwork: { (noNetwork) in
                
            })
        }
        else{
            CommonAlert.shared().showAlert(message: "Card request already sent")
        }
    }
    
    
    func getAttributedTextForCheckBox1() -> NSMutableAttributedString {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: dModel.checkMarkTextPart1,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: dModel.checkMarkTextPart2,
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: dModel.checkMarkTextPart3,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: dModel.checkMarkTextPart4,
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        return attributedString
    }
    
    func getAttributedTextForCheckBox2() -> NSMutableAttributedString {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: getCheckMarkText2Part1(),
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: getCheckMarkText2Part2() ,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        return attributedString
    }
    
    func getAttributedTextForFreeLocCard() -> NSMutableAttributedString {
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: getTitleText1() ,
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: getTitleText2(),
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        return attributedString
    }
    
    func getAttributedTextForcheckBoxForText5(amount : String) -> NSMutableAttributedString {
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Earn upto ₹" ,
                                                   attributes:[.font:  CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: amount ,
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: " Stashcash when you pay EMI's on time" ,
                                                   attributes:[.font:  CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        
        return attributedString
    }
    
    func getAttributedTextForFreeLocBank() -> NSMutableAttributedString {
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Fund transfer fee applicable\n\n",
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(18) , .underlineStyle : 1.0 , .underlineColor : UIColor.black]))
        
        attributedString.append(NSAttributedString(string: "You will be charged a fee if you choose to take money in your bank account.\n\n",
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        
        attributedString.append(NSAttributedString(string: "You will also miss out on the following benefits.",
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(16) , .underlineStyle : 1.0 , .underlineColor : UIColor.black]))
        
        return attributedString
    }
    
    func getAttributedTextForNonLocCard() -> NSMutableAttributedString {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Exclusive benefits on the Stashfin Card",
                                                   attributes:[.font: CustomFont.shared().GETFONT_BOLD(18) , .underlineStyle : 1.0 , .underlineColor : UIColor.black]))
        return attributedString
    }
    
    func getAttributedTextForGetCardLbl() -> NSMutableAttributedString {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Get Stashfin Card",
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16) , .underlineStyle : 1.0 , .underlineColor : UIColor.black]))
        return attributedString
    }
    
}
