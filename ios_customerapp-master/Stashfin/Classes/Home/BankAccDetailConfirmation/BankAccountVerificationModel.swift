//
//  BankAccountVerificationModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 27/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class BankAccountVerificationModel {
    let staticText1 = "Confirm Your Bank Account Details"
    let bank = "Bank Name :"
    let ifsc = "IFSC Code :"
    let accountNumber =  "Account Number :"
    let buttonText = "Confirm"
    let staticText3 = "To Change Bank Account "
    let changeAccButtonText = "Click Here"
    
    let bankName  = StoredData.shared().loginDataModel?.bank_name
    let ifscCode  = StoredData.shared().loginDataModel?.ifsc_code
    var accNumber = CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.account_no)
}
