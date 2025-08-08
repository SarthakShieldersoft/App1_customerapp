//
//  BankAccVerificationViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 27/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class BankAccountVerificationViewModel {
    var bankAccModel = BankAccountVerificationModel()
       
    func getAccountNumber() -> String {
        let accountNumber = CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.account_no)
        return accountNumber.prefix(4) + " XXXX " + accountNumber.suffix(4)
    }
}
