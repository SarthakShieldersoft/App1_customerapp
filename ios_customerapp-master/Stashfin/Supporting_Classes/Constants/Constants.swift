//
//  Constants.swift
//  Stashfin
//
//  Created by Mac on 27/09/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation
import UIKit

public class Constants: NSObject {
    
    public static let SHOW_GALLERY_WITH_CAMERA      = true

    public static let BANK_OTP_MAX_LENGTH           = 6
    public static let OTP_LENGTH                    = 4
    public static let PIN_LENGTH                    = 4
    public static let REMARKS_LENGTH                = 250
    public static let HEADER_HEIGHT: CGFloat        = 65
    public static let AADHAR_LENGTH                 = 12
    public static let PAN_LENGTH                    = 10
    public static let CARD_LENGTH                   = 16
    public static let MOBILE_NUMBER_LENGTH          = 10
    public static let PIN_CODE_LENGTH               = 6
    public static let LANDMARK_MIN_LENGTH           = 10
    public static let ADDRESS_LENGTH                = 40
    public static let ADDRESS_LENGTH_2              = 120
    public static let HOUSE_NO_LENGTH               = 15
    public static let INCOME_LENGTH                 = 8
    public static let PASSWORD_MAX_LENGTH           = 20
    
    public static let LANGUAGE                      = "en-US"
    
    public static let CURRENCY_SYMBOL               = "₹"
    
    public static let PHYSICAL_CARD_TYPE            = "P"
    public static let VIRTUAL_CARD_TYPE             = "V"
    
    //Date Formats
    public static let DATE_FORMAT_VIEW              = "dd MMM, yyyy"
    public static let DATE_FORMAT_SERVICE           = "yyyy-MM-dd"

}

public class ApplicationStatus {
    public static let SUBMITTED     = "start"
    public static let APPROVED      = "approved"
    public static let DOCPICK       = "docpick"
    public static let DOCPICKDONE   = "docpickdone"
    public static let DISBURSED     = "disbursed"
    public static let REJECTED      = "rejected"
    public static let CLOSED        = "closed"
    public static let THANKU        = "thanku"
    public static let CANCELLED     = "cancelled"
}


public class Elv8DashboardDisplayPage {
    
    public static let READY_DISBURSAL_PLAN  = "ready_disburse_plan"
    public static let PAY_NOW               = "pay_now"
    public static let REJECT                = "reject"
    public static let APPLY_NOW             = "apply_now"
    public static let SELECT_PLAN           = "select_plan"
    public static let CHECK_ELIGIBILITY     = "check_eligibility"
    public static let APPROVED_PLAN         = "approved_plan"
}

public class LandingPage {
    
    public static let NEWLOGINVC        = "NewLoginVC"
    public static let FORGOT            = "FORGOT_PASSWORD"
    
    public static let ARMY_DOC                      = "army_doc"
    public static let SCAN_QR_CODE                  = "ScanQrCode"
    public static let ARMY_PROFFESSIONAL_DETAILS    = "army_professional_detail"
    public static let ARMY_REFERENCE                = "el_reference"

