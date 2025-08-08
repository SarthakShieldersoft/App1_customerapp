//
//  FCRIntroViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation


class FCRIntroViewModel {
    
    enum sectionType : Int {
        case header
        case detail
        case button
    }

    
    let fcrIntroModel : FCRIntroModel
    var sectionArray = Array<sectionType>()
    
    init() {
        
        var arrayOfDataModel = [FCRDetailModel]()
        let obj1 = FCRDetailModel(title: "See your current score and status.", subtitle: "Bank rejected your loan application? check where you stand.")
        let obj2 = FCRDetailModel(title: "Analyze What went wrong", subtitle: "Check what let your credit score fall")
        let obj3 = FCRDetailModel(title: "Improve your score", subtitle: "Monitor your credit profile with us and avail Credit Score Builder loans")
        let obj4 = FCRDetailModel(title: "Quarterly Reports", subtitle: "Always stay updated with changes in your Credit Report. Get a fresh Credit Report every 3 month with analysis")
        arrayOfDataModel.append(obj1)
        arrayOfDataModel.append(obj2)
        arrayOfDataModel.append(obj3)
        arrayOfDataModel.append(obj4)
        fcrIntroModel = FCRIntroModel(headerTitle: "Much more that just a Free Credit Report", fcrDetail: arrayOfDataModel)
        sectionArray = [.header , .detail , .button]
    }
    
    func getNumberOfRows(section : Int) -> Int {
        
        switch sectionArray[section] {
        case .header:
            return 1
        case .detail:
            return fcrIntroModel.fcrDetail.count
        case .button:
            return 1
        }
    }
    
    func getNumberOfSections() -> Int {
        return sectionArray.count
    }
    
    func saveData() {
        StoredData.shared().isFCR = true
    }
    
    func pushViewController(){
        CommonHandler.shared().navigateToScreen(id: LandingPage.BASIC_1)
    }
}
