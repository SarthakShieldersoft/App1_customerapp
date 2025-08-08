//
//  PCRScoreVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 20/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class PCRScoreVC: UIViewController {
    
    @IBOutlet weak var guageView: GuageView!
    @IBOutlet weak var notEnoughCibilImg: UIImageView!
    @IBOutlet weak var refreshScoreLbl: UILabel!
    @IBOutlet weak var fetchLatestReportBtn: UIButton!
    @IBOutlet weak var downloadReportBtn: NextButtonView!
    @IBOutlet weak var sendOnEmail: UIButton!
    @IBOutlet weak var lastFetchedLbl: UILabel!
    @IBOutlet weak var creditHealthLbl: EdgeInsetLabel!
    @IBOutlet weak var creditScoreLbl: UILabel!
        
    private var isActiveSubscriber = false
    private var enterEmailPopUp: EnterEmailPopUp!
    
    override func viewDidLoad() {
        setupView()
        fetchScore(refreshCibilScore: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        //need to verify when user is from journey
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, isTransparentHeader: true)
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    
    private func setupView(){
        
        creditHealthLbl.textColor = UIColor.white
        creditHealthLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(22)
        creditHealthLbl.setCornerRadius(radius: 10)
        
        lastFetchedLbl.textColor = UIColor.darkGray
        lastFetchedLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        sendOnEmail.setTitle("Send on Email", for: .normal)
        sendOnEmail.setTitleColor(Color.DARK_BLUE, for: .normal)
        sendOnEmail.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        sendOnEmail.layer.borderWidth = 1
        sendOnEmail.layer.borderColor = UIColor.black.cgColor
        sendOnEmail.setCornerRadius(radius: 10)
        
        downloadReportBtn.setProperties(nextBtnTitle: "Download Credit Report", delegate: self)
        downloadReportBtn.updateWidthConstraint(multiplier: 0.75)

        refreshScoreLbl.textColor = .darkGray
        refreshScoreLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        fetchLatestReportBtn.setTitle("Get Latest Credit Report", for: .normal)
        fetchLatestReportBtn.layer.borderWidth = 1
        fetchLatestReportBtn.layer.borderColor = UIColor.black.cgColor
        fetchLatestReportBtn.setCornerRadius(radius: 10)
        
        let attributedStringNormal = NSAttributedString(string: fetchLatestReportBtn.title(for: .normal) ?? "", attributes:[.foregroundColor : UIColor.black,
                                                                                                                            .font : CustomFont.shared().GETFONT_REGULAR(18)])
        fetchLatestReportBtn.setAttributedTitle(attributedStringNormal, for: .normal)
        
        guageView.isHidden = true
    }
    
    private func healthColorDecide(creditScore: Int) -> CGColor {
        self.creditHealthLbl.textColor = .white

        if creditScore >= 300 && creditScore < 550 {
            return Color.PCR_GAUGE_RED.cgColor
        }
        else if creditScore >= 550 && creditScore < 650 {
            return Color.PCR_GAUGE_ORANGE.cgColor
        }
        else if creditScore >= 650 && creditScore < 700 {
            self.creditHealthLbl.textColor = .black
            return Color.PCR_GAUGE_YELLOW.cgColor
        }
        else if creditScore >= 700 && creditScore < 750 {
            self.creditHealthLbl.textColor = .black
            return Color.PCR_GAUGE_LIGHT_GREEN.cgColor
        }
        else if creditScore >= 750 && creditScore <= 900 {
            return Color.PCR_GAUGE_DARK_GREEN.cgColor
        }
        return UIColor.white.cgColor
    }
    
    /*
     URL = https://devapi.stashfin.com/v2/api/

     Request Header = ["auth_token": "d5ec7af99206d94952de5adb7afbf3ad699a86c4749a13f93f3ca93d33e58662", "device_id": "49763553094797860", "device_version": "242", "Accept": "application/json", "version": "v2", "source": "ios", "Content-Type": "application/x-www-form-urlencoded"]

     Request =======>>>> refresh_cibil_score=false&mode=score_dashboard&checksum=f83d2e6d8806b97beeee85b572cf96f57fb16c860efdee47acca68f46e39c4b4
     Response =======>>>> {"message":"No data found","landing_page":"dashboard","product_type":0,"status":"success"}
     */
    
    private func fetchScore(refreshCibilScore: Bool) {
        
        let param: [String: Any] = ["mode"                  : "score_dashboard",
                                    "refresh_cibil_score"   : refreshCibilScore]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let objdict = responseObj as? [String : Any] {

                CommonUtils.shared().JSONtoModel(jsonObject: objdict, type: PCRScoreModel.self) { data in
                    
                    if let score = data.score_value, let scoreValue = Int(score) {
                        let attributedText = NSMutableAttributedString()
                        
                        if let title = data.report_title {
                            attributedText.append(NSAttributedString(string: "\(title)\n\n", attributes: [.foregroundColor: UIColor.darkGray, .font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
                        }
                               
                        attributedText.append(NSAttributedString(string: "\(scoreValue)", attributes: [.foregroundColor: Color.DARK_BLUE, .font: CustomFont.shared().GETFONT_BOLD(34)]))

                        if scoreValue < 300 {
                            attributedText.append(NSAttributedString(string: "\nIt seems like you do not have enough credit history to be scored", attributes: [.foregroundColor: UIColor.darkGray, .font: CustomFont.shared().GETFONT_REGULAR(17)]))
                            
                            self.notEnoughCibilImg.isHidden = false
                            self.guageView.isHidden = true
                            self.creditHealthLbl.isHidden = true
                        }
                        else {
                            self.notEnoughCibilImg.isHidden = true
                            self.guageView.isHidden = false
                            self.guageView.setScoreAndDrawGauge(cibilScore: scoreValue)

                            self.creditHealthLbl.isHidden = false
                            self.creditHealthLbl.backgroundColor = UIColor(cgColor: self.healthColorDecide(creditScore: scoreValue))
                            
                            if let health = data.credit_health {
                                self.creditHealthLbl.text = health
                            }
                        }
                        
                        self.creditScoreLbl.attributedText = attributedText
                    }
                    else {
                        self.setNoScoreResponse()
                    }
                    
                    if let last_fetched = data.last_fetched_date {
                        self.lastFetchedLbl.text = "Last fetched on \(last_fetched)"
                    }
                    
                    if let new_cibil_avail = data.new_cibil_available {
                        if new_cibil_avail {
                            self.refreshScoreLbl.text = "You can refresh your score now"
                            self.fetchLatestReportBtn.setImage(UIImage(named: "lock_open_black"), for: .normal)
                            self.fetchLatestReportBtn.isUserInteractionEnabled = true
                        }
                        else {
                            if let remaining_days = data.remaining_refresh_days {
                                self.refreshScoreLbl.text = remaining_days == 1 ? "You can refresh your score after 1 day" : "You can refresh your score after \(remaining_days) days"
                            }
                            self.fetchLatestReportBtn.setImage(UIImage(named: "lock_close_black"), for: .normal)
                            self.fetchLatestReportBtn.isUserInteractionEnabled = false
                        }
                    }
                    
                    if let activeSubscriber = data.active_subscriber {
                        self.isActiveSubscriber = activeSubscriber
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            self.setNoScoreResponse()
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
    
    private func setNoScoreResponse() {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "\nIt seems like you do not have enough credit history to be scored", attributes: [.foregroundColor: UIColor.darkGray, .font: CustomFont.shared().GETFONT_REGULAR(17)]))
        self.creditScoreLbl.attributedText = attributedText
    }
            
    private func sendEmail(emailID: String){
        
        let param: [String: Any] = ["mode"          : "loan_agreement_email",
                                    "email"         : emailID,
                                    "is_download"   : false,
                                    "cibil_sent"    : true]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
    
    @IBAction func onClickFetchLatestReport(_ sender: Any) {
        if isActiveSubscriber {
            fetchScore(refreshCibilScore: true)
        }
    }
    
    @IBAction func onClickSendOnEmail(_ sender: Any) {
        self.enterEmailPopUp = .fromNib()
        self.enterEmailPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, buttonTitle: "Send")
        view.addSubview(self.enterEmailPopUp)
        self.enterEmailPopUp.showPopup()
    }
}

extension PCRScoreVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().downloadCreditReport()
    }
}

extension PCRScoreVC: EnterEmailPopUpDelegate {
    
    func didTapOnApplyButton(emailId: String, tag: Int) {
        enterEmailPopUp.removeFromSuperview()
        
        sendEmail(emailID: emailId)
    }
    
    func didTapOnCloseButton() {
        enterEmailPopUp.removeFromSuperview()
    }
}

