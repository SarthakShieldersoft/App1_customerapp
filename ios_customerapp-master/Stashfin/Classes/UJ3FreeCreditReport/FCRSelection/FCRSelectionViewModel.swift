//
//  FCRSelectionViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class FCRSelectionViewModel {
    var dataModelArray = [FCRSelectionModel]()
    
    init() {
        
        let applyModel = FCRSelectionModel(title: "Apply for Stashfin Credit Line \nCard", subTitle: "Limit Up to Rs. 5 lakh ", imgView: "congratulation_pullup", id: 1)
        let FcrMmodel = FCRSelectionModel(title: "Check your free Credit Score in \n just 1 minute", subTitle: "Improve your Credit Score and Credit \n worthiness with Stashfin", imgView: "score_meter", id: 2)
        dataModelArray.append(applyModel)
        dataModelArray.append(FcrMmodel)
    }
    
    func numberOfRowsInSection() -> Int {
        return dataModelArray.count
    }
    
    func didSelectRowAt(selectedIndex : Int) {
        let index = dataModelArray.firstIndex(where : { (item) -> Bool in
            item.isSelected == true
        })
        if index != nil {
            dataModelArray[index!].isSelected = false
        }
        dataModelArray[selectedIndex].isSelected = !dataModelArray[selectedIndex].isSelected
    }
    
    func handleNavigationBasedOnDoneButton(){
        let arr =  dataModelArray.filter { item in
            item.isSelected == true
        }
        if arr.first?.id == 1 {
            CommonHandler.shared().navigateToScreen(id: LandingPage.BASIC_1)
        }
        else{
            CommonHandler.shared().navigateToScreen(id: LandingPage.FCRIntro)
        }
    }
}
