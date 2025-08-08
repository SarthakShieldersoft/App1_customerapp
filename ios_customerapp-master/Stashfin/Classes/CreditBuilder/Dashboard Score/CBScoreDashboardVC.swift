//
//  CBScoreDashboardVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit


class CBScoreDashboardVC: UIViewController {
    
    struct CBScoreModel:Codable {
        let status: String?
        let message: String?
        let score: String?
        let cb_apply_now: Bool?
        let landing_page: String?
    }
    
    @IBOutlet weak var creditScoreLbl: UILabel!
    @IBOutlet weak var solidColorFill: GradientView!
    @IBOutlet weak var grayCardApplyNow: CBDashboardCustomCard!
    @IBOutlet weak var gradientView: GradientView!
    @IBOutlet weak var scoreLbl: UILabel!
    @IBOutlet weak var improveText: UILabel!
    @IBOutlet weak var pinkCard: CBDashboardCustomCard!
    
    var colorArray = [UIColor.hexStringToUIColor(hex: "#FA0542").cgColor,
                      UIColor.hexStringToUIColor(hex: "#FF8502").cgColor,
                      UIColor.hexStringToUIColor(hex: "#FF9701").cgColor,
                      UIColor.hexStringToUIColor(hex: "#B69F46").cgColor,
                      UIColor.hexStringToUIColor(hex: "#10B2E2").cgColor,
                      UIColor.hexStringToUIColor(hex: "#40E8BC").cgColor,
                      UIColor.hexStringToUIColor(hex: "#40E846").cgColor]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchScore()
        
        setupView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView{
            header.isHidden = true
        }
    }
    
    private func  setupView(){
        
        scoreLbl.font = CustomFont.shared().GETFONT_BOLD(25)
        scoreLbl.textColor = .white
        
        improveText.text = "Your credit score still needs to improve"
        improveText.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        improveText.textColor = .white
        
        creditScoreLbl.text = "Your Credit Score"
        creditScoreLbl.textColor = .white
        creditScoreLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(12)
        
        
//        let attributedText = NSMutableAttributedString()
//        attributedText.append(NSAttributedString(string: "Stashfin", attributes: [.font: CustomFont.shared().GETFONT_BOLD(24)]))
//        attributedText.append(NSAttributedString(string: "\n\nCredit Line Limit", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))
//        pinkCard.setProperties(attributedText: attributedText, cardBackgroundColor: Color.CARD_PINK, leadingImage: "stashCard", showLock: true, showNextButton: false)
        pinkCard.isHidden = true
    }
    
    private func animateScore(score: Int){
        colorArray = colorArray.reversed()
        
        gradientView.setColor(colorArray: colorArray, endPoint: convertToCGFloat(score: score), duration: getDuration(score: score), isSolidFill: false)
        gradientView.layoutSubviews()
        
        solidColorFill.setColor(colorArray:[UIColor.white.cgColor], duration: getDuration(score: score), isSolidFill: true)
        solidColorFill.layoutSubviews()
        
        incrementLabel(to: score)
    }
    
    func makeAttributedString(firstString: String, secondString: String) -> NSMutableAttributedString {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: firstString, attributes: [.font: CustomFont.shared().GETFONT_BOLD(25)]))
        attributedText.append(NSAttributedString(string: secondString, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(10)]))
        return attributedText
    }
    
    func incrementLabel(to endValue: Int) {
        let duration: Double = 1.3 * getDuration(score: endValue)
        
        DispatchQueue.global().async {
            for i in 0 ..< (endValue + 1) {
                let sleepTime = UInt32(duration/Double(endValue) * 1000000.0)
                usleep(sleepTime)
                
                DispatchQueue.main.async {
                    self.scoreLbl.attributedText = self.makeAttributedString(firstString: "\(i)", secondString: "\nPowered by Equifax")
                }
            }
        }
    }
    
    func convertToCGFloat(score: Int) -> CGFloat {
        var result = getDuration(score: score)
        result = (0.7 * result) + 0.15
        return CGFloat(result)
    }
    
    func getDuration(score: Int) -> Double {
        let endPoint = Double(score)
        return endPoint < 300 ? 0 : (endPoint - 300)/600
    }
        
    private func fetchScore(){
        
        let param: [String: Any] = ["mode" : "cb_score"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let objdict = responseObj as? [String : Any]{
                
                CommonUtils.shared().JSONtoModel(jsonObject: objdict, type: CBScoreModel.self) { data in
                    
                    let showApplyNow = data.cb_apply_now ?? false
                    
                    let attributedText = NSMutableAttributedString()
                    attributedText.append(NSAttributedString(string: "Stashfin Credit Builder", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
                    attributedText.append(NSAttributedString(string: "\n\nImprove your credit score by applying for another Stashfin Credit Builder loan", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(12)]))

                    self.grayCardApplyNow.setProperties(attributedText: attributedText, cardBackgroundColor: Color.CARD_GRAY, leadingImage: "moneyHat", showLock: !showApplyNow, showNextButton: showApplyNow, nextButtonTitle: showApplyNow ? "Apply Now" : "", delegate: showApplyNow ? self : nil)
                    
                    if let score = data.score, let scoreValue = Int(score), scoreValue > 0 {
                        if scoreValue >= 300 {
                            self.scoreLbl.text = "\(score)"
                            self.animateScore(score: scoreValue)
                        }
                        else {
                            self.scoreLbl.text = "\(scoreValue)"
                        }
                    }
                    else {
                        self.scoreLbl.text = "0"
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
}

extension CBScoreDashboardVC: CBCustomCardDelegate {
    func cardButtonAction() {
        CommonHandler.shared().navigateToScreen(id: LandingPage.CB_APPROVAL)
    }
}
