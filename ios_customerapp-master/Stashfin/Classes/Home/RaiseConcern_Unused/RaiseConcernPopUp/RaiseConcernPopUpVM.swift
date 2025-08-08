//
//  RaiseConcernPopUpVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

struct RaiseConcernModel {
    let titleText1 = "Raise a concern"
    let titleText2 = "\n\nTo raise your concern, please choose your \n preferred option"
    let chatWithUsTitle = "Chat with Us"
    let callButtonTitle = "Request Callback"
    let callTitle = "Available on business hours (10 AM to 6 PM)"
    let ticketButtonText = "Create Ticket"
}


class RaiseConcernPopUpVM {
    
    let model = RaiseConcernModel()
    var isCallMe :Int?
    let chatButtonTag = 1000
    let requestButtonTag = 1001
    let createTicketButtonTag = 1002
    let chatlink = "https://tawk.to/chat/5b20baa307752b51e61462c2/default"

    
    func serviceCallMe(handler : @escaping (_ isSuccess:Bool) -> Void){
        
        Webservices.shared().serviceCallMe(showLoader: true) { isSuccess in
            handler(isSuccess)
        }
    }
    
    func getAttributedTitle() -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: model.titleText1, attributes: [.font: CustomFont.shared().GETFONT_BOLD(20)]))
        fullAttributedString.append(NSAttributedString(string: model.titleText2, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        return fullAttributedString
    }
    
    func showChatWithUsButton() -> Bool{
        let calendar = Calendar.current
        let startTimeComponent = DateComponents(calendar: calendar, hour: 10)
        let endTimeComponent   = DateComponents(calendar: calendar, hour: 18, minute: 0)
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)
        let startTime    = calendar.date(byAdding: startTimeComponent, to: startOfToday)!
        let endTime      = calendar.date(byAdding: endTimeComponent, to: startOfToday)!
        if startTime <= now && now <= endTime {
           return false
        } else {
           return true
        }
    }
    
    func setCallMeStatus(isCallme:Int?){
        self.isCallMe = isCallme
    }
    
    func getCallMeStatus() -> Int?{
        return self.isCallMe
    }
}