    public static let BASIC_1                       = "BasicDetailVC"
    public static let BASIC_2                       = "basic_details_1"
    public static let BASIC_3                       = "basic_details_2"
    public static let BASIC_CONFIRM                 = "confirm_basic_details" //not used now
    public static let BASIC_CHECK_ELIGIBILITY       = "check_eligibility" //not used now
    public static let BASIC_REJECT                  = "reject"
    public static let BASIC_UPDATE_ADDRESS          = "update_address" //not used now
    public static let BASIC_CONGRATS                = "congratulations"
    public static let DEDUPE_HOLD                   = "dedupe_hold"
    public static let PERSONAL                      = "personal" //not used now
    public static let PROFESSIONAL_SALARIED_M40     = "professional_m40k"
    public static let PROFESSIONAL_SALARIED_140K    = "professional_l40k"
    public static let PROFESSIONAL_SALARIED         = "professional"
    public static let PROFESSIONAL_BUSINESS         = "business" //not used now
    public static let BANK_STATEMENT_SALARIED       = "bankstatement_salary"
    public static let BANK_STATEMENT_BUSINESS       = "bankstatement_business"
    public static let DOCUMENTS_ADDRESS_PROOF       = "address_proof_document"
    public static let DOCUMENTS_SALARY              = "documents_salary"
    public static let DOCUMENTS_BUSINESS            = "documents_business"
    public static let DOCUMENTS_PL                  = "document_pl"
    public static let DOCUMENTS_ELV8                = "EL_DOCUMENT"
    public static let THANK_YOU                     = "thankyou"
    public static let THANK_YOU_LOC                 = "thank_you_loc"
    public static let LOAN_APPROVED                 = "approved"
    public static let LOAN_APPROVE_MIN              = "approve_loc_min"
    public static let LOAN_APPROVE_LOC              = "approved_loc"
    public static let LOAN_SANCTION                 = "loan_sanction"
    public static let ACCOUNT_DETAIL_SALARY         = "bankdetails_salary"
    public static let ACCOUNT_DETAIL_BUSINESS       = "bankdetails_business"
    public static let ENACH                         = "enach"
    public static let VERIFY_ADDRESS                = "okyc" //not used now -??
    public static let OFFLINE_KYC                   = "okyc_v2"
    public static let SCHEDULE_PICKUP               = "pickup" //not used now
    public static let ESIGN                         = "esign" //not used now
    public static let SIGNATURE                     = "signature" //not used now
    public static let APPLICATION_STATUS            = "application_status" //not used now
    public static let PROFILE                       = "profile"
    public static let TELEGRAM                      = "telegram"
    public static let LOAN_CLOSED                   = "case_closed"
    public static let PROFILE_PICTURE_UPLOAD        = "profile_picture_upload"
    public static let REFERENCE                     = "reference"
    public static let FCRDashBoard                  = "free_credit_dashboard"
    public static let FCRIntro                      = "FCRIntro"
    public static let FCRSelection                  = "FCRSelection"
    public static let MissingDetails                = "missing_details"
    public static let SELF_FUND_DashBoard           = "self_funding_dashboard"
    public static let DASHBOARD                     = "dashboard"
    public static let ELV8_DashBoard                = "el_dashboard"
    public static let REF_VERIFICATION_PENDING      = "ref_verification_pending"
    public static let CB_ELIGIBLE                   = "cb_eligible"
    public static let CB_INTRO                      = "cb_intro"
    public static let CB_APPROVAL                   = "cb_approval"
    public static let CB_PROCESSING_FEE             = "cb_processing_fee"
    public static let CB_PAYMENT_SUCCESS            = "cb_rfd"
    public static let CB_CHECK_ELIGIBLITY           = "cb_check_eligiblity"
    public static let CB_PAY_NOW                    = "cb_pay_now"
    public static let CB_SCORE                      = "cb_score"
    public static let RFD_HOLD                      = "rfd_hold"
    public static let UNDER_MAINTAINENCE            = "under_maintenance"
    public static let WAITLIST                      = "waitlist"
}

public class UploadDocumentID {
    public static let PROFILE_PIC       = "profile_pic"
    public static let PAN_PROOF         = "pan_proof"
    public static let ID_PROOF          = "id_proof"
    public static let ADDRESS_PROOF     = "address_proof"

    public static let ITR1              = "income_tax_return"
    public static let ITR2              = "income_tax_return2"
    public static let SAL_SLIP1         = "salary_slip1"
    public static let SAL_SLIP2         = "salary_slip2"
    public static let SAL_SLIP3         = "salary_slip3"
    public static let OTHER             = "other"
    public static let SIGNATURE         = "signature"
    public static let OFFICE_ID         = "office_id"
    public static let EMP_ID            = "employee_id"
    
}

