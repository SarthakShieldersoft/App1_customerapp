//
//  YourFeedBackVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

struct YourFeedBackModel {
    let feedbackText = "Your Feedback"
    let placeHolderTitle = "Enter your message here..."
    let doneTitle = "Submit"
}

class YourFeedBackVM {
    
    var feedBackId : Int?
    var msg : String?
    let model = YourFeedBackModel()

    func callSaveFeedbackService(handler : @escaping (_ isSuccess:Bool) -> Void){
        
        Webservices.shared().callSaveFeedBack(showLoader: true, feedback_category_id: 3, feedback_comment: getMessage() ?? "") { isSuccess in
            handler(isSuccess)
        }
    }
    
    func setMessage(message :String) {
        msg = message
    }
    
    func getMessage() -> String? {
        return msg
    }
    
}
