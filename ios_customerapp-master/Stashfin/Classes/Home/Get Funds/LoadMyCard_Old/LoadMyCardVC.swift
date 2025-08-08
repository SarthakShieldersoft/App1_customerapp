//
//  LoadMyCardVC.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class LoadMyCardVC: UIViewController {
    
    @IBOutlet weak var cardView: CustomCardView!
    @IBOutlet weak var firstView: UIView!
    @IBOutlet weak var secondView: UIView!
    
    @IBOutlet weak var amountSliderView: CustomSliderView!
    @IBOutlet weak var remainingAmountLabel: UILabel!
    @IBOutlet weak var payBillButton: UIButton!
    @IBOutlet weak var tenureTitleLabel: UILabel!
    @IBOutlet weak var tenureSliderView: CustomSliderView!
    @IBOutlet weak var expectedEmiLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var processingFeeLabel: UILabel!
    @IBOutlet weak var lowBalanceMsgView: UIView!
    @IBOutlet weak var lowBalanceMsgViewHeight: NSLayoutConstraint!
    @IBOutlet weak var messageLbl: UILabel!

    private let AMOUNT_TAG = 1000
    private let TENURE_TAG = 1001
    
    private var bill_date = ""
    private var minimum_request_amount: Double = 0.0
    private var request_amount_increment_step: Double = 0.0
    private var remaining_loc: Double = 0.0
    private var max_tenure: Int = 0
    private var message : String?
    private var rate_of_interest: Double = 0.0
    private var min_tenure: Int = 0
    private var isBillingCustomer = false
    private var isFromIMPS = false
    private var isFromAmazonPay = false
    
    
    private let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(17)
    private let smallFont = CustomFont.shared().GETFONT_REGULAR(14)
    
    override func loadView() {
        super.loadView()

        isBillingCustomer = CommonHandler.shared().isBillingOrFCPCustomer()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_BILL_SLIDE_PAGE.rawValue
        CommonHandler.shared().showFloatingButton()
        
        setHeader()
        getLocWithdrawalDetails()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setHeader(showCallIcon: Bool = false) {
        if let header = CommonHandler.shared().headerHomeView {
            if isFromIMPS {
                header.setTitleWith(line1: "Instant Bank Transfer", showBack: true, showMenu: false, showCallButton: showCallIcon)
            }
            else if isFromAmazonPay {
                header.setTitleWith(line1: "Transfer to Amazon Pay", showBack: true, showMenu: false, showCallButton: showCallIcon)
            }
            else {
                header.setTitleWith(line1: "Load My Card", showBack: true, showMenu: false, showCallButton: showCallIcon)
            }
        }
    }
    
    func setData(isFromIMPS: Bool, isFromAmazonPay: Bool = false) {
        self.isFromIMPS = isFromIMPS
        self.isFromAmazonPay = isFromAmazonPay
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        firstView.layer.cornerRadius = 10
        secondView.layer.cornerRadius = 10
        
        remainingAmountLabel.font = boldFont
        
        processingFeeLabel.font = smallFont
        
        if isBillingCustomer {
            payBillButton.titleLabel!.font = CustomFont.shared().GETFONT_SEMI_BOLD(13)
            payBillButton.titleLabel?.numberOfLines = 0
            payBillButton.titleLabel?.lineBreakMode = .byCharWrapping
            payBillButton.setBackgroundImage(UIImage(named: "gray_banner"), for: .normal)
            payBillButton.setTitleColor(Color.DARK_RED, for: .normal)
        }
        else {
            if let model = StoredData.shared().cardDataModel?.cards?.physical, !self.isFromIMPS, !self.isFromAmazonPay {
                setRespectiveCardView(model: model)
            }
            else {
                cardView.isHidden = true
            }
        }
        
        if isFromIMPS {
            buttonView.setProperties(nextBtnTitle: "Transfer Now", delegate: self)
            
            updateProcessingFeeLabelForIMPS()
        }
        else {
            buttonView.setProperties(nextBtnTitle: "Load Now", delegate: self)
            
            if isBillingCustomer {
                processingFeeLabel.text = "*Processing charges /any other charges are collected by Akara Capital Advisors Private Limited"
            }
            else {
                processingFeeLabel.text = "*Processing charges /any other charges are collected by Akara Capital Advisors Private Limited.\n\nOnce you load your card, the entire amount you load will get converted into EMIs, regardless of the amount you use."
            }
        }
        
        updateViewAfterService()
    }
    
    private func updateProcessingFeeLabelForIMPS() {
        
        let showIMPSLimit = amountSliderView.slider.value > 200000
        buttonView.isHidden = showIMPSLimit
        
        let fullAttributedString = NSMutableAttributedString()
        
        if showIMPSLimit {
            fullAttributedString.append(NSAttributedString(string: "The maximum amount that can be transferred in a day is \("200000".formatCurrency).\n\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16), .foregroundColor: Color.DARK_RED]))
        }
        
        fullAttributedString.append(NSAttributedString(string: "*Processing charges /any other charges are collected by Akara Capital Advisors Private Limited.\n\nThe amount will be transferred to your Bank Account.\n", attributes:[.font: smallFont]))
        
        processingFeeLabel.attributedText = fullAttributedString
    }
    
    private func updateViewAfterService() {
        
        
        amountSliderView.setProperties(leftTitle: "Choose Amount", rightTitle: "\(self.minimum_request_amount)".formatCurrency, minTrackVlaue: Float(self.minimum_request_amount), maxTrackVlaue: Float(self.remaining_loc), minTrackString: "\(self.minimum_request_amount)".formatCurrency, maxTrackString: "\(self.remaining_loc)".formatCurrency, delegate: self, tag: AMOUNT_TAG)
        
        remainingAmountLabel.text = "Remaining Balance : \("\(self.remaining_loc)".formatCurrency)"
        
        tenureSliderView.setProperties(leftTitle: "Tenure (Months)", rightTitle: "\(self.max_tenure) Months", minTrackVlaue: Float(self.min_tenure), maxTrackVlaue: Float(self.max_tenure), minTrackString: "\(self.min_tenure) Months", maxTrackString: "\(self.max_tenure) Months", delegate: self, tag: TENURE_TAG)
        
        self.tenureSliderView.setSliderValue(value: self.tenureSliderView.slider.maximumValue)
        
        if isBillingCustomer {
            payBillButton.setTitle("Pay by Bill Date \(self.bill_date) \n @ 0% interest per month", for: .normal)
            
            let fullAttributedString = NSMutableAttributedString()
            
            fullAttributedString.append(NSAttributedString(string: "Choose Tenure", attributes: [.font: boldFont]))
            
            fullAttributedString.append(NSAttributedString(string: "\nDon't worry, we will convert the amount into easy installments of your choice if you're unable to pay by your Bill Date \(self.bill_date)", attributes:[.font: smallFont]))
            
            tenureTitleLabel.attributedText = fullAttributedString
        }
        
        self.calculateEMI()
    }
    
    private func setRespectiveCardView(model: LoanModel.CardModel.Cards.PhysicalVirtualModel?) {

        let name = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.card_details?.name).uppercased()
        
        let number = CommonUtils.shared().getValidatedString(string: model?.card_no)
        
        let expiry = CommonUtils.shared().getValidatedString(string: model?.expiry_month) + "/" + CommonUtils.shared().getValidatedString(string: model?.expiry_year)
        
        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: "", cardType: .Physical, showCardBanner: false , isBlueCard: true)
    }

    func showLowBalanceMessage() {
        guard let msg = self.message else { return }
        
        if isFromIMPS && msg.count > 0 {
            lowBalanceMsgViewHeight.constant = 40.0
            messageLbl.font = CustomFont.shared().GETFONT_REGULAR(12)
            messageLbl.textColor = UIColor.black
            lowBalanceMsgView.backgroundColor = UIColor(red: 244.0 / 255.0, green: 208.0 / 255.0, blue: 63.0 / 255.0, alpha: 1.0)
            messageLbl.text = self.message ?? "We are running low balance. so please contact our customer care support or try after sometime"
        }
    }
    
    private func getLocWithdrawalDetails() {
        
        var param: [String: Any] = ["mode" : "locWithdrawalRequestform"]
        
        if isFromIMPS {
            param["transfer_to"] = "bank"
        }
        else if isFromAmazonPay {
            param["transfer_to"] = "amazonpay"
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                self.bill_date = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: dictionary["bill_date"])))
                self.minimum_request_amount = dictionary["minimum_request_amount"] as? Double ?? 0
                self.request_amount_increment_step = dictionary["request_amount_increment_step"] as? Double ?? 0
                self.remaining_loc = dictionary["remaining_loc"] as? Double ?? 0
                self.max_tenure = dictionary["max_tenure"] as? Int ?? 0
                self.rate_of_interest = dictionary["rate_of_interest"] as? Double ?? 0.0
                self.min_tenure = dictionary["min_tenure"] as? Int ?? 0
                self.message = dictionary["low_balance_message"] as? String

                self.showLowBalanceMessage()
                
                if let mobileNumber = dictionary["mobile_number"] as? String {
                    StoredData.shared().mobileNumberStashFin = mobileNumber
                    
                    self.setHeader(showCallIcon: true)
                }
                self.updateViewAfterService()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error, okTitle: "Ok", okAction: { (action) in
                    self.navigationController?.popViewController(animated: true)
                })
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func validateEMI(amount: String) {
        
        var param: [String: Any] = ["mode"  : "locGetTenure",
                                    "amount": amount]
        
        if isFromIMPS {
            param["transfer_to"] = "bank"
        }
        else if isFromAmazonPay {
            param["transfer_to"] = "amazonpay"
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                self.min_tenure = dictionary["min_tenure"] as? Int ?? 0
                self.max_tenure = dictionary["max_tenure"] as? Int ?? 0
                
                self.tenureSliderView.setMinTrackTitleLabel(text: "\(self.min_tenure) Months")
                self.tenureSliderView.setMaxTrackTitleLabel(text: "\(self.max_tenure) Months")
                self.tenureSliderView.setSliderValue(value: Float(self.max_tenure))
                self.tenureSliderView.setRightTitleLabel(text: "\(Int(self.tenureSliderView.slider.value)) Months")
                self.calculateEMI()
                
                if let msg = dictionary["msg"] as? String, msg.count > 3 {
                    CommonAlert.shared().showAlert(message: msg)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func requestLOCWithdrawal() {
        
        var param: [String: Any] = ["mode"      : "locWithdrawalRequest",
                                    "amount"    : amountSliderView.getSliderValue(),
                                    "tenure"    : tenureSliderView.getSliderValue()]
        
        if isFromIMPS {
            param["transfer_to"] = "bank"
        }
        else if isFromAmazonPay {
            param["transfer_to"] = "amazonpay"
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                var identifier = "CardEMINormalDetail"
                
                if self.isBillingCustomer {
                    identifier = "CardEMIBillingDetail"
                }
                
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                
                if let vc = st.instantiateViewController(withIdentifier: identifier) as? CardEMIDetailVC {
                    vc.setData(response: dictionary, isFromIMPS: self.isFromIMPS, isFromAmazonPay: self.isFromAmazonPay, isBillingCustomer: self.isBillingCustomer)
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func calculateEMI() {
        
        let interestRateVal = Double(self.rate_of_interest)/100
        let amount = Double(amountSliderView.slider.value)
        let tenure = Double(tenureSliderView.slider.value)
        
        guard  amount > 10 else {
            return
        }
        guard tenure > 1 else {
            return
        }
        
        let emi = Int(ceil(((amount * interestRateVal * pow((1 + interestRateVal), tenure)) / (pow((1 + interestRateVal), tenure) - 1))))
        
        let emiAttributedString = NSMutableAttributedString()
        emiAttributedString.append(NSAttributedString(string: "Expected EMI: \("\(emi)".formatCurrency)", attributes: [.font: boldFont]))
        
        if isBillingCustomer {
            emiAttributedString.append(NSAttributedString(string: "\n(If you do not pay by Bill Date \(self.bill_date))", attributes:[.font: smallFont]))
        }
        expectedEmiLabel.attributedText = emiAttributedString
    }
}


extension LoadMyCardVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        requestLOCWithdrawal()
    }
}

extension LoadMyCardVC: CustomSliderViewDelegate {
    
    func sliderValueChange(sliderTag: Int, sliderValue: Int, endEditing: Bool) {
        
        if sliderTag == AMOUNT_TAG {
            let incrementStep = Float(self.request_amount_increment_step)
            let minimumAmount = Float(self.minimum_request_amount)
            
            if incrementStep + minimumAmount <= Float(self.remaining_loc) {
                let newStep = roundf(amountSliderView.slider.value / incrementStep)
                let amount = newStep * incrementStep
                
                if amount <= Float(self.remaining_loc) {
                    amountSliderView.slider.value = amount
                    amountSliderView.setRightTitleLabel(text: "\(amount)".formatCurrency)
                    
                    if endEditing {
                        self.validateEMI(amount: "\(amountSliderView.slider.value)")
                    }
                }
            }
            else {
                amountSliderView.slider.value = minimumAmount
                amountSliderView.setRightTitleLabel(text: "\(minimumAmount)".formatCurrency)
            }
            
            if isFromIMPS {
                updateProcessingFeeLabelForIMPS()
            }
        }
        else if sliderTag == TENURE_TAG {
            
            let steps = Float(3)
            let newStep = roundf(tenureSliderView.slider.value / steps)
            tenureSliderView.slider.value = newStep * steps
            tenureSliderView.setRightTitleLabel(text: "\(Int(tenureSliderView.slider.value)) Months")
            
            self.calculateEMI()
        }
    }
}