public class UploadDocumentsTitle {
    public static let AADHAAR_NUMBER        = "Aadhaar Number"
    public static let AADHAAR_CARD_FRONT    = "Aadhaar Card Front"
    public static let CURR_ADD_PROOF_1      = "Current Address Proof 1"
    public static let CURR_ADD_PROOF_2      = "Current Address Proof 2"
    public static let PERMANENT_ADD         = "Permanent Address"
    public static let UTILITY_BILL          = "Utility Bill"
    public static let CANTEEN_CARD          = "Employment Proof"
    public static let BANKING_PROOF         = "Banking Proof"
}

public class UserDefaultKey {
    //User Defaults Variable Names
    public static let AUTH_TOKEN            = "AUTH_TOKEN"
    public static let CUSTOMER_ID           = "CUSTOMER_ID"
    public static let CUSTOMER_PHONE        = "CUSTOMER_PHONE"
    public static let CUSTOMER_EMAIL        = "CUSTOMER_EMAIL"
    public static let CUSTOMER_MPIN_STATUS  = "CUSTOMER_MPIN_STATUS"
    public static let CUSTOMER_TOUCHID_STATUS   = "CUSTOMER_TOUCHID_STATUS"
    public static let SKIP_REGISTRATION     = "SKIP_REGISTRATION"
    public static let CARD_REQUESTED        = "CARD_REQUESTED"
    public static let APP_MPIN              = "APP_MPIN"
    public static let FIRST_TIME            = "FIRST_TIME"
    public static let LOGIN_WITH_MPIN_ONCE  = "LOGIN_WITH_MPIN_ONCE"
    public static let REFERRAL_CODE         = "REFERRAL_CODE"
    public static let SEEN_INTRO            = "SEEN_INTRO"
    public static let RPD_PAYMENT_SUCCESS   = "RPD_PAYMENT_SUCCESS"
}

