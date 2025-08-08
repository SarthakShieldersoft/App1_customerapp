//
//  FirebaseRemoteConfig.swift
//  Stashfin
//
//  Created by Kethan on 28/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//


import Foundation
import FirebaseRemoteConfig

enum ValueKey: String {
    case reverse_mobile_number
    case login_with_otp
    case flat_cashback_percentage
    case flat_cashback_upto_rupees
    case discount_upto_percentage
    case flat_cashback_percentage_purchase
    case rpd_banking
    case aadhaar_pan_bind
    case show_future_payment_banner
    case pcr_enable_new
    case sentinel_pcr_enable
    case payment_new_ios
    case emi_cashback
    case next_loan_days
    case ssl_pinning_cert
    case flutter_switch
}

class FirebaseRemoteConfigManager {
    static var sharedInstance: FirebaseRemoteConfigManager {
        return FirebaseRemoteConfigManager()
    }
    
    private init() {
        loadDefaultValues()
    }
    
    func loadDefaultValues() {
        let appDefaults: [String: Any?] = [
            ValueKey.reverse_mobile_number.rawValue             : "9522200310,6262642222",
            ValueKey.login_with_otp.rawValue                    : false,
            ValueKey.flat_cashback_percentage.rawValue          : "1",
            ValueKey.flat_cashback_upto_rupees.rawValue         : "2000",
            ValueKey.discount_upto_percentage.rawValue          : "75",
            ValueKey.flat_cashback_percentage_purchase.rawValue : "1",
            ValueKey.emi_cashback.rawValue                      : 0,
            ValueKey.rpd_banking.rawValue                       : ["showRPDPage"            : true,
                                                                   "showManualBankFilling"  : false,
                                                                   "retryLimit"             : 50,
                                                                   "delay"                  : 3000,
                                                                   "loadingMessage"         : "It may take upto 5 minutes for us to verify your account"] as [String : Any],
            ValueKey.aadhaar_pan_bind.rawValue                  : false,
            ValueKey.show_future_payment_banner.rawValue        : false,
            ValueKey.pcr_enable_new.rawValue                    : false,
            ValueKey.sentinel_pcr_enable.rawValue               : false,
            ValueKey.payment_new_ios.rawValue                   : false,
            ValueKey.ssl_pinning_cert.rawValue                  : "PruGle4Bx9XDuTY8lbjwRoa1t8eJv/l38TsF8j8Ya8w=",
            ValueKey.next_loan_days.rawValue                    : "3",
            ValueKey.flutter_switch.rawValue                    : ["muteNotification"   : true,
                                                                   "futurePayments"     : true]
        ]
        RemoteConfig.remoteConfig().setDefaults(appDefaults as? [String: NSObject])
    }
    
    //Note - uninstall and install the simulator build to reflect remote config changes immediately
    func fetchCloudValues() {
#if DEBUG
        activateDebugMode()
#endif
        RemoteConfig.remoteConfig().fetch { _, error in
            if let error = error {
                debugPrint("Uh-oh. Got an error fetching remote values \(error)")
                // In a real app, you would probably want to call the loading
                // done callback anyway, and just proceed with the default values.
                // I won't do that here, so we can call attention
                // to the fact that Remote Config isn't loading.
                return
            }
            RemoteConfig.remoteConfig().activate { _, _ in
                debugPrint("Retrieved values from the cloud!")
            }
        }
    }
    
    func activateDebugMode() {
        let settings = RemoteConfigSettings()
        // WARNING: Don't actually do this in production!
        settings.minimumFetchInterval = 0
        RemoteConfig.remoteConfig().configSettings = settings
    }
    
    func bool(forKey key: ValueKey) -> Bool {
        RemoteConfig.remoteConfig()[key.rawValue].boolValue
    }
    
    func string(forKey key: ValueKey) -> String {
        RemoteConfig.remoteConfig()[key.rawValue].stringValue ?? ""
    }
    
    func double(forKey key: ValueKey) -> Double {
        let value = RemoteConfig.remoteConfig()[key.rawValue].numberValue.doubleValue
        switch key {
        default:
            return value
        }
    }
    
    func json(forKey key: ValueKey, subKey: String) -> Any {
        if let json = RemoteConfig.remoteConfig()[key.rawValue].jsonValue as? [String : Any] {
            return json[subKey] ?? ""
        }
        return ""
    }
}
