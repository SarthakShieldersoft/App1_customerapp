//
//  ServiceUrl.swift
//  Stashfin
//
//  Created by Mac on 27/09/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation


public class ServiceUrl: NSObject {
#if STASHFIN
    public static let API_VERSION                       = "265"
#elseif SENTINEL
    public static let API_VERSION                       = "23"
#endif
    
    public static let ALERT_SERVICE_ERROR               = "Service Error"
    public static let ALERT_NO_DATA                     = "No Data Found"
    public static let FAQ_LINK                          = "https://www.stashfin.com/faqs?fic=true"
    public static let LICENCE_AGREEMENT                 = "https://www.stashfin.com/licence_agreement"
    public static let PRIVACY_POLICY                    = "https://www.stashfin.com/privacy-policies"
    public static let GENERAL_TC                        = "https://www.stashfin.com/stashfin_term_condition"
    public static let PLATFORM_DECLARATION              = "https://www.stashfin.com/platform_declaration"
    public static let USER_CONSENT_FOR_KYC              = "https://www.stashfin.com/user_consent_for_kyc"
    public static let CREDIT_LINE_TC                    = "https://www.stashfin.com/credit_line_general_terms_and_condition"
    public static let OTHER_TC                          = "https://www.stashfin.com/credit_line_general_terms_and_condition_colanding"
    public static let GRIEVANCE_LINK                    = "https://www.stashfin.com/grievance-redressal-mechanism"
    public static let PARTNER_LINK                      = "https://www.stashfin.com/partners"
    public static let RAZOR_PAY_BASE_URL                = "https://ifsc.razorpay.com/"
    public static let AMAZON_PAY_APP_URL                = "https://apps.apple.com/in/app/amazon-india-shop-and-pay/id1478350915"

    //SK Change - Production Environment
    public static let SETU_RPD_URL                      = "https://dg.setu.co/api/verify/ban/reverse"
    public static var MAIN_WEB_URL                      = "https://stashfin.com/"
    public static let BASE_API_URL                      = "https://api.stashfin.com/"
    public static let TELEGRAM_BOT_URL                  = "https://telegram.me/StashFinBot"
    public static let MESSAGE_FORMAT                    = "stashfin login:%@"
    public static let CHAT_BOT_KEY                      = "x1667463091158"
    public static let TESTING_MODE                      = false
    public static let SETU_CLIENT_ID                    = "stashfin"
    public static let SETU_CLIENT_SECRET                = "0f328a37-7a04-48bd-a5cd-fe021428af55"

    //SK Change - Dev Environment
//    public static let SETU_RPD_URL                      = "https://dg-sandbox.setu.co/api/verify/ban/reverse"
//    public static var MAIN_WEB_URL                      = "https://dev.stashfin.com/"
//    public static var BASE_API_URL                      = "https://devapi.stashfin.com/"
//    public static let TELEGRAM_BOT_URL                  = "https://telegram.me/SANJWbot"
//    public static let MESSAGE_FORMAT                    = "stashfindev login:%@"
//    public static let CHAT_BOT_KEY                      = "x1667463091055"
//    public static let TESTING_MODE                      = true
//    public static let SETU_CLIENT_ID                    = "stashfin-sbx"
//    public static let SETU_CLIENT_SECRET                = "4fa80eb5-2768-4de4-8315-ee15cc9be0ec"

    public static let BASE_ROUTE_V2_API_URL             = BASE_API_URL+"v2/api/"
    public static let BASE_ROUTE_V3_API_URL             = BASE_API_URL+"v3/"
    public static let BASE_ROUTE_V2_SUP_API_URL         = BASE_API_URL+"v2/SupApi/"
    public static let BASE_ROUTE_STASHEASY_URL          = BASE_API_URL+"WebServicesMobile/StasheasyApp/"
    public static let BASE_ROUTE_ANDROID_URL            = BASE_API_URL+"StashfinApp/android/"
}