public class Color {
    //Colors
    public static let DARK_RED          = UIColor(red: 163.0/255.0, green: 35.0/255.0, blue: 42.0/255.0, alpha: 1)
    public static let LIGHTER_GRAY      = UIColor(red: 238.0/255.0, green: 239.0/255.0, blue: 243.0/255.0, alpha: 1)
    public static let BLUE              = UIColor(red: 104.0/255.0, green: 133.0/255.0, blue: 228.0/255.0, alpha: 1)
    public static let MILD_GREEN        = UIColor(red: 52.0/255.0, green: 186.0/255.0, blue: 80.0/255.0, alpha: 1)
    public static let LIGHT_GREEN       = UIColor(red: 0.0/255.0, green: 152.0/255.0, blue: 106.0/255.0, alpha: 1)
    public static let LIGHT_PINK        = UIColor(red: 242.0/255.0, green: 219.0/255.0, blue: 220.0/255.0, alpha: 1)
    public static let DARK_YELLOW       = UIColor(red: 239.0/255.0, green: 206.0/255.0, blue: 70.0/255.0, alpha: 1)
    public static let LIGHT_GRAY        = UIColor(red: 221.0/255.0, green: 222.0/255.0, blue: 223.0/255.0, alpha: 1)
    public static let LIGHTER_PINK      = UIColor(red: 255.0/255.0, green: 240.0/255.0, blue: 242.0/255.0, alpha: 1)
    public static let DARK_BROWN        = UIColor(red: 64.0/255.0, green: 19.0/255.0, blue: 19.0/255.0, alpha: 1)
    public static let DARK_BLUE         = UIColor(red: 0.0/255.0, green: 0.0/255.0, blue: 102.0/255.0, alpha: 1)
    public static let LIGHT_BLUE        = UIColor(red: 0.0/255.0, green: 193.0/255.0, blue: 255.0/255.0, alpha: 1)
    public static let DARK_GREEN        = UIColor(red: 0.0/255.0, green: 223.0/255.0, blue: 104.0/255.0, alpha: 1)
    public static let CARD_GRAY        	= UIColor(red: 204.0/255.0, green: 204.0/255.0, blue: 204.0/255.0, alpha: 1)
    public static let CARD_PINK        	= UIColor(red: 250.0/255.0, green: 191.0/255.0, blue: 191.0/255.0, alpha: 1)
    public static let PCR_CARD_YELLOW    = UIColor(red: 234.0/255.0, green: 251.0/255.0, blue: 182.0/255.0, alpha: 1)
    public static let PCR_GAUGE_RED     = UIColor(red: 255.0/255.0, green: 0.0/255.0, blue: 0.0/255.0, alpha: 1)
    public static let PCR_GAUGE_ORANGE  = UIColor(red: 254.0/255.0, green: 165.0/255.0, blue: 0.0/255.0, alpha: 1)
    public static let PCR_GAUGE_YELLOW     = UIColor(red: 255.0/255.0, green: 255.0/255.0, blue: 0.0/255.0, alpha: 1)
    public static let PCR_GAUGE_LIGHT_GREEN  = UIColor(red: 146.0/255.0, green: 273.0/255.0, blue: 144.0/255.0, alpha: 1)
    public static let PCR_GAUGE_DARK_GREEN   = UIColor(red: 51.0/255.0, green: 176.0/255.0, blue: 32.0/255.0, alpha: 1)
    public static let CARD_GF_AMT_CRED  = UIColor(red: 249.0/255.0, green: 246.0/255.0, blue: 249.0/255.0, alpha: 1)
    public static let SLIDER_MIN_TINT   = UIColor(red: 255.0/255.0, green: 0.0/255.0, blue: 40.0/255.0, alpha: 1)
    public static let SLIDER_MAX_TINT   = UIColor(red: 244.0/255.0, green: 196.0/255.0, blue: 204.0/255.0, alpha: 1)
    public static let PAY_NOW_BORDER   = UIColor(red: 222.0/255.0, green: 243.0/255.0, blue: 242.0/255.0, alpha: 1)
    public static let DARK_RED_HEX      = "#982343"
    public static let LIGHT_PURPLE   = UIColor(red: 208.0/255.0, green: 208.0/255.0, blue: 228.0/255.0, alpha: 1)
    public static let LIGHT_BLUE_TINT   = UIColor(red: 223.0/255.0, green: 240.0/255.0, blue: 254.0/255.0, alpha: 1)
    public static let LIGHTER_GREEN_TINT   = UIColor(red: 246.0/255.0, green: 250.0/255.0, blue: 246.0/255.0, alpha: 1)
    public static let GREY_BACKGROUND   = UIColor(red: 0.0/255.0, green: 0.0/255.0, blue: 0.0/255.0, alpha: 0.05)
}

public class Storyboard {
    //StoryBoard Names Constant
    public static let MAIN              = "Main"
    public static let LOGIN_FLOW        = "LoginFlow"
    public static let LOV_LIST          = "LovList"
    public static let USERJ1            = "UserJourney1"
    public static let USERJ2            = "UserJourney2"
    public static let USERJ3            = "UserJourney3"
    public static let ONBOARD_INTRO     = "OnboardIntro"

    public static let HOME              = "Home"
    public static let SIMPLE_LIST       = "SimpleList"
    public static let REQUEST_CALLBACK  = "RequestCallbackViewController"
    public static let SENDSMS_STORY     = "SendSMSStoryBoard"
    public static let SELF_FUNDING      = "SelfFunding"
    public static let MYREFERRALS       = "MyReferrals"
    public static let ELEV8             = "Elev8Loan"
    public static let CREDIT_BUILDER    = "CreditBuilder"
    public static let NFC               = "NFCScan"
    public static let PCR               = "PCR"
    public static let GET_FUNDS         = "GetFunds"
    public static let PAY_NOW           = "PayNow"
}

public class ToastMessages {
    
