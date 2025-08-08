//
//  requestCardViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class RequestCardViewModel {
    var period : String?
    var isSendOnMail = false
    let emailIdListArr = StoredData.shared().emailListArray
    var count = 1
    enum RequestCardSectionType {
        case title
        case radioButton
        case hyperLink
        case LovList
        case Button
    }
    let statemntLast1mnt = (name :"Last 1 Month" , id : 1)
    let statemntLast3mnt = (name :"Last 3 Months" , id : 2)
    let statemntLast6mnt = (name :"Last 6 Months" , id : 3)
    let statemntLast1Yr  = (name :"Last 1 year" , id : 4)
    let statemntLastFinancialYr = (name :"Last Financial Year" , id : 5)
    let CustomDuration = (name :"Custom Duration" , id : 6)
        
    var radioButtonItemArr = [(name : String , id : Int)]()
    var sectionTypeArray = [RequestCardSectionType]()
    
    init() {
        sectionTypeArray = [.title , .radioButton , .hyperLink , .LovList ,.Button]
        radioButtonItemArr = [statemntLast1mnt , statemntLast3mnt , statemntLast6mnt , statemntLast1Yr , statemntLastFinancialYr , CustomDuration]
    }
    func  getNumberOfSectcion() -> Int {
        return sectionTypeArray.count
    }
    func getRadioButtonItem(index : Int) ->  (name : String , id : Int) {
        return radioButtonItemArr[index]
    }
    func setPeriod(period : String?){
        self.period = period
    }
    func getPeriod() -> String?{
        return period
    }
    func setSendOnMail(isSelected : Bool) {
         isSendOnMail = isSelected
    }
    func getSendOnMail() -> Bool {
        return isSendOnMail
    }
}