    //Error BASIC DETAIL Messages Constant
    public static let INVALID_AMOUNT            = "Invalid amount to pay"
    public static let ENTER_AMOUNT              = "Please enter an amount to proceed"
    public static let ENTER_NAME                = "Please enter name"
    public static let ENTER_FATHER_NAME         = "Please enter father's name"
    public static let ENTER_MOTHER_NAME         = "Please enter mother's name"
    public static let MONTHLY_INCOME            = "Please enter monthly income"
    public static let ENTER_EMP_NUM             = "Please enter employment number"
    public static let ENTER_ACC_TYPE            = "Please Select account type"
    public static let ENTER_FIELD_EMPTY         = "This Field cannot be left empty"
    public static let ENTER_CITY                = "Please enter city"
    public static let ENTER_STATE               = "Please enter state"
    public static let ENTER_COMPANY             = "Please enter company"
    public static let ENTER_ORGANIZATION        = "Please enter Organization"
    public static let ENTER_SALES_CODE          = "Please enter sales code"
    public static let ENTER_CARD_BALANCE        = "Insufficient Card Balance"
    public static let ENTER_BALANCE             = "Insufficient balance to pay"
    public static let ENTER_VALID_AMOUNT        =  "Amount cannot exceed the balance amount on the card"

    public static let ENTER_PAN                 = "Please enter valid PAN Number"
    public static let ENTER_DOB                 = "Please enter Date of Birth"
    public static let ENTER_GENDER              = "Please enter gender"
    public static let ENTER_AADHAAR             = "Please enter Aadhaar Number"
    public static let ENTER_VALID_AADHAAR       = "Please enter Valid Aadhaar Number"
    public static let ENTER_EMP_TYPE            = "Please enter Occupation"
    public static let ENTER_ARMY_RANK           = "Please enter Army Rank"
    public static let ENTER_INCOME_MODE         = "Please enter Mode of Income"
    public static let ENTER_VALID_CO            = "C/O should contain at least 2 character"
    public static let ENTER_VALID_HOUSE_FLAT    = "House/Flat No. should contain at least 2 character"
    public static let ENTER_ADDRESS_1           = "Please enter Address line 1"
    public static let ENTER_OFC_ADDRESS         = "Please enter Office Address"
    public static let ENTER_OFC_ADDRESS_1       = "Please enter Office Address 1"
    public static let ENTER_PIN                 = "Please enter valid PIN Code"
    public static let ENTER_SALARY              = "Please enter Salary Date"
    public static let ENTER_OFC_PIN             = "Please enter valid Office PIN Code"

    public static let ENTER_LANDMARK            = "Please enter landmark"
    public static let SELECT_CATEGORY           = "Please select 1 category"
    public static let ENTER_VALID_MESSAGE       = "Please type valid message"
    public static let ERROR_MESSAGE             = "Something went wrong, please try again later"
    public static let ENTER_LANDMARK_LESS_10    = "Landmark should be at least 10 charactors"
    public static let SELECT_PERMANENT_ADDRESS  = "Please select permanent address choice"
    public static let SELECT_CARD_DELIVERY_ADDRESS  = "Please select card delivery address choice"

    public static let ENTER_CREATE_PASSWORD     = "Please enter password"
    public static let ENTER_MIN_LEN_PASSWORD    = "Password should be at least 8 characters"
    public static let ENTER_VALID_PASSWORD      = "Password should contain atleast 1 upper case, 1 lower case character, 1 digit and 1 special symbol and minimum length should be 8 characters"
    public static let ENTER_CONFIRM_PASSWORD    = "Please enter confirm password"
    public static let INCORRECT_PASSWORD_FORMAT = "Incorrect password format, please see password guideline"
    public static let PASSWORD_MISMATCH         = "Both Passwords should match"
    public static let ENTER_VALID_OTP           = "Please enter valid OTP"
    public static let ENTER_VALID_BAND          = "Please enter salary band"
    //Error PERSONAL DETAIL Messages Constant
    public static let ENTER_OVD                 = "Please enter Officially valid document"
    public static let ENTER_OVD_NUMBER          = "Please enter Officially valid document number"
    public static let ENTER_EMAILID             = "Please enter Email ID"
    public static let ENTER_MSTATUS             = "Please enter Marital status"
    public static let ENTER_RESIDENCE_TYPE      = "Please enter Residence status"
    public static let ENTER_OCCUPIED_SINCE_M    = "Please enter Occupied since month"
    public static let ENTER_OCCUPIED_SINCE_Y    = "Please enter Occupied since year"
    
    //Error PROFESSIONAL DETAIL Messages Constant
    public static let ENTER_COMPANY_NAME        = "Please enter Company Name"
    public static let ENTER_TOTAL_EXP           = "Please enter Total experience"
    public static let ENTER_BUSINESS_NAME       = "Please enter Business Name"
    public static let ENTER_TURNOVER            = "Please enter Annual tournover"
    public static let ENTER_TOTAL_EMPLOYEES     = "Please enter Total Number of  Employees"
    public static let ENTER_BUSINESS_SINCE      = "Please enter Running business since"
    public static let ENTER_BUSINESS_TYPE       = "Please enter Type of business"
    public static let ENTER_OWNER_TYPE          = "Please enter Ownership type"
    public static let ENTER_ADDRESS_CHECK       = "Please select your Address check"
    public static let ENTER_ITR                 = "Please select your ITR check"
    public static let ENTER_GST                 = "Please select your GST check"
    
    //Error BANK DETAIL Messages Constant
    public static let ENTER_ACCOUNT_NO_MIN_CHARS    = "Account no. should be minimum 8 characters"
    public static let ENTER_ACCOUNT_NO              = "Please enter valid account number"
    public static let ENTER_CONF_ACCOUNT_NOT_MATCH  = "Account number and Confirm account number not matched"
    public static let ENTER_IFSC_CODE               = "Please enter valid IFSC Code"
    public static let IFSC_CODE_NOT_FOUND           = "IFSC code not found"
    public static let ENTER_BANK                    = "Please select bank"
    public static let UPLOAD_DOC_FIRST              = "Please upload previous document first"
    public static let UPLOAD_STMT_LIMIT             = "Max. 12 bank statement is allowed"
    public static let UPLOAD_DOC                    = "Please upload bank statement"
    
    //Error REFERENCE DETAIL Messages Constant
    public static let ENTER_REFERENCE_NAME      = "Please enter Reference Name"
    public static let ENTER_RELATIONSHIP        = "Please enter Relationship"
    public static let ENTER_MOBILE_NUMBER       = "Please enter valid Mobile Number"
    public static let ENTER_ADDRESS             = "Please enter Address"
    public static let ENTER_SAME_MOBILE_NUMBER  = "Mobile Numbers cannot be same"

    //Error APPLICANT DETAIL Messages Constant
    public static let ENTER_NICK_NAME           = "Please enter nick name"
    
    public static let ENTER_UPI_ID              = "Please enter UPI ID"
    public static let ENTER_VALID_UPI           = "Please enter valid UPI"
    
}


public class CallBack_Current_Screen: NSObject {
    var screenName = ""
    static let shared = CallBack_Current_Screen()
    private override init() { }
}

enum Callback_ScreenNames: String {
    case INSTA_BANK_TRANSFER = "bank_transfer"
    case LOAD_MY_CARD = "load_my_card"
    case PROFILE_SEFIE = "profile_selfie"
    case DOCUMENT_FRAGMENT_NEW = "DocumentFragmentNew"
    case MANAGE_CARD = "manage_card"
    case LIBERATE_DOCUMENT = "librate_document"
    case LIBERATE_DOCUMENT1 = "DocumentRegistrationFragment"
    case PROFILE = "profile"
    case DASHBOARD = "dashboard"
    case NO_LOC = "no_loc"
    case REJECT = "reject"
    case LOCATE_ATM = "locate_atm"
    case ACTIVATE_CARD = "activate_card"
    case ALL_TRANSACTION = "all_transaction"
    case CARD_TRANSACTION = "card_transaction"
    case ONGOING_EMI = "ongoing_emi"
    case APPLICATION_STATUS = "application_status"
    case BLOCK_CARD = "block_card"
    case BLOCK_CARD_RE_APPLY = "block_card_re_apply"
    case BLOCK_CARD_ADDRESS_SELECTION = "block_card_address_selection"
    case BLOCK_CARD_PAYMENT_STATUS = "block_card_payment_status"
    case BLOCK_CARD_TRACK = "block_card_track"
    case CARD_ACTIVATION_FRAGMENT = "card_activation_fragment"
    case CARD_ACTIVATION_INTRO = "card_activation_intro"
    case MPIN_CHANGE = "mpin_change"
    case PAYMENT_PAGE = "payment_page"
    case ALL_CARDS = "all_cards"
    case REQUEST_CARD = "request_card"
    case VIRTUAL_SWIPE_CARD = "virtual_swipe_card"
    case VIRTUAL_CARD_OTP_ACTIVATE = "virtual_card_otp_activate"
    case ELEVATE_CHECK_ELIGIBILITY = "elevate_check_eligibility"
    case EMI_PAYMENT = "emi_payment"
    case SNOOZE_MY_EMI = "snooze_my_emi"
    case SNOOZE_EMI_DETAILS = "snooze_emi_detail"
    case SNOOZE_EMI_REASON = "snooze_emi_reason"
    case SNOOZE_EMI_VIDEO = "snooze_emi_video"
    case ADD_BANK_ACCOUNT = "add_bank_account"
    case EL_VERIFY_RECEIVED_AMOUNT = "el_verify_received_amt"
    case MY_VOUCHERS = "my_vouchers"
    case FRC_DASHBOARD = "fcr_dashboard"
    case SUPPLEMENTARY_DASHBOARD = "supplementary_dashboard"
    case SUPPLEMENTARY_TOPUPS = "supplementary_topups"
    case PAYEE_LIST_FRAGMENT = "payee_list_fragment"
    case CB_PAY_NOW = "cb_pay_now"
    case CB_SCORE = "cb_score"
    case PROFILE_DETAILS = "profile_details"
    case PROFILE_ADDRESS = "profile_address" 
    case PROFILE_PERSONAL_EMAIL = "profile_personal_email"
    case PROFILE_PROFESSIONAL_EMAIL = "profile_professional_email"
    case PROFILE_MOBILE = "profile_mobile"
    case PROFILE_REFERENCE = "profile_reference"
    case CARD_STATEMENT = "card_statement"
    case REWARDS_CLUB = "rewards_club"
    case GIFT_CARD_DASHBOARD = "gift_card_dashboard"
    case GET_CARD = "get_card"
    case DOCUMENT_UPLOAD = "document_upload"
    case CARD_PIN = "card_pin"
    case CARD_DEMO = "card_demo"
    case SIGNATURE_PAGE = "signatue_page"
    case NOTIFICATIONS = "notification"
    case PAYMENT_HISTORY = "payment_history"
    case EL_REFERENCE = "el_reference"
    case ELEVATE_EMI_DETAILS = "elevate_emi_details"
    case LOC_BILL_SLIDE_PAGE = "loc_bill_slide_page"
    case LOC_BILL_CONFIRM_PAGE = "loc_bill_confirm_page"
    case LOC_BILL_INTRO_PAGE = "loc_bill_intro_page"
    case LOC_DONE_PAGE = "loc_done_page"
    case LOC_IMPS_CONFIRM = "loc_imps_confirm"
    case LOC_CONFIRM_PAGE = "loc_confirm_page"
    case LOC_SLIDER_PAGE = "loc_slider_page"
    case OKYV_V2 = "okyc_v2"
    case E_KYC = "e_kyc"
}
